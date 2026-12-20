import io
import json
import os
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request

import pytest

from conftest import json_lines, load_helper, mode_of, run_main

CLIENT_ID = "0123456789abcdef0123456789ABCDEF"
COVER = "https://i.scdn.co/image/cover"


class FakeResponse:
    def __init__(self, body=b"", content_type="application/json"):
        self.body = body
        self.headers = {"Content-Type": content_type}

    def read(self, limit=-1):
        return self.body if limit < 0 else self.body[:limit]

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False


class FakeSpotify:
    def __init__(self):
        self.calls = []
        self.routes = {}
        self.errors = {}

    def on(self, method, path, value):
        self.routes[(method, path)] = value

    def fail(self, method, path, status, body):
        self.errors.setdefault((method, path), []).append((status, body))

    def __call__(self, request, timeout=None):
        url = request.full_url
        method = request.get_method()
        parsed = urllib.parse.urlsplit(url)
        path = parsed.path.replace("/v1", "", 1) if parsed.hostname == "api.spotify.com" else url
        query = dict(urllib.parse.parse_qsl(parsed.query))
        body = request.data
        self.calls.append({"method": method, "path": path, "query": query, "body": body, "timeout": timeout,
                           "auth": request.unredirected_hdrs.get("Authorization"), "headers": dict(request.headers)})
        if url.startswith(COVER):
            return FakeResponse(b"\xff\xd8image", "image/jpeg")
        if parsed.hostname == "accounts.spotify.com":
            value = self.routes.get(("POST", "token"))
            if isinstance(value, tuple):
                raise urllib.error.HTTPError(url, value[0], "x", {}, io.BytesIO(json.dumps(value[1]).encode()))
            return FakeResponse(json.dumps(value).encode())
        pending = self.errors.get((method, path))
        if pending:
            status, error = pending.pop(0)
            raise urllib.error.HTTPError(url, status, "x", {}, io.BytesIO(json.dumps(error).encode()))
        value = self.routes.get((method, path))
        if callable(value):
            value = value(query)
        return FakeResponse(json.dumps(value).encode() if value is not None else b"")


@pytest.fixture
def spotify(xdg_dirs, monkeypatch):
    module = load_helper("spotify-panel")
    fake = FakeSpotify()
    commands = []

    def run(args, **kwargs):
        commands.append(args)
        return subprocess.CompletedProcess(args, 1, "[]", "")

    monkeypatch.setattr(urllib.request, "urlopen", fake)
    monkeypatch.setattr(module.subprocess, "run", run)
    monkeypatch.setattr(module.subprocess, "Popen", lambda args, **kwargs: commands.append(args))
    monkeypatch.setattr(module.time, "sleep", lambda seconds: None)
    module.fake = fake
    module.commands = commands
    module.state = xdg_dirs["state"] / "spotify-panel"
    module.cache = xdg_dirs["cache"] / "spotify-panel"
    return module


def signed_in(spotify, expires_at=None):
    spotify.state.mkdir(parents=True, exist_ok=True)
    (spotify.state / "config.json").write_text(json.dumps({"client_id": CLIENT_ID.lower(), "start_on": "this-pc"}))
    token = {"access_token": "AT", "refresh_token": "RT", "expires_at": expires_at or time.time() + 3600}
    (spotify.state / "token.json").write_text(json.dumps(token))


def call(spotify, *argv):
    code, stdout, stderr = run_main(spotify, list(argv))
    assert code == 0 and stderr == ""
    lines = json_lines(stdout)
    assert len(lines) == 1
    return lines[0]


@pytest.mark.parametrize("argv", [[], ["-h"], ["--help"], ["help"]])
def test_help_prints_usage(spotify, argv):
    code, stdout, _ = run_main(spotify, argv)
    assert code == 0 and stdout.startswith("usage: spotify-panel COMMAND [ARGS]\n")
    assert stdout.endswith('key "spotify": port, launcher.\n')


def test_unknown_command(spotify):
    assert call(spotify, "dance") == {"error": "usage", "message": "Unknown command: dance"}


def test_status_before_setup(spotify, quickshell_settings):
    quickshell_settings("settings.json", {"spotify": {"port": 9001}})
    assert call(spotify, "status") == {"client_id": False, "signed_in": False, "name": "", "start_on": "",
                                       "redirect": "http://127.0.0.1:9001/callback",
                                       "dashboard": "https://developer.spotify.com/dashboard"}


def test_status_ignores_a_bad_port(spotify, quickshell_settings):
    quickshell_settings("settings.json", {"spotify": {"port": 80}})
    assert call(spotify, "status")["redirect"] == "http://127.0.0.1:8898/callback"


def test_setup_saves_a_private_config_and_drops_an_old_token(spotify):
    signed_in(spotify)
    status = call(spotify, "setup", "--client-id", " " + CLIENT_ID.replace("0", "1") + " ", "--start-on", "ask")
    assert status["client_id"] and not status["signed_in"] and status["start_on"] == "ask"
    config = spotify.state / "config.json"
    assert json.loads(config.read_text()) == {"client_id": CLIENT_ID.replace("0", "1").lower(), "start_on": "ask"}
    assert mode_of(config) == 0o600
    assert not (spotify.state / "token.json").exists()


def test_setup_keeps_the_token_for_the_same_client(spotify):
    signed_in(spotify)
    call(spotify, "setup", "--client-id", CLIENT_ID.lower(), "--unknown")
    assert (spotify.state / "token.json").exists()


@pytest.mark.parametrize("argv, error", [
    (["--client-id", "short"], {"error": "bad_client_id", "message": "A Client ID is 32 letters and digits"}),
    (["--client-id"], {"error": "bad_client_id", "message": "A Client ID is 32 letters and digits"}),
    (["--start-on", "never"], {"error": "usage", "message": "start-on is this-pc, last or ask"}),
])
def test_setup_refuses_bad_values(spotify, argv, error):
    assert call(spotify, "setup", *argv) == error


def test_logout_forgets_token_and_home_cache(spotify):
    signed_in(spotify)
    spotify.cache.mkdir(parents=True)
    (spotify.cache / "home.json").write_text("{}")
    assert call(spotify, "logout") == {"ok": True}
    assert not (spotify.state / "token.json").exists() and not (spotify.cache / "home.json").exists()
    assert call(spotify, "logout") == {"ok": True}


def test_commands_need_setup_and_sign_in(spotify):
    assert call(spotify, "now") == {"error": "not_set_up", "message": "Add your Spotify app's Client ID first"}
    assert call(spotify, "login") == {"error": "not_set_up", "message": "Add your Spotify app's Client ID first"}
    call(spotify, "setup", "--client-id", CLIENT_ID)
    assert call(spotify, "now") == {"error": "signed_out", "message": "Sign in with Spotify"}


def test_expired_token_is_refreshed_and_saved(spotify):
    signed_in(spotify, expires_at=1)
    spotify.fake.on("POST", "token", {"access_token": "NEW", "expires_in": 600})
    spotify.fake.on("GET", "/me/player", None)
    assert call(spotify, "now") == {"active": False}
    token_call, player_call = spotify.fake.calls
    assert dict(urllib.parse.parse_qsl(token_call["body"].decode())) == {
        "grant_type": "refresh_token", "refresh_token": "RT", "client_id": CLIENT_ID.lower()}
    assert player_call["auth"] == "Bearer NEW"
    token = json.loads((spotify.state / "token.json").read_text())
    assert token["access_token"] == "NEW" and token["refresh_token"] == "RT"
    assert time.time() + 500 < token["expires_at"] <= time.time() + 540
    assert mode_of(spotify.state / "token.json") == 0o600


def test_refused_refresh_signs_out(spotify):
    signed_in(spotify, expires_at=1)
    spotify.fake.on("POST", "token", (400, {"error": "invalid_grant"}))
    assert call(spotify, "now") == {"error": "signed_out", "message": "Spotify ended the sign-in. Sign in again"}


def test_unauthorised_call_retries_once_with_a_fresh_token(spotify):
    signed_in(spotify)
    spotify.fake.fail("GET", "/me/player", 401, {"error": {"message": "expired"}})
    spotify.fake.on("POST", "token", {"access_token": "NEW", "refresh_token": "RT2"})
    spotify.fake.on("GET", "/me/player", None)
    assert call(spotify, "now") == {"active": False}
    assert json.loads((spotify.state / "token.json").read_text())["refresh_token"] == "RT2"


@pytest.mark.parametrize("status, body, expected", [
    (429, {}, {"error": "busy", "message": "Spotify asks to slow down. Try again in a moment"}),
    (404, {"error": {"reason": "NO_ACTIVE_DEVICE"}}, {"error": "nothing_playing", "message": "Nothing is playing. Pick something first"}),
    (403, {"error": {"message": "Premium only", "reason": "PREMIUM"}}, {"error": "refused", "message": "Premium only", "reason": "PREMIUM"}),
    (500, {"error": "plain"}, {"error": "api", "message": "plain", "status": 500}),
    (502, {}, {"error": "api", "message": "Spotify answered 502", "status": 502}),
])
def test_api_errors(spotify, status, body, expected):
    signed_in(spotify)
    spotify.fake.fail("PUT", "/me/player/pause", status, body)
    assert call(spotify, "pause") == expected


def test_offline(spotify, monkeypatch):
    signed_in(spotify)

    def offline(request, timeout=None):
        raise urllib.error.URLError("down")

    monkeypatch.setattr(urllib.request, "urlopen", offline)
    assert call(spotify, "resume") == {"error": "offline", "message": "Can't reach Spotify"}


@pytest.mark.parametrize("argv, method, path, query, body", [
    (["pause"], "PUT", "/me/player/pause", {}, b""),
    (["resume"], "PUT", "/me/player/play", {}, b""),
    (["next"], "POST", "/me/player/next", {}, b""),
    (["prev"], "POST", "/me/player/previous", {}, b""),
    (["seek", "-5"], "PUT", "/me/player/seek", {"position_ms": "0"}, b""),
    (["seek", "1500"], "PUT", "/me/player/seek", {"position_ms": "1500"}, b""),
    (["shuffle", "on"], "PUT", "/me/player/shuffle", {"state": "true"}, b""),
    (["shuffle"], "PUT", "/me/player/shuffle", {"state": "false"}, b""),
    (["repeat", "track"], "PUT", "/me/player/repeat", {"state": "track"}, b""),
    (["repeat", "bogus"], "PUT", "/me/player/repeat", {"state": "off"}, b""),
    (["queue", "spotify:track:abc"], "POST", "/me/player/queue", {"uri": "spotify:track:abc"}, b""),
    (["transfer", "dev1"], "PUT", "/me/player", {}, b'{"device_ids": ["dev1"], "play": true}'),
    (["transfer"], "PUT", "/me/player", {}, b""),
])
def test_simple_player_commands(spotify, argv, method, path, query, body):
    signed_in(spotify)
    assert call(spotify, *argv) == {"ok": True}
    request = spotify.fake.calls[-1]
    assert (request["method"], request["path"], request["query"], request["body"]) == (method, path, query, body)
    assert request["auth"] == "Bearer AT" and request["timeout"] == 15


@pytest.mark.parametrize("argv, expected", [
    (["seek"], {"error": "usage", "message": "list index out of range"}),
    (["seek", "abc"], {"error": "usage", "message": "invalid literal for int() with base 10: 'abc'"}),
    (["queue", "spotify:album:x"], {"error": "usage", "message": "Queue a song"}),
    (["queue"], {"error": "usage", "message": "Queue a song"}),
    (["section", "nope"], {"error": "usage", "message": "Unknown section"}),
    (["section", "liked", "x"], {"error": "usage", "message": "invalid literal for int() with base 10: 'x'"}),
    (["open", "album", "bad/id"], {"error": "usage", "message": "Bad id"}),
    (["open", "show", "abc"], {"error": "usage", "message": "Open what?"}),
])
def test_usage_errors(spotify, argv, expected):
    signed_in(spotify)
    assert call(spotify, *argv) == expected


@pytest.mark.parametrize("command, message", [("next", "That's the last song here"), ("prev", "That's the first song here")])
def test_list_end(spotify, command, message):
    signed_in(spotify)
    path = "/me/player/next" if command == "next" else "/me/player/previous"
    spotify.fake.fail("POST", path, 403, {"error": {"message": "Player command failed: Restriction violated"}})
    assert call(spotify, command) == {"error": "list_end", "message": message}


def play_request(spotify):
    plays = [request for request in spotify.fake.calls if request["path"] == "/me/player/play"]
    assert len(plays) == 1
    return plays[0]["query"], json.loads(plays[0]["body"] or b"null")


@pytest.mark.parametrize("argv, query, body", [
    (["--context", "spotify:album:abc", "--offset", "3", "--device", "d1"], {"device_id": "d1"},
     {"context_uri": "spotify:album:abc", "offset": {"position": 3}}),
    (["--context", "spotify:playlist:p", "--offset", "spotify:track:t", "--device", "d1"], {"device_id": "d1"},
     {"context_uri": "spotify:playlist:p", "offset": {"uri": "spotify:track:t"}}),
    (["--uri", "spotify:track:a", "--uri", "spotify:track:b", "--offset", "spotify:track:b", "--device", "d1"],
     {"device_id": "d1"}, {"uris": ["spotify:track:a", "spotify:track:b"], "offset": {"position": 1}}),
    (["--uri", "spotify:track:a", "--offset", "spotify:track:z", "--device", "d1"], {"device_id": "d1"},
     {"uris": ["spotify:track:z", "spotify:track:a"], "offset": {"position": 0}}),
    (["--uri", "spotify:track:a", "--device", "d1"], {"device_id": "d1"}, {"uris": ["spotify:track:a"]}),
    (["--device", "d1"], {"device_id": "d1"}, None),
])
def test_play_arguments(spotify, argv, query, body):
    signed_in(spotify)
    assert call(spotify, "play", *argv) == {"ok": True}
    assert play_request(spotify) == (query, body)


def liked_tracks(query):
    return {"total": 2, "items": [{"track": {"type": "track", "id": "a", "uri": "spotify:track:a", "name": "A"}},
                                  {"track": {"type": "track", "id": "b", "uri": "spotify:track:b", "name": "B"}}]}


@pytest.mark.parametrize("argv, body", [
    (["--context", "liked", "--offset", "spotify:track:b"], {"uris": ["spotify:track:a", "spotify:track:b"], "offset": {"position": 1}}),
    (["--context", "spotify:user:me:collection", "--offset", "spotify:track:z"],
     {"uris": ["spotify:track:z", "spotify:track:a", "spotify:track:b"]}),
    (["--context", "liked", "--offset", "4"], {"uris": ["spotify:track:a", "spotify:track:b"]}),
])
def test_play_liked_songs(spotify, argv, body):
    signed_in(spotify)
    spotify.fake.on("GET", "/me/tracks", liked_tracks)
    assert call(spotify, "play", *argv, "--device", "d1") == {"ok": True}
    assert play_request(spotify) == ({"device_id": "d1"}, body)


@pytest.mark.parametrize("argv", [["--context", "https://open.spotify.com/x"], ["--uri", "spotify:track:a b"],
                                  ["--offset", "spotify:track:"], ["--uri"]])
def test_play_refuses_bad_links(spotify, argv):
    signed_in(spotify)
    assert call(spotify, "play", *argv, "--device", "d1") == {"error": "usage", "message": "Bad Spotify link"}


def test_play_offset_needs_a_number_or_uri(spotify):
    signed_in(spotify)
    assert call(spotify, "play", "--offset", "-1", "--device", "d1") == {"error": "usage", "message": "Bad Spotify link"}


def devices(*entries):
    return {"devices": [{"id": ident, "name": name, "type": kind, "is_active": active, "is_restricted": False}
                        for ident, name, kind, active in entries]}


def test_play_without_a_device_asks_when_configured(spotify):
    signed_in(spotify)
    call(spotify, "setup", "--start-on", "ask")
    spotify.fake.on("GET", "/me/player/devices", devices(("p1", "Phone", "Smartphone", False)))
    result = call(spotify, "play", "--uri", "spotify:track:a")
    assert result == {"error": "choose_device", "message": "Pick where to play",
                      "devices": [{"id": "p1", "name": "Phone", "type": "Smartphone", "active": False,
                                   "local": False, "restricted": False}]}


def test_play_with_an_active_device_sends_no_device(spotify):
    signed_in(spotify)
    spotify.fake.on("GET", "/me/player/devices", devices(("p1", "Phone", "Smartphone", True)))
    assert call(spotify, "play") == {"ok": True}
    assert play_request(spotify) == ({}, None)


def test_play_on_last_device(spotify):
    signed_in(spotify)
    call(spotify, "setup", "--start-on", "last")
    spotify.fake.on("GET", "/me/player/devices", devices(("p1", "Phone", "Smartphone", False), ("p2", "TV", "TV", False)))
    call(spotify, "play")
    assert play_request(spotify)[0] == {"device_id": "p1"}


def test_play_prefers_this_computer(spotify):
    signed_in(spotify)
    hostname = spotify.socket.gethostname()
    spotify.fake.on("GET", "/me/player/devices", devices(("p1", "Phone", "Smartphone", False),
                                                         ("c1", hostname.upper(), "Computer", False)))
    call(spotify, "play")
    assert play_request(spotify)[0] == {"device_id": "c1"}


def test_play_falls_back_to_an_unrestricted_computer_first(spotify):
    signed_in(spotify)
    spotify.fake.on("GET", "/me/player/devices", devices(("p1", "Phone", "Smartphone", False), ("c9", "Other PC", "Computer", False)))
    call(spotify, "play")
    assert play_request(spotify)[0] == {"device_id": "c9"}


def test_play_with_no_devices_opens_the_app(spotify):
    signed_in(spotify)
    spotify.fake.on("GET", "/me/player/devices", devices())
    assert call(spotify, "play") == {"error": "app_signin", "message": "Sign in to the Spotify app once; it's opening now"}
    assert spotify.commands[-1] == ["spotify-launcher"]


def test_play_waits_for_the_signed_in_app_and_remembers_it(spotify, monkeypatch):
    signed_in(spotify)
    prefs = spotify.HOME + "/.config/spotify/prefs"
    os.makedirs(os.path.dirname(prefs), exist_ok=True)
    with open(prefs, "w") as handle:
        handle.write("autologin.username=me\n")
    answers = [devices(), devices(), devices(), devices(("n1", "New PC", "Computer", False))]
    spotify.fake.on("GET", "/me/player/devices", lambda query: answers.pop(0) if len(answers) > 1 else answers[0])
    try:
        assert call(spotify, "play") == {"ok": True}
    finally:
        os.remove(prefs)
    assert play_request(spotify)[0] == {"device_id": "n1"}
    assert json.loads((spotify.state / "local-device.json").read_text()) == {"name": "New PC"}
    assert ["pgrep", "-x", "spotify"] in spotify.commands


def test_toggle(spotify):
    signed_in(spotify)
    spotify.fake.on("GET", "/me/player", {"is_playing": True, "item": {}, "device": {}})
    assert call(spotify, "toggle") == {"ok": True}
    assert spotify.fake.calls[-1]["path"] == "/me/player/pause"
    spotify.fake.on("GET", "/me/player", {"is_playing": False, "item": {}, "device": {}})
    call(spotify, "toggle")
    assert spotify.fake.calls[-1]["path"] == "/me/player/play"


def test_toggle_starts_playback_on_a_picked_device(spotify):
    signed_in(spotify)
    call(spotify, "setup", "--start-on", "last")
    spotify.fake.on("GET", "/me/player", None)
    spotify.fake.on("GET", "/me/player/devices", devices(("p1", "Phone", "Smartphone", False)))
    assert call(spotify, "toggle") == {"ok": True}
    last = spotify.fake.calls[-1]
    assert (last["method"], last["path"], json.loads(last["body"])) == ("PUT", "/me/player", {"device_ids": ["p1"], "play": True})


def test_now_playing(spotify):
    signed_in(spotify)
    spotify.fake.on("GET", "/me/player", {
        "is_playing": True, "progress_ms": 1200, "shuffle_state": True, "repeat_state": "context",
        "context": {"uri": "spotify:album:x"}, "device": {"id": "d", "name": "Desk", "type": "Computer", "volume_percent": 40},
        "item": {"uri": "spotify:track:t", "name": "Song", "duration_ms": 1000,
                 "artists": [{"name": "A"}, {"name": "B"}], "album": {"name": "LP", "images": [
                     {"url": COVER + "1", "width": 640}, {"url": COVER + "2", "width": 64},
                     {"url": "https://evil.example/x", "width": 64}]}}})
    result = call(spotify, "now")
    assert abs(result.pop("at") - time.time() * 1000) < 5000
    image = result["item"].pop("image")
    assert image.startswith(str(spotify.cache / "covers")) and image.endswith(".jpg") and os.path.exists(image)
    assert result == {"active": True, "playing": True, "progress": 1200, "shuffle": True, "repeat": "context",
                      "context": "spotify:album:x",
                      "item": {"uri": "spotify:track:t", "title": "Song", "sub": "A, B · LP", "duration": 1000},
                      "device": {"id": "d", "name": "Desk", "type": "Computer", "volume": 40}}
    assert [request["path"] for request in spotify.fake.calls if request["path"].startswith("https://")] == [COVER + "2"]


def test_home_builds_rows_and_caches_them(spotify):
    signed_in(spotify)
    playlist = {"id": "p1", "uri": "spotify:playlist:p1", "name": "Mine", "images": [{"url": COVER, "width": 300}],
                "owner": {"id": "me"}, "items": {"total": 1}}
    spotify.fake.on("GET", "/me/player/recently-played", {"items": [
        {"track": {"uri": "spotify:track:1"}, "context": {"type": "collection", "uri": "spotify:user:me:collection"}},
        {"track": {"uri": "spotify:track:2"}, "context": {"type": "playlist", "uri": "spotify:playlist:p1"}},
        {"track": {"uri": "spotify:track:3"}, "context": {"type": "playlist", "uri": "spotify:playlist:p2"}},
        {"track": {"uri": "spotify:track:4"}, "context": {"type": "artist", "uri": "spotify:artist:ar"}},
        {"track": {"uri": "spotify:track:5", "album": {"uri": "spotify:album:al", "name": "LP", "release_date": "2020-01-01",
                                                      "artists": [{"name": "X"}], "total_tracks": 9}}},
        {"track": {"uri": "spotify:track:6"}, "context": {"type": "playlist", "uri": "spotify:playlist:p1"}},
    ]})
    spotify.fake.on("GET", "/me/playlists", {"total": 7, "items": [playlist, None]})
    spotify.fake.on("GET", "/me/tracks", {"total": 42})
    spotify.fake.on("GET", "/me/albums", {"total": 3})
    spotify.fake.on("GET", "/playlists/p2", {"id": "p2", "uri": "spotify:playlist:p2", "name": "Theirs",
                                             "owner": {"id": "spotify"}, "tracks": {"total": 50}})
    spotify.fake.on("GET", "/artists/ar", {"id": "ar", "uri": "spotify:artist:ar", "name": "Band"})
    result = call(spotify, "home")
    assert time.time() - result.pop("at") < 5
    assert result["counts"] == {"liked": 42, "playlists": 7, "albums": 3}
    assert [row["title"] for row in result["jump"]] == ["Liked Songs", "Mine", "Theirs", "Band", "LP"]
    assert result["jump"][2]["sub"] == "Made by Spotify" and result["jump"][2]["locked"]
    assert result["jump"][4] == {"kind": "album", "id": "", "uri": "spotify:album:al", "title": "LP", "sub": "X",
                                 "year": "2020", "image": "", "total": 9}
    assert result["playlists"][0] == {"kind": "liked", "id": "liked", "uri": "", "title": "Liked Songs",
                                      "sub": "42 songs", "image": "", "total": 42}
    assert result["playlists"][1]["sub"] == "1 song"
    assert result["playlists"][1]["image"] == result["jump"][1]["image"] == ""
    cached = json.loads((spotify.cache / "home.json").read_text())
    assert cached["jump"] == result["jump"] and cached["counts"] == result["counts"]
    playlist_fetch = [request for request in spotify.fake.calls if request["path"] == "/playlists/p2"][0]
    assert playlist_fetch["query"] == {"fields": "id,uri,name,images,owner(id),items(total),tracks(total)"}
    assert not [name for name in os.listdir(spotify.cache) if name.endswith(".tmp")]


def test_home_failure_is_not_cached(spotify):
    signed_in(spotify)
    spotify.fake.fail("GET", "/me/player/recently-played", 429, {})
    assert call(spotify, "home")["error"] == "busy"
    assert not (spotify.cache / "home.json").exists()


def test_sections(spotify):
    signed_in(spotify)
    spotify.fake.on("GET", "/me/tracks", liked_tracks)
    spotify.fake.on("GET", "/me/albums", {"total": 1, "items": [{"album": {"id": "al", "uri": "spotify:album:al", "name": "LP"}}]})
    spotify.fake.on("GET", "/me/playlists", {"total": 1, "items": [{"id": "p", "uri": "spotify:playlist:p", "name": "P",
                                                                    "owner": {"id": "me"}, "tracks": {"total": 2}}]})
    spotify.fake.on("GET", "/me/player/recently-played", {"items": [
        {"track": {"uri": "spotify:track:a", "name": "A", "duration_ms": 61000}},
        {"track": {"uri": "spotify:track:a", "name": "A"}},
        {"track": {"uri": "spotify:episode:e", "type": "episode"}}]})
    liked = call(spotify, "section", "liked", "-4")
    assert liked["offset"] == 0 and liked["total"] == 2 and [row["uri"] for row in liked["rows"]] == ["spotify:track:a", "spotify:track:b"]
    assert liked["rows"][0] == {"kind": "track", "id": "a", "uri": "spotify:track:a", "title": "A", "sub": "",
                                "image": "", "time": "0:00", "playable": True}
    assert spotify.fake.calls[-1]["query"] == {"limit": "50", "offset": "0"}
    albums = call(spotify, "section", "albums", "50")
    assert albums["offset"] == 50 and albums["rows"][0]["title"] == "LP"
    assert [row["kind"] for row in call(spotify, "section", "playlists")["rows"]] == ["liked", "playlist"]
    assert [row["kind"] for row in call(spotify, "section", "playlists", "50")["rows"]] == ["playlist"]
    recent = call(spotify, "section", "recent")
    assert recent == {"section": "recent", "rows": [dict(liked["rows"][0], id="", time="1:01")], "total": 2, "offset": 0}


def test_search(spotify):
    signed_in(spotify)
    artist_rows = [{"id": "a%d" % index, "uri": "spotify:artist:a%d" % index, "name": "Artist %d" % index} for index in range(5)]
    spotify.fake.on("GET", "/search", {
        "artists": {"items": artist_rows},
        "tracks": {"total": 20, "items": [{"id": "t%d" % index, "uri": "spotify:track:t%d" % index, "name": "T"} for index in range(7)]},
        "albums": {"items": [{"id": "al", "uri": "spotify:album:al", "name": "LP", "artists": [{"name": "Z"}]}]},
        "playlists": {"items": [None, {"id": "p", "uri": "spotify:playlist:p", "name": "P", "owner": {"id": "x"}}]}})
    result = call(spotify, "search", "  hello  ")
    assert [(group["name"], len(group["rows"])) for group in result["groups"]] == [
        ("Top result", 1), ("Songs", 5), ("Albums", 1), ("Artists", 3), ("Playlists", 1)]
    assert result["groups"][1]["more"] is True
    assert (result["query"], result["scope"], result["offset"]) == ("hello", "all", 0)
    assert spotify.fake.calls[-1]["query"] == {"q": "hello", "type": "track,album,artist,playlist", "limit": "10", "offset": "0"}
    scoped = call(spotify, "search", "hello", "artist", "10")
    assert [group["name"] for group in scoped["groups"]] == ["Songs", "Albums", "Artists", "Playlists"]
    assert scoped["offset"] == "10" and spotify.fake.calls[-1]["query"]["type"] == "artist"
    assert call(spotify, "search", "   ") == {"query": "", "groups": []}


def test_open_album_playlist_artist_and_liked(spotify):
    signed_in(spotify)
    spotify.fake.on("GET", "/albums/al", {"id": "al", "uri": "spotify:album:al", "name": "LP", "release_date": "1999",
                                          "artists": [{"name": "X"}], "tracks": {"items": [
                                              {"uri": "spotify:track:1", "name": "One", "duration_ms": 120000},
                                              {"uri": "spotify:track:2", "name": "Two", "duration_ms": 100000}]}})
    album = call(spotify, "open", "album", "al")
    assert album["head"]["meta"] == "X · 2 songs, 4 min" and album["head"]["label"] == "Album · 1999"
    assert [row["n"] for row in album["rows"]] == [1, 2] and album["context"] == "spotify:album:al"
    spotify.fake.on("GET", "/playlists/pl", {"id": "pl", "uri": "spotify:playlist:pl", "name": "P",
                                             "owner": {"id": "o", "display_name": "Olga"}, "items": {"total": 3}})
    spotify.fake.on("GET", "/playlists/pl/items", {"items": [{"item": {"uri": "spotify:track:1"}}, {"track": {"uri": "spotify:track:2"}},
                                                             {"item": {"type": "episode"}}]})
    playlist = call(spotify, "open", "playlist", "pl")
    assert playlist["head"]["meta"] == "Olga · 3 songs" and [row["n"] for row in playlist["rows"]] == [1, 2]
    spotify.fake.on("GET", "/artists/ar", {"id": "ar", "uri": "spotify:artist:ar", "name": "Band"})
    spotify.fake.on("GET", "/artists/ar/albums", {"items": [{"id": "s", "album_type": "single", "release_date": "2001-02-03"},
                                                            {"id": "b", "album_type": "album"}]})
    artist = call(spotify, "open", "artist", "ar")
    assert [row["sub"] for row in artist["rows"]] == ["Single · 2001", "Album"]
    assert artist["head"]["meta"] == "2 albums and singles"
    spotify.fake.on("GET", "/me/tracks", liked_tracks)
    liked = call(spotify, "open", "liked", "liked")
    assert liked["head"]["meta"] == "2 songs you liked" and liked["context"] == "liked"


def test_devices(spotify):
    signed_in(spotify)
    spotify.state.mkdir(parents=True, exist_ok=True)
    (spotify.state / "local-device.json").write_text(json.dumps({"name": "Desk"}))
    spotify.fake.on("GET", "/me/player/devices", devices(("d", "desk", "Computer", True), ("t", "Desk", "TV", False)))
    assert [(row["id"], row["local"], row["active"]) for row in call(spotify, "devices")["devices"]] == [
        ("d", True, True), ("t", False, False)]


def test_app_show_starts_the_app_when_closed(spotify):
    assert call(spotify, "app", "show") == {"ok": True}
    assert spotify.commands == [["pgrep", "-x", "spotify"], ["pgrep", "-x", "spotify"], ["spotify-launcher"]]


def test_app_hidden_without_sign_in(spotify, quickshell_settings):
    quickshell_settings("settings.json", {"spotify": {"launcher": "my-spotify"}})
    assert call(spotify, "app") == {"ok": True, "signed_in": False}
    assert spotify.commands == [["pgrep", "-x", "spotify"], ["my-spotify"]]
