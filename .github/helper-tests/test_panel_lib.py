import io
import json
import sys

import pytest

from conftest import SCRIPTS, mode_of

sys.path.insert(0, str(SCRIPTS / "lib"))
import panel


def test_clean_replaces_control_characters_and_cuts():
    assert panel.clean("a\x00b\nc\x7fd  ", 200) == "a b c d"
    assert panel.clean("abcdef", 3) == "abc"
    assert panel.clean(None) == ""
    assert panel.clean("keep\ttab\nline", 50, panel.CTRL_TEXT) == "keep\ttab\nline"


def test_clip_adds_an_ellipsis_only_when_too_long():
    assert panel.clip("abc", 3) == "abc"
    assert panel.clip("abcd", 3) == "ab…"
    assert panel.clip(None) == ""


def test_out_writes_one_json_line(monkeypatch):
    buffer = io.StringIO()
    monkeypatch.setattr(sys, "stdout", buffer)
    panel.out({"a": 1, "b": "é"}, ensure_ascii=False)
    panel.out({"c": [1, 2]}, separators=(",", ":"))
    assert buffer.getvalue() == '{"a": 1, "b": "é"}\n{"c":[1,2]}\n'


def test_read_json_and_read_dict_fall_back(tmp_path):
    good = tmp_path / "good.json"
    good.write_text('{"x": 1}')
    listing = tmp_path / "list.json"
    listing.write_text("[1]")
    broken = tmp_path / "broken.json"
    broken.write_text("{")
    assert panel.read_json(str(good)) == {"x": 1}
    assert panel.read_json(str(broken), "fallback") == "fallback"
    assert panel.read_json(str(tmp_path / "missing"), []) == []
    assert panel.read_dict(str(listing)) == {}
    assert panel.read_dict(str(good)) == {"x": 1}


def test_write_private_is_owner_only(tmp_path):
    target = tmp_path / "deep" / "secret.json"
    panel.write_private(str(target), "data")
    assert target.read_text() == "data"
    assert mode_of(target) == 0o600
    assert mode_of(target.parent) == 0o700
    assert not (target.parent / "secret.json.tmp").exists()


def test_write_private_can_leave_an_existing_folder_alone(tmp_path):
    folder = tmp_path / "shared"
    folder.mkdir(mode=0o755)
    folder.chmod(0o755)
    panel.write_private(str(folder / "file"), "x", tighten_dir=False)
    assert mode_of(folder) == 0o755
    assert mode_of(folder / "file") == 0o600
    panel.write_private(str(folder / "file"), "y")
    assert mode_of(folder) == 0o700


def test_settings_merge_in_order(quickshell_settings):
    quickshell_settings("settings.json", {"spotify": {"port": 1, "launcher": "a"}, "other": {"x": 1}})
    quickshell_settings("settings.machine.json", {"spotify": {"port": 2}})
    quickshell_settings("settings.local.json", {"spotify": "not a dict"})
    assert panel.settings("spotify") == {"port": 2, "launcher": "a"}
    assert panel.settings("missing") == {}


def test_xdg_prefers_the_environment(monkeypatch):
    monkeypatch.setenv("XDG_TEST_DIR", "/somewhere")
    assert panel.xdg("XDG_TEST_DIR", ".x") == "/somewhere"
    monkeypatch.delenv("XDG_TEST_DIR")
    assert panel.xdg("XDG_TEST_DIR", ".x") == panel.HOME + "/.x"


def test_xdg_open_detaches(monkeypatch):
    calls = []
    monkeypatch.setattr(panel.subprocess, "Popen", lambda *args, **kwargs: calls.append((args, kwargs)))
    panel.xdg_open("https://example.org")
    panel.xdg_open("/tmp/x", quiet=False)
    assert calls[0][0][0] == ["xdg-open", "https://example.org"]
    assert calls[0][1]["stdout"] is panel.subprocess.DEVNULL and calls[0][1]["start_new_session"]
    assert calls[1][1]["stdout"] is None


@pytest.mark.parametrize("value", [{"a": 1}, [1, 2], "text"])
def test_read_json_round_trips(tmp_path, value):
    path = tmp_path / "v.json"
    path.write_text(json.dumps(value))
    assert panel.read_json(str(path)) == value
