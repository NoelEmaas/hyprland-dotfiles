import hashlib
import http.client
import http.server
import json
import os
import socket
import ssl
import subprocess
import sys
import threading
import time

import pytest

from conftest import SCRIPTS, json_lines, mode_of

PORT = 53317
API = "/api/localsend/v2"
SCRIPT = str(SCRIPTS / "localsend-panel")
FAKE_TOOL = r'''#!/usr/bin/env python3
import json, os, sys, time
name = os.path.basename(sys.argv[0])
log = os.environ["FAKE_LOG"]
with open(os.path.join(log, "calls.jsonl"), "a") as handle:
    handle.write(json.dumps({"name": name, "args": sys.argv[1:]}) + "\n")
if name == "ip":
    print("1: lo    inet 127.0.0.1/8 scope host lo")
elif name == "notify-send":
    if "--print-id" in sys.argv:
        print("41", flush=True)
    if os.path.exists(os.path.join(log, "block")):
        time.sleep(30)
    choice = os.path.join(log, "choice")
    if os.path.exists(choice):
        print(open(choice).read())
elif name == "wl-paste":
    clip = os.path.join(log, "clip")
    if "--list-types" in sys.argv:
        print(open(os.path.join(clip, "types")).read())
    elif "--type" in sys.argv:
        wanted = sys.argv[sys.argv.index("--type") + 1].replace("/", "_")
        sys.stdout.buffer.write(open(os.path.join(clip, wanted), "rb").read())
    else:
        sys.stdout.write(open(os.path.join(clip, "text")).read())
'''
TOOLS = ("ip", "notify-send", "gdbus", "wl-paste", "wl-copy", "qs", "xdg-open")


def wait_for(check, timeout=10.0, what="condition"):
    deadline = time.time() + timeout
    while time.time() < deadline:
        value = check()
        if value:
            return value
        time.sleep(0.05)
    raise AssertionError("timed out waiting for " + what)


def make_cert(folder):
    folder.mkdir(parents=True, exist_ok=True)
    cert, key = folder / "cert.pem", folder / "key.pem"
    subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-keyout", str(key), "-out", str(cert),
                    "-days", "2", "-subj", "/CN=fake"], check=True, capture_output=True)
    return str(cert), str(key)


class FakeDevice:
    def __init__(self, cert, key):
        self.requests = []
        self.prepare_status = 200
        self.prepare_body = {"sessionId": "S1", "files": {}}
        self.upload_status = 200
        self.info_status = 200
        self.identity = {"alias": "Phone", "fingerprint": "FPPHONE", "deviceModel": "Pixel", "deviceType": "mobile",
                         "version": "2.1"}
        self.release = threading.Event()
        self.release.set()
        device = self

        class Handler(http.server.BaseHTTPRequestHandler):
            protocol_version = "HTTP/1.1"

            def log_message(self, *args):
                pass

            def body(self):
                length = int(self.headers.get("Content-Length") or 0)
                return self.rfile.read(length) if length else b""

            def answer(self, status, value=None):
                data = json.dumps(value).encode() if value is not None else b""
                self.send_response(status)
                self.send_header("Content-Length", str(len(data)))
                self.end_headers()
                self.wfile.write(data)

            def record(self):
                entry = {"method": self.command, "path": self.path, "headers": dict(self.headers), "body": self.body()}
                device.requests.append(entry)
                return entry

            def do_GET(self):
                self.record()
                self.answer(device.info_status, device.identity)

            def do_POST(self):
                entry = self.record()
                if self.path.startswith(API + "/prepare-upload"):
                    device.release.wait(20)
                    files = json.loads(entry["body"])["files"]
                    body = dict(device.prepare_body)
                    if device.prepare_status == 200 and not body["files"]:
                        body["files"] = {file_id: "tok-" + file_id for file_id in files}
                    return self.answer(device.prepare_status, body if device.prepare_status == 200 else None)
                if self.path.startswith(API + "/upload"):
                    return self.answer(device.upload_status)
                self.answer(200, device.identity)

        class Server(http.server.ThreadingHTTPServer):
            daemon_threads = True

        self.server = Server(("127.0.0.1", 0), Handler)
        context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        context.load_cert_chain(cert, key)
        self.server.socket = context.wrap_socket(self.server.socket, server_side=True)
        self.port = self.server.server_address[1]
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def paths(self):
        return [request["path"].split("?")[0] for request in self.requests]

    def of(self, suffix):
        return [request for request in self.requests if request["path"].split("?")[0] == API + suffix]

    def close(self):
        self.release.set()
        self.server.shutdown()
        self.server.server_close()


@pytest.fixture(scope="session")
def device_cert(tmp_path_factory):
    return make_cert(tmp_path_factory.mktemp("device"))


def port_is_free():
    probe = socket.socket()
    probe.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    try:
        probe.bind(("0.0.0.0", PORT))
        return True
    except OSError:
        return False
    finally:
        probe.close()


class Sandbox:
    def __init__(self, root, device_cert):
        self.root = root
        self.home = root / "home"
        self.config = root / "config"
        self.state_home = root / "state"
        self.run = root / "run"
        self.log = root / "log"
        self.bin = root / "bin"
        self.dest = root / "dest"
        self.downloads = root / "downloads"
        self.shots = root / "shots"
        for folder in (self.home, self.config, self.state_home, self.run, self.log, self.bin, self.dest,
                       self.downloads, self.shots, self.log / "clip", self.config / "quickshell"):
            folder.mkdir(parents=True, exist_ok=True)
        tool = self.bin / "fake-tool"
        tool.write_text(FAKE_TOOL)
        tool.chmod(0o755)
        for name in TOOLS:
            (self.bin / name).symlink_to(tool)
        (self.config / "quickshell" / "settings.json").write_text(json.dumps({"localsend": {
            "alias": "Tester", "destination": str(self.dest), "downloads": str(self.downloads),
            "screenshots": str(self.shots)}}))
        self.env = dict(os.environ, HOME=str(self.home), XDG_CONFIG_HOME=str(self.config),
                        XDG_STATE_HOME=str(self.state_home), XDG_RUNTIME_DIR=str(self.run), FAKE_LOG=str(self.log),
                        PATH=str(self.bin) + os.pathsep + os.environ.get("PATH", "/usr/bin"))
        self.env.pop("LOCALSEND_PANEL_QUIET", None)
        self.device = FakeDevice(*device_cert)
        self.process = None

    @property
    def state_file(self):
        return self.run / "localsend-panel" / "state.json"

    @property
    def socket_path(self):
        return str(self.run / "localsend-panel" / "ctl.sock")

    def start(self):
        self.stderr = open(self.log / "serve.err", "w")
        self.process = subprocess.Popen([sys.executable, SCRIPT, "serve"], env=self.env, stdout=subprocess.DEVNULL,
                                        stderr=self.stderr)
        wait_for(lambda: os.path.exists(self.socket_path) and self.https_ready(), 20, "the service to start")
        wait_for(self.state_file.exists, 5, "the first state")

    def https_ready(self):
        try:
            self.get("/info")
            return True
        except OSError:
            return False

    def stop(self):
        if self.process:
            self.process.kill()
            self.process.wait()
            self.stderr.close()
        self.device.close()

    def state(self):
        try:
            return json.loads(self.state_file.read_text())
        except (OSError, ValueError):
            return {}

    def wait_state(self, check, what="state", timeout=10.0):
        return wait_for(lambda: (lambda state: state if state and check(state) else None)(self.state()), timeout, what)

    def ctl(self, message):
        client = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        client.settimeout(10)
        client.connect(self.socket_path)
        client.sendall((json.dumps(message) + "\n").encode())
        data = b""
        while not data.endswith(b"\n"):
            chunk = client.recv(65536)
            if not chunk:
                break
            data += chunk
        client.close()
        return json.loads(data)

    def cli(self, *args, stdin=""):
        result = subprocess.run([sys.executable, SCRIPT, *args], env=self.env, capture_output=True, text=True,
                                input=stdin, timeout=20)
        return result.returncode, result.stdout, result.stderr

    def connection(self, timeout=30):
        context = ssl.create_default_context()
        context.check_hostname = False
        context.verify_mode = ssl.CERT_NONE
        return http.client.HTTPSConnection("127.0.0.1", PORT, timeout=timeout, context=context)

    def call(self, method, path, body=None, raw=None, headers=None):
        connection = self.connection()
        data = raw if raw is not None else (json.dumps(body).encode() if body is not None else None)
        connection.request(method, API + path, body=data, headers=headers or {})
        response = connection.getresponse()
        payload = response.read()
        connection.close()
        return response.status, json.loads(payload) if payload else None

    def get(self, path):
        return self.call("GET", path)

    def calls(self, name=None):
        path = self.log / "calls.jsonl"
        entries = json_lines(path.read_text()) if path.exists() else []
        return [entry["args"] for entry in entries if name is None or entry["name"] == name]

    def fingerprint(self):
        with open(self.config / "localsend-panel" / "cert.pem") as handle:
            return hashlib.sha256(ssl.PEM_cert_to_DER_cert(handle.read())).hexdigest().upper()

    def sender_info(self, alias="Phone", fingerprint="FPPHONE"):
        return {"alias": alias, "fingerprint": fingerprint, "port": self.device.port, "protocol": "https",
                "deviceModel": "Pixel", "deviceType": "mobile", "version": "2.1"}

    def prepare_async(self, files, info=None):
        result = {}

        def run():
            result["answer"] = self.call("POST", "/prepare-upload", {"info": info or self.sender_info(), "files": files})

        thread = threading.Thread(target=run, daemon=True)
        thread.start()
        return thread, result

    def upload(self, session, file_id, token, data, chunked=False, length=None):
        connection = self.connection()
        connection.putrequest("POST", "%s/upload?sessionId=%s&fileId=%s&token=%s" % (API, session, file_id, token))
        if chunked:
            connection.putheader("Transfer-Encoding", "chunked")
            connection.endheaders()
            for start in range(0, len(data), 3):
                piece = data[start:start + 3]
                connection.send(b"%x\r\n%s\r\n" % (len(piece), piece))
            connection.send(b"0\r\n\r\n")
        else:
            connection.putheader("Content-Length", str(len(data) if length is None else length))
            connection.endheaders()
            connection.send(data)
        response = connection.getresponse()
        response.read()
        connection.close()
        return response.status


@pytest.fixture
def sandbox(tmp_path, device_cert):
    if not port_is_free():
        pytest.skip("port %d is in use; run the tests in a container" % PORT)
    box = Sandbox(tmp_path, device_cert)
    yield box
    box.stop()


@pytest.fixture
def peer(sandbox):
    sandbox.start()
    return sandbox


def file_meta(name, size, kind="application/octet-stream"):
    return {"id": name, "fileName": name, "size": size, "fileType": kind}


def ask_and_answer(peer, files, action):
    thread, result = peer.prepare_async(files)
    incoming = peer.wait_state(lambda state: (state.get("incoming") or {}).get("state") == "asking", "the question")["incoming"]
    assert peer.cli("answer", incoming["id"], action)[0] == 0
    thread.join(10)
    return incoming, result["answer"]


def test_cli_usage_and_missing_service(sandbox):
    code, stdout, stderr = sandbox.cli()
    assert code == 1 and stdout == "" and stderr.startswith("usage: localsend-panel COMMAND\n")
    for word in ("help", "-h", "--help"):
        code, stdout, _ = sandbox.cli(word)
        assert code == 0 and stdout.startswith("usage: localsend-panel COMMAND\n") and stdout.endswith("screenshots.\n")
    for args in (("bogus",), ("answer", "x"), ("receive", "maybe"), ("receive",)):
        assert sandbox.cli(*args)[:2] == (1, sandbox.cli("help")[1])
    assert sandbox.cli("send") == (1, "", "localsend-panel send: name files or folders to send\n")
    assert sandbox.cli("scan") == (2, "", "localsend-panel: the service isn't running (systemctl --user start localsend-panel)\n")
    assert sandbox.cli("status") == (0, "{}\n", "")


def test_service_identity_files_and_info(peer):
    status, info = peer.get("/info")
    assert status == 200
    assert info == {"alias": "Tester", "version": "2.1", "deviceModel": "Linux", "deviceType": "desktop",
                    "fingerprint": peer.fingerprint(), "port": PORT, "protocol": "https", "download": False}
    assert peer.get("/elsewhere") == (404, {"message": "not found"})
    assert peer.call("POST", "/elsewhere", {}) == (404, {"message": "not found"})
    assert mode_of(peer.config / "localsend-panel" / "key.pem") == 0o600
    assert mode_of(peer.socket_path) == 0o600
    assert json.loads((peer.config / "localsend-panel" / "settings.json").read_text()) == {"receiving": True, "trusted": {}, "last": ""}
    state = peer.state()
    assert set(state) == {"alias", "port", "ips", "destination", "receiving", "last", "devices", "incoming", "outgoing",
                          "received", "recent", "screenshot", "trusted", "updated"}
    assert (state["alias"], state["port"], state["ips"], state["destination"]) == ("Tester", PORT, ["127.0.0.1"], str(peer.dest))
    assert ["-4", "-o", "addr", "show", "scope", "global"] in peer.calls("ip")
    code, stdout, _ = peer.cli("status")
    assert code == 0 and json.loads(stdout)["alias"] == "Tester" and stdout.startswith('{\n "alias"')


def test_register_lists_the_device_and_probes_it(peer):
    status, info = peer.call("POST", "/register", peer.sender_info())
    assert status == 200 and info["alias"] == "Tester"
    state = peer.wait_state(lambda state: state["devices"], "the device")
    device = state["devices"][0]
    assert {key: device[key] for key in ("fingerprint", "alias", "ip", "port", "protocol", "deviceModel", "deviceType",
                                         "alive", "misses", "online", "trusted")} == {
        "fingerprint": "FPPHONE", "alias": "Phone", "ip": "127.0.0.1", "port": peer.device.port, "protocol": "https",
        "deviceModel": "Pixel", "deviceType": "mobile", "alive": True, "misses": 0, "online": True, "trusted": False}
    probe = wait_for(lambda: peer.device.of("/info"), 10, "a probe")[0]
    assert probe["path"] == API + "/info?fingerprint=" + peer.fingerprint()
    peer.device.identity = dict(peer.device.identity, alias="Phone 2", fingerprint="FPNEW")
    peer.call("POST", "/register", peer.sender_info(alias="Phone 2", fingerprint="FPNEW"))
    devices = peer.wait_state(lambda state: [device["alias"] for device in state["devices"]] == ["Phone 2"], "replacement")["devices"]
    assert devices[0]["fingerprint"] == "FPNEW"
    peer.device.info_status = 500
    peer.wait_state(lambda state: state["devices"] and not state["devices"][0]["online"], "the device to drop", 15)
    assert peer.wait_state(lambda state: state["devices"][0]["misses"] >= 1)["devices"][0]["alive"] is False


def test_multicast_announcement_is_answered(peer):
    peer.device.identity = dict(peer.device.identity, alias="Laptop", fingerprint="FPMC")
    sender = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sender.sendto(json.dumps(dict(peer.sender_info(alias="Laptop", fingerprint="FPMC"), announce=True)).encode(), ("127.0.0.1", PORT))
    sender.sendto(json.dumps({"fingerprint": peer.fingerprint(), "alias": "Me"}).encode(), ("127.0.0.1", PORT))
    sender.sendto(b"not json", ("127.0.0.1", PORT))
    sender.close()
    register = wait_for(lambda: peer.device.of("/register"), 10, "the register reply")[0]
    body = json.loads(register["body"])
    assert body["alias"] == "Tester" and body["fingerprint"] == peer.fingerprint()
    assert register["headers"]["Content-Type"] == "application/json"
    devices = peer.wait_state(lambda state: state["devices"], "the device")["devices"]
    assert [device["alias"] for device in devices] == ["Laptop"]


def test_text_message_is_kept_and_notified(peer):
    files = {"t": {"id": "t", "fileName": "message.txt", "size": 5, "fileType": "text/plain", "preview": "hello"}}
    assert peer.call("POST", "/prepare-upload", {"info": peer.sender_info(), "files": files}) == (204, None)
    state = peer.wait_state(lambda state: state["received"], "the message")
    entry = state["received"][0]
    assert {key: entry[key] for key in ("kind", "name", "text", "from", "size")} == {
        "kind": "text", "name": "Message", "text": "hello", "from": "Phone", "size": 5}
    assert json.loads((peer.state_home / "localsend-panel" / "history.json").read_text())[0]["text"] == "hello"
    notice = wait_for(lambda: peer.calls("notify-send"), 5, "the notification")[0]
    assert notice == ["-a", "LocalSend", "-u", "normal", "-A", "copy=Copy", "--wait", "Message from Phone", "hello"]


def test_copy_from_a_text_notification(peer):
    (peer.log / "choice").write_text("copy")
    files = {"t": {"id": "t", "fileName": "m.txt", "size": 2, "fileType": "text/plain", "preview": "hi"}}
    peer.call("POST", "/prepare-upload", {"info": peer.sender_info(), "files": files})
    assert wait_for(lambda: peer.calls("wl-copy"), 5, "the copy") == [["--", "hi"]]


def test_refusals_before_asking(peer):
    assert peer.call("POST", "/prepare-upload", {"info": peer.sender_info(), "files": {}}) == (400, {"message": "no files"})
    assert peer.ctl({"cmd": "receive", "on": False}) == {"ok": True}
    files = {"a": file_meta("a.txt", 3)}
    assert peer.call("POST", "/prepare-upload", {"info": peer.sender_info(), "files": files}) == (403, {"message": "receiving is off"})
    assert peer.wait_state(lambda state: state["receiving"] is False)
    assert peer.cli("receive", "on") == (0, "", "")
    assert peer.wait_state(lambda state: state["receiving"] is True)
    status, body = peer.call("POST", "/prepare-upload", raw=b"{oops")
    assert status == 500 and body["message"].startswith("Expecting")


def test_accept_then_upload(peer):
    files = {"a": file_meta("photo.png", 6, "image/png"), "b": file_meta("dir/notes.txt", 4, "text/plain")}
    incoming, (status, reply) = ask_and_answer(peer, files, "accept")
    assert (incoming["from"], incoming["fromFingerprint"], incoming["count"], incoming["total"]) == ("Phone", "FPPHONE", 2, 10)
    assert incoming["files"] == [{"name": "photo.png", "size": 6, "type": "image/png"},
                                 {"name": "dir/notes.txt", "size": 4, "type": "text/plain"}]
    ask = peer.calls("notify-send")[0]
    assert ask == ["-a", "LocalSend", "-u", "normal", "-i", "phone", "-t", "0", "-A", "decline=Decline", "-A", "accept=Accept",
                   "-A", "always=Always accept", "--wait", "--print-id", "Phone wants to send 2 files",
                   "10 B · to " + str(peer.dest)]
    assert status == 200 and set(reply["files"]) == {"a", "b"} and len(reply["sessionId"]) == 32
    receiving = peer.wait_state(lambda state: state["incoming"]["state"] == "receiving")["incoming"]
    assert receiving["sessionId"] == reply["sessionId"]
    assert peer.upload(reply["sessionId"], "a", "wrong", b"xxxxxx") == 403
    assert peer.upload("nope", "a", reply["files"]["a"], b"xxxxxx") == 403
    assert peer.upload(reply["sessionId"], "a", reply["files"]["a"], b"PNGDAT") == 200
    assert peer.upload(reply["sessionId"], "b", reply["files"]["b"], b"note", chunked=True) == 200
    done = peer.wait_state(lambda state: state["incoming"]["state"] == "done")
    assert done["incoming"]["saved"] == [str(peer.dest / "photo.png"), str(peer.dest / "dir" / "notes.txt")]
    assert done["incoming"]["bytes"] == 10
    assert (peer.dest / "photo.png").read_bytes() == b"PNGDAT" and (peer.dest / "dir" / "notes.txt").read_bytes() == b"note"
    assert [entry["name"] for entry in done["received"]] == ["notes.txt", "photo.png"]
    assert done["received"][1]["type"] == "image/png" and done["received"][1]["path"] == str(peer.dest / "photo.png")
    notice = wait_for(lambda: peer.calls("notify-send")[1:], 5, "the received notification")[0]
    assert notice == ["-a", "LocalSend", "-u", "normal", "-i", str(peer.dest / "photo.png"), "-A", "folder=Show in folder",
                      "-A", "open=Open", "--wait", "Received 2 files", "From Phone · 10 B"]


@pytest.mark.parametrize("names, summary, icon", [
    (["one.bin"], "Received one.bin", "folder-download"),
    (["one.png"], "Received a photo", "{dest}/one.png"),
    (["a.png", "b.jpg"], "Received 2 photos", "{dest}/a.png"),
])
def test_received_notification_wording(peer, names, summary, icon):
    (peer.log / "choice").write_text("open")
    files = {"f%d" % index: file_meta(name, 1) for index, name in enumerate(names)}
    _, (status, reply) = ask_and_answer(peer, files, "accept")
    for file_id in files:
        assert peer.upload(reply["sessionId"], file_id, reply["files"][file_id], b"x") == 200
    notice = wait_for(lambda: peer.calls("notify-send")[1:], 5, "the notification")[0]
    assert notice[notice.index("-i") + 1] == icon.format(dest=peer.dest) and notice[-2] == summary
    assert wait_for(lambda: peer.calls("xdg-open"), 5, "the open") == [[str(peer.dest / names[0])]]


def test_answer_from_the_notification(peer):
    (peer.log / "choice").write_text("accept")
    status, reply = peer.call("POST", "/prepare-upload", {"info": peer.sender_info(), "files": {"a": file_meta("a.txt", 1)}})
    assert status == 200 and list(reply["files"]) == ["a"]


def test_always_trusts_the_sender(peer):
    files = {"a": file_meta("a.txt", 1)}
    _, (status, reply) = ask_and_answer(peer, files, "always")
    assert status == 200
    state = peer.wait_state(lambda state: state["trusted"])
    assert state["trusted"] == [{"fingerprint": "FPPHONE", "alias": "Phone"}]
    assert peer.upload(reply["sessionId"], "a", reply["files"]["a"], b"1") == 200
    peer.wait_state(lambda state: state["incoming"]["state"] == "done")
    asked = len([call for call in peer.calls("notify-send") if "--print-id" in call])
    status, _ = peer.call("POST", "/prepare-upload", {"info": peer.sender_info(), "files": files})
    assert status == 200
    assert len([call for call in peer.calls("notify-send") if "--print-id" in call]) == asked
    assert peer.ctl({"cmd": "forget"}) == {"ok": True}
    assert peer.wait_state(lambda state: state["trusted"] == [])
    assert json.loads((peer.config / "localsend-panel" / "settings.json").read_text())["trusted"] == {}


def test_decline_and_busy(peer):
    thread, result = peer.prepare_async({"a": file_meta("a.txt", 1)})
    incoming = peer.wait_state(lambda state: (state.get("incoming") or {}).get("state") == "asking")["incoming"]
    assert peer.call("POST", "/prepare-upload", {"info": peer.sender_info("Other", "FPO"), "files": {"b": file_meta("b", 1)}}) == (409, {"message": "busy"})
    assert peer.ctl({"cmd": "answer", "id": incoming["id"], "action": "decline"}) == {"ok": True}
    thread.join(10)
    assert result["answer"] == (403, {"message": "declined"})
    assert peer.wait_state(lambda state: state["incoming"]["state"] == "declined")["incoming"]["ended"]
    assert peer.ctl({"cmd": "answer", "id": "missing", "action": "accept"}) == {"ok": False, "error": "no request missing waiting"}
    assert peer.cli("answer", "missing", "accept") == (1, "", "localsend-panel: no request missing waiting\n")
    assert peer.ctl({"cmd": "dismiss"}) == {"ok": True}
    assert peer.wait_state(lambda state: state["incoming"] is None)


def test_answering_closes_a_waiting_notification(peer):
    (peer.log / "block").write_text("")
    thread, result = peer.prepare_async({"a": file_meta("a.txt", 1)})
    incoming = peer.wait_state(lambda state: (state.get("incoming") or {}).get("state") == "asking")["incoming"]
    wait_for(lambda: peer.calls("notify-send"), 5, "the question")
    time.sleep(0.3)
    peer.ctl({"cmd": "answer", "id": incoming["id"], "action": "decline"})
    thread.join(10)
    assert result["answer"][0] == 403
    assert peer.calls("gdbus") == [["call", "--session", "--dest", "org.freedesktop.Notifications", "--object-path",
                                    "/org/freedesktop/Notifications", "--method",
                                    "org.freedesktop.Notifications.CloseNotification", "41"]]


def test_sender_that_stops_waiting_cancels_the_question(peer):
    raw = socket.create_connection(("127.0.0.1", PORT))
    context = ssl.create_default_context()
    context.check_hostname = False
    context.verify_mode = ssl.CERT_NONE
    tls = context.wrap_socket(raw)
    body = json.dumps({"info": peer.sender_info(), "files": {"a": file_meta("a.txt", 1)}}).encode()
    tls.sendall(b"POST " + API.encode() + b"/prepare-upload HTTP/1.1\r\nHost: x\r\nContent-Length: "
                + str(len(body)).encode() + b"\r\n\r\n" + body)
    peer.wait_state(lambda state: (state.get("incoming") or {}).get("state") == "asking")
    tls.close()
    incoming = peer.wait_state(lambda state: state["incoming"]["state"] == "cancelled", "the cancel")["incoming"]
    assert incoming["error"] == "Phone stopped waiting"


def test_short_upload_fails_the_transfer(peer):
    _, (status, reply) = ask_and_answer(peer, {"a": file_meta("big.bin", 10)}, "accept")
    assert peer.upload(reply["sessionId"], "a", reply["files"]["a"], b"12345", length=5) == 500
    incoming = peer.wait_state(lambda state: state["incoming"]["state"] == "failed")["incoming"]
    assert incoming["error"] == "The connection to Phone was lost"
    assert os.listdir(peer.dest) == []
    notice = wait_for(lambda: peer.calls("notify-send")[1:], 5, "the notification")[0]
    assert notice == ["-a", "LocalSend", "-u", "normal", "Receiving from Phone stopped", "The connection to Phone was lost"]


def test_names_are_made_safe_and_unique(peer):
    (peer.dest / "same.txt").write_text("old")
    files = {"a": file_meta("../../escape.txt", 1), "b": file_meta("same.txt", 1), "c": file_meta("", 1),
             "d": file_meta("a\\b.txt", 1)}
    _, (_, reply) = ask_and_answer(peer, files, "accept")
    for file_id in files:
        assert peer.upload(reply["sessionId"], file_id, reply["files"][file_id], b"n") == 200
    saved = peer.wait_state(lambda state: state["incoming"]["state"] == "done")["incoming"]["saved"]
    assert saved == [str(peer.dest / "escape.txt"), str(peer.dest / "same (1).txt"), str(peer.dest / "file"),
                     str(peer.dest / "a" / "b.txt")]


def test_sender_cancels_the_session(peer):
    _, (_, reply) = ask_and_answer(peer, {"a": file_meta("a.txt", 1)}, "accept")
    assert peer.call("POST", "/cancel?sessionId=" + reply["sessionId"]) == (200, None)
    incoming = peer.wait_state(lambda state: state["incoming"]["state"] == "cancelled")["incoming"]
    assert incoming["error"] == "Cancelled on Phone"
    assert peer.upload(reply["sessionId"], "a", reply["files"]["a"], b"1") == 403


def target(peer):
    return "127.0.0.1:%d" % peer.device.port


def test_send_a_file(peer):
    source = peer.root / "hello.txt"
    source.write_bytes(b"hello world")
    assert peer.cli("send", "--to", target(peer), str(source)) == (0, "", "")
    outgoing = peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "done", "the send")["outgoing"]
    assert {key: outgoing[key] for key in ("to", "toFingerprint", "files", "count", "total", "bytes", "current", "error", "text")} == {
        "to": "127.0.0.1", "toFingerprint": "", "files": ["hello.txt"], "count": 1, "total": 11, "bytes": 11,
        "current": "hello.txt", "error": "", "text": ""}
    prepare = peer.device.of("/prepare-upload")[0]
    body = json.loads(prepare["body"])
    assert body["info"]["alias"] == "Tester" and body["info"]["fingerprint"] == peer.fingerprint()
    assert body["files"] == {"f0": {"id": "f0", "fileName": "hello.txt", "size": 11, "fileType": "text/plain"}}
    upload = peer.device.of("/upload")[0]
    assert upload["path"] == API + "/upload?sessionId=S1&fileId=f0&token=tok-f0"
    assert upload["headers"]["Content-Type"] == "text/plain" and upload["headers"]["Content-Length"] == "11"
    assert upload["body"] == b"hello world"
    notice = wait_for(lambda: peer.calls("notify-send"), 5, "the notification")[0]
    assert notice == ["-a", "LocalSend", "-u", "normal", "Sent to 127.0.0.1", "hello.txt"]
    assert peer.ctl({"cmd": "dismiss"}) == {"ok": True}
    assert peer.wait_state(lambda state: state["outgoing"] is None)


def test_send_a_folder_to_a_known_device(peer):
    folder = peer.root / "album"
    (folder / "inner").mkdir(parents=True)
    (folder / "b.jpg").write_bytes(b"bb")
    (folder / "a.weird").write_bytes(b"a")
    (folder / "inner" / "c.txt").write_bytes(b"ccc")
    peer.call("POST", "/register", peer.sender_info())
    peer.wait_state(lambda state: state["devices"])
    assert peer.ctl({"cmd": "send", "to": "Phone", "paths": [str(folder) + "/"]})["ok"]
    outgoing = peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "done")["outgoing"]
    assert outgoing["files"] == ["album/a.weird", "album/b.jpg", "album/inner/c.txt"] and outgoing["to"] == "Phone"
    meta = json.loads(peer.device.of("/prepare-upload")[0]["body"])["files"]
    assert meta["f0"]["fileType"] == "application/octet-stream" and meta["f1"]["fileType"] == "image/jpeg"
    assert [request["body"] for request in peer.device.of("/upload")] == [b"a", b"bb", b"ccc"]
    assert wait_for(lambda: peer.calls("notify-send"), 5, "the notification")[0][-2:] == ["Sent to Phone", "3 files"]
    assert peer.wait_state(lambda state: state["last"] == "FPPHONE")
    assert json.loads((peer.config / "localsend-panel" / "settings.json").read_text())["last"] == "FPPHONE"


def test_send_text_picks_the_last_device(peer):
    peer.call("POST", "/register", peer.sender_info())
    peer.wait_state(lambda state: state["devices"])
    peer.device.prepare_status = 204
    assert peer.cli("text", "-", stdin="hi there") == (0, "", "")
    outgoing = peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "done")["outgoing"]
    assert (outgoing["files"], outgoing["total"], outgoing["text"]) == (["Message"], 0, "hi there")
    meta = json.loads(peer.device.of("/prepare-upload")[0]["body"])["files"]
    assert meta == {"t": {"id": "t", "fileName": "message.txt", "size": 8, "fileType": "text/plain", "preview": "hi there"}}


@pytest.mark.parametrize("status, state, error", [
    (403, "declined", "declined on 127.0.0.1"),
    (409, "failed", "127.0.0.1 is busy with another transfer"),
    (401, "failed", "127.0.0.1 asks for a PIN, which this panel can't give"),
    (500, "failed", "HTTP 500"),
])
def test_send_refused_by_the_device(peer, status, state, error):
    source = peer.root / "a.txt"
    source.write_text("a")
    peer.device.prepare_status = status
    peer.ctl({"cmd": "send", "to": target(peer), "paths": [str(source)]})
    outgoing = peer.wait_state(lambda current: (current.get("outgoing") or {}).get("state") == state)["outgoing"]
    assert outgoing["error"] == error and outgoing["ended"]


def test_send_upload_refused(peer):
    source = peer.root / "a.txt"
    source.write_text("a")
    peer.device.upload_status = 500
    peer.ctl({"cmd": "send", "to": target(peer), "paths": [str(source)]})
    outgoing = peer.wait_state(lambda current: (current.get("outgoing") or {}).get("state") == "failed")["outgoing"]
    assert outgoing["error"] == "127.0.0.1 refused a.txt (HTTP 500)"


def test_send_to_a_silent_device(peer):
    source = peer.root / "a.txt"
    source.write_text("a")
    closed = socket.socket()
    closed.bind(("127.0.0.1", 0))
    port = closed.getsockname()[1]
    closed.close()
    peer.ctl({"cmd": "send", "to": "127.0.0.1:%d" % port, "paths": [str(source)]})
    outgoing = peer.wait_state(lambda current: (current.get("outgoing") or {}).get("state") == "failed")["outgoing"]
    assert outgoing["error"] == "127.0.0.1 isn't answering. Is LocalSend open on it?"


def test_one_send_at_a_time_and_cancel(peer):
    source = peer.root / "a.txt"
    source.write_text("a")
    peer.device.release.clear()
    assert peer.ctl({"cmd": "send", "to": target(peer), "paths": [str(source)]})["ok"]
    assert peer.ctl({"cmd": "send", "to": target(peer), "paths": [str(source)]}) == {"ok": False, "error": "a send is already running"}
    assert peer.cli("cancel") == (0, "", "")
    peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "cancelled")
    peer.device.release.set()
    time.sleep(0.5)
    assert peer.state()["outgoing"]["state"] == "cancelled"
    assert peer.device.of("/upload") == []


@pytest.mark.parametrize("message, error", [
    ({"cmd": "bogus"}, "unknown command bogus"),
    ({}, "unknown command None"),
    ({"cmd": "text", "text": "   "}, "empty message"),
    ({"cmd": "text", "text": "hi"}, "no device available: open LocalSend on it, on the same network"),
    ({"cmd": "send", "to": "nobody", "paths": ["/x"]}, "no device available: open LocalSend on it, on the same network"),
    ({"cmd": "send", "to": "127.0.0.1", "paths": ["/does/not/exist"]}, "not found: /does/not/exist"),
    ({"cmd": "screenshot", "to": "127.0.0.1"}, "no screenshots yet"),
])
def test_control_errors(peer, message, error):
    assert peer.ctl(message) == {"ok": False, "error": error}


def test_control_unreadable_line(peer):
    reply = peer.ctl("not an object")
    assert reply["ok"] is False and "get" in reply["error"]


def test_send_an_empty_folder(peer):
    (peer.root / "empty").mkdir()
    assert peer.ctl({"cmd": "send", "to": "127.0.0.1", "paths": [str(peer.root / "empty")]}) == {"ok": False, "error": "nothing to send"}


def test_screenshot_and_recent_files(peer):
    old, new = peer.shots / "old.png", peer.shots / "new.png"
    old.write_bytes(b"o")
    new.write_bytes(b"nn")
    os.utime(old, (1000, 1000))
    (peer.shots / "notes.txt").write_text("x")
    for index, name in enumerate(("one.txt", "two.pdf", ".hidden", "part.part", "three", "four", "five", "six")):
        (peer.downloads / name).write_text(name)
        os.utime(peer.downloads / name, (2000 + index, 2000 + index))
    assert peer.cli("scan") == (0, "", "")
    state = peer.wait_state(lambda state: state["screenshot"] and len(state["recent"]) == 5)
    assert state["screenshot"] == {"name": "new.png", "path": str(new), "time": os.path.getmtime(new), "size": 2}
    assert [entry["name"] for entry in state["recent"]] == ["six", "five", "four", "three", "two.pdf"]
    assert state["recent"][4] == {"name": "two.pdf", "path": str(peer.downloads / "two.pdf"), "size": 7, "time": 2001.0,
                                  "type": "application/pdf"}
    assert peer.ctl({"cmd": "screenshot", "to": target(peer)})["ok"]
    outgoing = peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "done")["outgoing"]
    assert outgoing["files"] == ["new.png"]


def clip(peer, types, payloads):
    folder = peer.log / "clip"
    (folder / "types").write_text("\n".join(types))
    for name, value in payloads.items():
        (folder / name.replace("/", "_")).write_bytes(value)


def test_clipboard_text(peer):
    clip(peer, ["text/plain"], {"text": b"copied"})
    peer.device.prepare_status = 204
    assert peer.ctl({"cmd": "clipboard", "to": target(peer)})["ok"]
    outgoing = peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "done")["outgoing"]
    assert outgoing["text"] == "copied"
    assert ["--no-newline"] in peer.calls("wl-paste")


def test_clipboard_image(peer):
    clip(peer, ["text/html", "image/jpeg"], {"image/jpeg": b"JPEG"})
    assert peer.ctl({"cmd": "clipboard", "to": target(peer)})["ok"]
    outgoing = peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "done")["outgoing"]
    assert outgoing["files"][0].startswith("Clipboard ") and outgoing["files"][0].endswith(".jpg")
    assert peer.device.of("/upload")[0]["body"] == b"JPEG"
    assert os.path.exists(peer.run / "localsend-panel" / outgoing["files"][0])


def test_clipboard_files(peer):
    source = peer.root / "with space.txt"
    source.write_text("s")
    clip(peer, ["text/uri-list"], {"text/uri-list": b"file://" + str(source).replace(" ", "%20").encode() + b"\nhttps://x\n"})
    assert peer.ctl({"cmd": "clipboard", "to": target(peer)})["ok"]
    outgoing = peer.wait_state(lambda state: (state.get("outgoing") or {}).get("state") == "done")["outgoing"]
    assert outgoing["files"] == ["with space.txt"]


def test_clipboard_empty(peer):
    clip(peer, [], {"text": b""})
    assert peer.ctl({"cmd": "clipboard"}) == {"ok": False, "error": "the clipboard is empty"}


def test_pick_reopens_the_panel(peer):
    assert peer.ctl({"cmd": "pick"}) == {"ok": True}
    assert wait_for(lambda: peer.calls("qs"), 10, "the panel") == [["ipc", "call", "panel", "open", "localsend"]]


def test_settings_survive_a_restart(sandbox):
    sandbox.start()
    sandbox.ctl({"cmd": "receive", "on": False})
    sandbox.wait_state(lambda state: state["receiving"] is False)
    sandbox.process.kill()
    sandbox.process.wait()
    os.remove(sandbox.socket_path)
    os.remove(sandbox.state_file)
    sandbox.start()
    assert sandbox.wait_state(lambda state: state["receiving"] is False)
