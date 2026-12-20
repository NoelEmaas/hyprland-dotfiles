import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
import pathlib
import sys
import tempfile

import pytest

REPO = pathlib.Path(__file__).resolve().parents[2]
SCRIPTS = pathlib.Path(os.environ.get("HELPER_SCRIPTS") or REPO / "scripts")
SESSION_HOME = pathlib.Path(tempfile.mkdtemp(prefix="helper-tests-home-"))

os.environ["HOME"] = str(SESSION_HOME)
for variable in ("XDG_CONFIG_HOME", "XDG_STATE_HOME", "XDG_CACHE_HOME", "XDG_RUNTIME_DIR"):
    os.environ.pop(variable, None)


def load_helper(name):
    module_name = "helper_" + name.replace("-", "_")
    loader = importlib.machinery.SourceFileLoader(module_name, str(SCRIPTS / name))
    spec = importlib.util.spec_from_loader(module_name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


@pytest.fixture
def xdg_dirs(tmp_path, monkeypatch):
    dirs = {}
    for variable, folder in (("XDG_CONFIG_HOME", "config"), ("XDG_STATE_HOME", "state"),
                             ("XDG_CACHE_HOME", "cache"), ("XDG_RUNTIME_DIR", "run")):
        path = tmp_path / folder
        path.mkdir()
        monkeypatch.setenv(variable, str(path))
        dirs[folder] = path
    return dirs


@pytest.fixture
def quickshell_settings(xdg_dirs):
    def write(name, value):
        folder = xdg_dirs["config"] / "quickshell"
        folder.mkdir(exist_ok=True)
        (folder / name).write_text(json.dumps(value))
    return write


def run_main(module, argv, stdin_text=""):
    stdout, stderr = io.StringIO(), io.StringIO()
    old_stdin = sys.stdin
    sys.stdin = io.StringIO(stdin_text)
    code = 0
    try:
        with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
            try:
                returned = module.main(argv)
                code = returned or 0
            except SystemExit as stop:
                if isinstance(stop.code, str):
                    stderr.write(stop.code + "\n")
                    code = 1
                else:
                    code = stop.code or 0
    finally:
        sys.stdin = old_stdin
    return code, stdout.getvalue(), stderr.getvalue()


def json_lines(text):
    return [json.loads(line) for line in text.splitlines() if line.strip()]


def mode_of(path):
    return os.stat(path).st_mode & 0o777
