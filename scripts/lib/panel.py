import json
import os
import re
import subprocess
import sys
import urllib.request

HOME = os.path.expanduser("~")
CTRL = re.compile(r"[\x00-\x1f\x7f]")
CTRL_TEXT = re.compile(r"[\x00-\x08\x0b-\x1f\x7f]")
SETTINGS_FILES = ("settings.json", "settings.machine.json", "settings.local.json")


class PanelError(Exception):
    def __init__(self, message, code=None, **details):
        super().__init__(message)
        self.message = message
        self.code = code
        self.details = details


def xdg(var, fallback):
    return os.environ.get(var) or os.path.join(HOME, fallback)


def clean(text, limit=200, ctrl=CTRL):
    return ctrl.sub(" ", str(text or "")).strip()[:limit]


def clip(text, limit=200):
    text = str(text or "")
    return text if len(text) <= limit else text[:limit - 1] + "…"


def out(obj, **dump):
    sys.stdout.write(json.dumps(obj, **dump) + "\n")
    sys.stdout.flush()


def read_json(path, default=None):
    try:
        with open(path) as handle:
            return json.load(handle)
    except (OSError, ValueError):
        return default


def read_dict(path):
    value = read_json(path)
    return value if isinstance(value, dict) else {}


def private_dir(path):
    os.makedirs(path, mode=0o700, exist_ok=True)
    try:
        os.chmod(path, 0o700)
    except OSError:
        pass


def remove_quietly(path):
    try:
        os.remove(path)
    except OSError:
        pass


def atomic_write(path, data, mode=0o666, suffix=".tmp"):
    tmp = path + suffix
    try:
        fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, mode)
        if isinstance(data, str):
            with os.fdopen(fd, "w") as handle:
                handle.write(data)
        else:
            with os.fdopen(fd, "wb") as handle:
                for chunk in [data] if isinstance(data, bytes) else data:
                    handle.write(chunk)
        os.replace(tmp, path)
    except BaseException:
        remove_quietly(tmp)
        raise


def write_private(path, text, tighten_dir=True):
    if tighten_dir:
        private_dir(os.path.dirname(path))
    else:
        os.makedirs(os.path.dirname(path), mode=0o700, exist_ok=True)
    atomic_write(path, text, 0o600)


def download_image(url, path, cap, *, timeout, headers=None, secret_headers=None, min_size=0, suffix=".tmp",
                   private=False):
    request = urllib.request.Request(url, headers=headers or {})
    for name, value in (secret_headers or {}).items():
        request.add_unredirected_header(name, value)
    with urllib.request.urlopen(request, timeout=timeout) as response:
        if not (response.headers.get("Content-Type") or "").startswith("image/"):
            return False
        data = response.read(cap + 1)
    if len(data) > cap or len(data) < min_size:
        return False
    if private:
        private_dir(os.path.dirname(path))
    atomic_write(path, data, suffix=suffix)
    return True


def settings(section):
    base = os.path.join(xdg("XDG_CONFIG_HOME", ".config"), "quickshell")
    merged = {}
    for name in SETTINGS_FILES:
        value = read_dict(os.path.join(base, name)).get(section)
        if isinstance(value, dict):
            merged.update(value)
    return merged


def xdg_open(target, quiet=True):
    null = subprocess.DEVNULL if quiet else None
    subprocess.Popen(["xdg-open", target], stdin=null, stdout=null, stderr=null, start_new_session=True)
