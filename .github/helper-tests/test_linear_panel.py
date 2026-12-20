import gzip
import hashlib
import json
import os
import time
import urllib.request

import pytest

from conftest import json_lines, load_helper, mode_of, run_main

KEY = "lin_api_" + "A1" * 15
TEAM = "11111111-1111-1111-1111-111111111111"
OTHER_TEAM = "22222222-2222-2222-2222-222222222222"
TODO = "aaaaaaaa-0000-0000-0000-000000000001"
DOING = "aaaaaaaa-0000-0000-0000-000000000002"
DONE = "aaaaaaaa-0000-0000-0000-000000000003"
USER = "dddddddd-0000-0000-0000-000000000001"
AVATAR = "https://avatars.example/user.png"
NOTE_ID = "ffffffff-0000-0000-0000-000000000001"


def issue_id(number):
    return "eeeeeeee-0000-0000-0000-%012d" % number


def user_node():
    return {"id": USER, "name": "Ada Lovelace", "displayName": "ada", "avatarUrl": AVATAR}


def issue_node(number, state=TODO, updated="2025-01-02T00:00:00.000Z", **extra):
    node = {"id": issue_id(number), "identifier": "ENG-%d" % number, "title": "Issue %d" % number, "priority": 2,
            "estimate": 3, "dueDate": "2025-01-01", "url": "https://linear.app/o/issue/ENG-%d" % number,
            "branchName": "eng-%d" % number, "sortOrder": 1.5, "createdAt": "2025-01-01T00:00:00.000Z",
            "updatedAt": updated, "completedAt": None, "canceledAt": None, "archivedAt": None, "trashed": False,
            "team": {"id": TEAM}, "state": {"id": state}, "assignee": user_node(), "creator": {"id": USER},
            "project": {"id": "p1"}, "cycle": {"id": "c1", "number": 4}, "parent": {"identifier": "ENG-0"},
            "labels": {"nodes": [{"name": "Bug", "color": "#ff0000"}, {"name": "Odd", "color": "red"}]}}
    node.update(extra)
    return node


def shaped(number, state=TODO, updated="2025-01-02T00:00:00.000Z", **extra):
    issue = {"id": issue_id(number), "key": "ENG-%d" % number, "title": "Issue %d" % number, "p": 2, "est": 3,
             "due": "2025-01-01", "url": "https://linear.app/o/issue/ENG-%d" % number, "branch": "eng-%d" % number,
             "so": 1.5, "created": "2025-01-01T00:00:00.000Z", "upd": updated, "done": "", "team": TEAM, "st": state,
             "who": USER, "by": USER, "proj": "p1", "cyc": "c1", "cycN": 4, "parent": "ENG-0",
             "labels": [{"name": "Bug", "color": "#ff0000"}, {"name": "Odd", "color": "#8E8E96"}]}
    issue.update(extra)
    return issue


ME = {"viewer": user_node(), "organization": {"urlKey": "org", "name": "Org"},
      "teams": {"nodes": [{"id": OTHER_TEAM, "key": "OPS", "name": "Ops", "color": "#00ff00", "cyclesEnabled": False},
                          {"id": TEAM, "key": "ENG", "name": "Engineering", "color": "#0000ff", "cyclesEnabled": True},
                          {"id": "bad", "key": "X", "name": "Broken"}]},
      "myTeams": {"teams": {"nodes": [{"id": TEAM}]}}}

META = {"team": {"id": TEAM, "key": "ENG", "name": "Engineering", "cyclesEnabled": True,
                 "activeCycle": {"id": "c1", "number": 4, "name": "Sprint", "startsAt": "s", "endsAt": "e", "progress": 0.5},
                 "states": {"nodes": [{"id": DONE, "name": "Done", "type": "completed", "color": "#111111", "position": 1},
                                      {"id": DOING, "name": "In Progress", "type": "started", "color": "#222222", "position": 2},
                                      {"id": TODO, "name": "Todo", "type": "unstarted", "color": "#333333", "position": 3},
                                      {"id": "aaaaaaaa-0000-0000-0000-000000000009", "name": "Odd", "type": "weird", "position": 0}]},
                 "projects": {"nodes": [{"id": "p1", "name": "Launch", "color": "#444444", "progress": 0.25,
                                         "health": "onTrack", "targetDate": "2025-06-01", "url": "https://linear.app/p",
                                         "status": {"type": "started"}}]}}}

ISSUE_NOTE = {"id": NOTE_ID, "type": "issueNewComment", "readAt": None, "snoozedUntilAt": None,
              "createdAt": "2025-01-03T00:00:00.000Z", "updatedAt": "2025-01-03T00:00:00.000Z", "archivedAt": None,
              "actor": user_node(), "issue": {"id": issue_id(1), "identifier": "ENG-1", "title": "Issue 1",
                                              "url": "https://linear.app/o/issue/ENG-1", "priority": 1,
                                              "team": {"id": TEAM, "key": "ENG"}, "state": {"name": "Todo", "type": "unstarted"}},
              "comment": {"body": "Look at **this** ![x](https://i/x.png) and [docs](https://d)"}}
PROJECT_NOTE = {"id": "ffffffff-0000-0000-0000-000000000002", "type": "projectUpdateCreated", "readAt": "2025-01-01",
                "createdAt": "2025-01-04T00:00:00.000Z", "updatedAt": "2025-01-04T00:00:00.000Z", "actor": None,
                "project": {"id": "p1", "name": "Launch", "url": "https://linear.app/p", "health": "atRisk"},
                "projectUpdate": {"body": "# Going *well*", "health": "onTrack"}}
ODD_NOTE = {"id": "ffffffff-0000-0000-0000-000000000003", "type": "somethingElse", "updatedAt": "2025-01-05T00:00:00.000Z"}

MARKDOWN = "\n".join([
    "# Title with **bold**",
    "Some *emphasis* and [a link](https://x.y) and <span>tag</span> plus ~~gone~~ text\\_here",
    "continues here", "", "## Sub", "- item one", "  - nested __two__", "* [ ] open box", "+ [x] done box",
    "1. first", "2) second", "\t- tabbed", "> quoted line", "---", "| a | b |", "|---|:-:|", "| 1 | 2 |",
    'Text before ![shot](https://uploads.linear.app/a.png "t") after',
    "![](https://x.y/one.png)![alt2](https://x.y/two.png)", "```", "code\tline  two", "  indented", "```",
    "```", "```", "after code", "```", "unclosed"])

BLOCKS = [
    {"t": "h", "level": 1, "text": "Title with bold"},
    {"t": "p", "text": "Some emphasis and a link and tag plus gone text_here continues here"},
    {"t": "h", "level": 2, "text": "Sub"},
    {"t": "li", "depth": 0, "mark": "•", "text": "item one"},
    {"t": "li", "depth": 1, "mark": "•", "text": "nested two"},
    {"t": "li", "depth": 0, "mark": "☐", "text": "open box"},
    {"t": "li", "depth": 0, "mark": "☑", "text": "done box"},
    {"t": "li", "depth": 0, "mark": "1.", "text": "first"},
    {"t": "li", "depth": 0, "mark": "2)", "text": "second"},
    {"t": "li", "depth": 1, "mark": "•", "text": "tabbed"},
    {"t": "q", "text": "quoted line"},
    {"t": "code", "text": "a  b"},
    {"t": "code", "text": "1  2"},
    {"t": "p", "text": "Text before  after"},
    {"t": "img", "url": "https://uploads.linear.app/a.png", "alt": "shot"},
    {"t": "img", "url": "https://x.y/one.png", "alt": ""},
    {"t": "img", "url": "https://x.y/two.png", "alt": "alt2"},
    {"t": "code", "text": "code\tline  two\n  indented"},
    {"t": "p", "text": "after code"},
    {"t": "code", "text": "unclosed"},
]


class FakeResponse:
    def __init__(self, status, payload, headers):
        self.status = status
        self.payload = payload
        self.headers = headers

    def read(self, limit=-1):
        return self.payload if limit < 0 else self.payload[:limit]

    def getheader(self, name):
        return self.headers.get(name)


class FakeLinear:
    ROUTES = (("query{ viewer{ id } }", "check"), ("organization{", "me"), ("team(id:", "meta"),
              ("issues(first:100, after:", "issues"), ("notifications(first:50", "inbox"), ("gone: issues", "delta"),
              ("issue(id:", "detail"), ("issueUpdate", "update"), ("notificationUpdate", "note"),
              ("issues(first:25", "search"))

    def __init__(self):
        self.requests = []
        self.answers = {"check": [{"data": {"viewer": {"id": USER}}}], "me": [{"data": ME}], "meta": [{"data": META}],
                        "inbox": [{"data": {"notifications": {"nodes": [ISSUE_NOTE, PROJECT_NOTE, ODD_NOTE]}}}],
                        "issues": [{"data": {"issues": {"pageInfo": {"hasNextPage": False},
                                                        "nodes": [issue_node(1), issue_node(2, state=DOING), issue_node(4)]}}}],
                        "delta": [delta()]}
        self.headers = {"X-RateLimit-Requests-Remaining": "1400", "X-RateLimit-Requests-Limit": "1500",
                        "X-RateLimit-Requests-Reset": "1893456000000", "X-Complexity": "12"}
        self.connections = []

    def kind_of(self, query):
        return next(kind for marker, kind in self.ROUTES if marker in query)

    def answer(self, kind, *answers):
        self.answers[kind] = list(answers)

    def of(self, kind):
        return [request for request in self.requests if request["kind"] == kind]

    def connection(self, host, timeout=None):
        self.connections.append((host, timeout))
        return FakeConnection(self)


class FakeConnection:
    def __init__(self, linear):
        self.linear = linear
        self.pending = None

    def request(self, method, path, body, headers):
        payload = json.loads(body)
        kind = self.linear.kind_of(payload["query"])
        self.linear.requests.append({"kind": kind, "method": method, "path": path, "variables": payload["variables"],
                                     "headers": headers})
        queue = self.linear.answers.get(kind) or [{"data": {}}]
        answer = queue.pop(0) if len(queue) > 1 else queue[0]
        if isinstance(answer, Exception):
            raise answer
        if isinstance(answer, tuple):
            status, value, headers = answer
        else:
            status, value, headers = 200, answer, {}
        raw = value if isinstance(value, bytes) else json.dumps(value).encode()
        self.pending = FakeResponse(status, raw, dict(self.linear.headers, **headers))

    def getresponse(self):
        return self.pending

    def close(self):
        pass


def delta(nodes=(), gone=(), binned=(), notes=(), more=False):
    return {"data": {"issues": {"pageInfo": {"hasNextPage": more}, "nodes": list(nodes)},
                     "gone": {"pageInfo": {"hasNextPage": False}, "nodes": list(gone)},
                     "binned": {"pageInfo": {"hasNextPage": False}, "nodes": list(binned)},
                     "notifications": {"nodes": list(notes)}}}


class FakeDownload:
    def __init__(self):
        self.requests = []
        self.content_type = "image/png"
        self.body = b"\x89PNG" + b"0" * 40

    def __call__(self, request, timeout=None):
        self.requests.append({"url": request.full_url, "timeout": timeout, "headers": dict(request.headers),
                              "unredirected": dict(request.unredirected_hdrs)})
        download = self

        class Response:
            headers = {"Content-Type": download.content_type}

            def read(self, limit=-1):
                return download.body if limit < 0 else download.body[:limit]

            def __enter__(self):
                return self

            def __exit__(self, *exc):
                return False

        return Response()


@pytest.fixture
def linear(xdg_dirs, monkeypatch):
    module = load_helper("linear-panel")
    fake = FakeLinear()
    download = FakeDownload()
    monkeypatch.setattr(module.http.client, "HTTPSConnection", fake.connection)
    monkeypatch.setattr(urllib.request, "urlopen", download)
    module.fake = fake
    module.download = download
    module.state = xdg_dirs["state"] / "linear-panel"
    module.cache = xdg_dirs["cache"] / "linear-panel"
    return module


def with_key(linear):
    linear.state.mkdir(parents=True, exist_ok=True)
    (linear.state / "key").write_text(KEY + "\n")


def serve(linear, *messages):
    stdin = "".join(json.dumps(message) + "\n" for message in messages)
    code, stdout, stderr = run_main(linear, ["serve"], stdin)
    assert (code, stderr) == (0, "")
    return json_lines(stdout)


def events_named(events, name):
    return [event for event in events if event["ev"] == name]


def photo_path(linear):
    return str(linear.cache / "people" / ("%s-%s.img" % (USER, hashlib.sha1(AVATAR.encode()).hexdigest()[:12])))


def test_serve_without_a_key(linear):
    events = serve(linear, {"op": "open"}, {"op": "team"}, {"op": "close"}, {"op": "poke"}, "not an object")
    assert events == [{"ev": "hello", "key": False}, {"ev": "hello", "key": False}, {"ev": "hello", "key": False}]
    assert linear.fake.requests == []


def test_serve_skips_unreadable_lines(linear):
    code, stdout, _ = run_main(linear, ["serve"], "{oops\n[1]\n")
    assert json_lines(stdout) == [{"ev": "hello", "key": False}]


def test_open_syncs_everything_in_order(linear):
    with_key(linear)
    events = serve(linear, {"op": "open", "team": ""})
    assert [event["ev"] for event in events] == ["hello", "me", "team", "list", "inbox", "synced"]
    hello, me, team, listing, inbox, synced = events
    assert hello == {"ev": "hello", "key": True}
    assert me == {"ev": "me", "id": USER, "org": "Org", "orgKey": "org", "people": {USER: {"name": "ada", "full": "Ada Lovelace", "photo": ""}},
                  "teams": [{"id": TEAM, "key": "ENG", "name": "Engineering", "color": "#0000ff", "member": True, "cycles": True},
                            {"id": OTHER_TEAM, "key": "OPS", "name": "Ops", "color": "#00ff00", "member": False, "cycles": False}]}
    assert team == {"ev": "team", "team": TEAM}
    assert listing["team"] == TEAM and abs(listing["at"] - time.time()) < 5
    assert sorted(listing["issues"], key=lambda issue: issue["id"]) == [shaped(1), shaped(2, state=DOING), shaped(4)]
    assert listing["people"] == {USER: {"name": "ada", "full": "Ada Lovelace", "photo": photo_path(linear)}}
    meta = listing["meta"][TEAM]
    assert abs(meta.pop("at") - time.time()) < 5
    assert meta == {"key": "ENG", "cycles": True,
                    "states": [{"id": TODO, "name": "Todo", "type": "unstarted", "color": "#333333", "pos": 3},
                               {"id": DOING, "name": "In Progress", "type": "started", "color": "#222222", "pos": 2},
                               {"id": DONE, "name": "Done", "type": "completed", "color": "#111111", "pos": 1},
                               {"id": "aaaaaaaa-0000-0000-0000-000000000009", "name": "Odd", "type": "weird",
                                "color": "#8E8E96", "pos": 0}],
                    "projects": [{"id": "p1", "name": "Launch", "color": "#444444", "progress": 0.25, "health": "onTrack",
                                  "target": "2025-06-01", "url": "https://linear.app/p", "status": "started"}],
                    "cycle": {"id": "c1", "number": 4, "name": "Sprint", "starts": "s", "ends": "e", "progress": 0.5}}
    assert inbox["items"] == [
        {"id": NOTE_ID, "type": "issueNewComment", "words": "commented on", "who": USER, "at": "2025-01-03T00:00:00.000Z",
         "upd": "2025-01-03T00:00:00.000Z", "read": False, "gone": False, "snoozed": "", "issue": issue_id(1), "key": "ENG-1",
         "title": "Issue 1", "url": "https://linear.app/o/issue/ENG-1", "team": TEAM, "p": 1, "stType": "unstarted",
         "note": "“Look at this [image] and docs”"}]
    assert inbox["people"] == listing["people"]
    assert synced["limits"] == {"req": 1400.0, "reqMax": 1500.0, "reqReset": 1893456000.0, "cost": 12.0}
    kinds = [request["kind"] for request in linear.fake.requests]
    assert kinds == ["me", "meta", "issues", "inbox", "delta"]
    request = linear.fake.requests[0]
    assert (request["method"], request["path"]) == ("POST", "/graphql")
    assert request["headers"] == {"Content-Type": "application/json", "Authorization": KEY, "Accept-Encoding": "gzip",
                                  "User-Agent": "linear-panel"}
    assert linear.fake.connections == [("api.linear.app", 25)]
    assert linear.fake.of("issues")[0]["variables"] == {"f": {"team": {"id": {"in": [TEAM]}}, "state": {"id": {"in": sorted([TODO, DOING])}}},
                                                        "after": None}
    delta_variables = linear.fake.of("delta")[0]["variables"]
    assert delta_variables["f"] == {"team": {"id": {"in": [TEAM]}}, "state": {"id": {"in": sorted([TODO, DOING])}},
                                    "updatedAt": {"gt": "2025-01-02T00:00:00.000Z"}}
    assert delta_variables["g"]["state"] == {"id": {"nin": sorted([TODO, DOING])}}
    assert delta_variables["h"]["team"] == {"id": {"in": [TEAM]}} and set(delta_variables["h"]) == {"team", "archivedAt"}
    assert delta_variables["nf"] == {"updatedAt": {"gt": "2025-01-05T00:00:00.000Z"}}
    assert os.path.exists(photo_path(linear))
    assert linear.download.requests[0]["url"] == AVATAR and "Authorization" not in linear.download.requests[0]["unredirected"]
    for name in ("me.json", "meta.json", "inbox.json", "people.json", "issues-%s.json" % TEAM):
        assert mode_of(linear.cache / name) == 0o600
    assert mode_of(linear.cache) == 0o700
    saved = json.loads((linear.cache / ("issues-%s.json" % TEAM)).read_text())
    assert saved["mark"] == "2025-01-02T00:00:00.000Z" and saved["match"] == 2 and saved["statuses"] == []


def test_delta_merges_updates_moves_and_archives(linear):
    with_key(linear)
    linear.fake.answer("delta", delta(), delta(
        nodes=[issue_node(1, updated="2025-02-01T00:00:00.000Z", title="Renamed"),
               issue_node(5, updated="2025-02-02T00:00:00.000Z"),
               issue_node(6, state=DONE, updated="2025-02-03T00:00:00.000Z"),
               issue_node(7, updated="2025-02-04T00:00:00.000Z", trashed=True)],
        gone=[{"id": issue_id(2), "updatedAt": "2025-02-05T00:00:00.000Z"}],
        binned=[{"id": issue_id(4), "archivedAt": "2030-01-01T00:00:00.000Z"}],
        notes=[dict(ISSUE_NOTE, readAt="2025-02-01", updatedAt="2025-02-06T00:00:00.000Z")]))
    events = serve(linear, {"op": "open"}, {"op": "team", "team": TEAM})
    assert [event["ev"] for event in events] == ["hello", "me", "team", "list", "inbox", "synced", "list", "list", "inbox", "synced"]
    final = events[7]
    assert sorted(final["issues"], key=lambda issue: issue["id"]) == [
        shaped(1, updated="2025-02-01T00:00:00.000Z", title="Renamed"), shaped(5, updated="2025-02-02T00:00:00.000Z")]
    assert events[8]["items"] == []
    saved = json.loads((linear.cache / ("issues-%s.json" % TEAM)).read_text())
    assert saved["mark"] == "2025-02-05T00:00:00.000Z" and saved["archMark"] == "2030-01-01T00:00:00.000Z"
    second = linear.fake.of("delta")[1]["variables"]
    assert second["f"]["updatedAt"] == {"gt": "2025-01-02T00:00:00.000Z"}
    assert second["nf"] == {"updatedAt": {"gt": "2025-01-05T00:00:00.000Z"}}


def test_delta_with_too_many_changes_runs_a_full_sync(linear):
    with_key(linear)
    linear.fake.answer("delta", delta(), delta(nodes=[issue_node(9)], more=True))
    events = serve(linear, {"op": "open"}, {"op": "team", "team": TEAM})
    assert [request["kind"] for request in linear.fake.requests].count("issues") == 2
    assert len(events_named(events, "list")) == 3


def test_full_sync_follows_pages(linear):
    with_key(linear)
    linear.fake.answer("issues",
                       {"data": {"issues": {"pageInfo": {"hasNextPage": True, "endCursor": "c1"}, "nodes": [issue_node(1)]}}},
                       {"data": {"issues": {"pageInfo": {"hasNextPage": False}, "nodes": [issue_node(2)]}}})
    events = serve(linear, {"op": "open"})
    assert [request["variables"]["after"] for request in linear.fake.of("issues")] == [None, "c1"]
    assert len(events_named(events, "list")[0]["issues"]) == 2


def test_cached_list_is_shown_before_syncing(linear):
    with_key(linear)
    serve(linear, {"op": "open"})
    linear.fake.requests.clear()
    events = serve(linear, {"op": "open"})
    assert [event["ev"] for event in events] == ["hello", "me", "team", "list", "me", "inbox", "synced"]
    assert events[1]["teams"] and "people" not in events[1]
    assert [request["kind"] for request in linear.fake.requests] == ["me", "inbox", "delta"]


def test_configured_statuses_pick_states_by_name(linear, quickshell_settings):
    quickshell_settings("settings.json", {"linear": {"statuses": ["in-progress", 7, "DONE"]}})
    with_key(linear)
    serve(linear, {"op": "open"})
    assert linear.fake.of("issues")[0]["variables"]["f"]["state"] == {"id": {"in": sorted([DOING, DONE])}}


def test_team_all_uses_member_teams(linear):
    with_key(linear)
    events = serve(linear, {"op": "open", "team": "all"})
    assert events_named(events, "team") == [{"ev": "team", "team": "all"}]
    assert linear.fake.of("meta")[0]["variables"] == {"id": TEAM}
    assert (linear.cache / "issues-all.json").exists()


def test_rate_limit_pauses(linear):
    with_key(linear)
    linear.fake.answer("me", {"errors": [{"extensions": {"code": "RATELIMITED"}}]})
    events = serve(linear, {"op": "open"}, {"op": "team"})
    errors = events_named(events, "error")
    reset = time.strftime("%H:%M", time.localtime(1893456000))
    assert errors[0] == {"ev": "error", "msg": "Linear’s hourly limit is used up; trying again at %s" % reset, "auth": False}
    assert errors[1] == {"ev": "error", "msg": "Linear asked for a pause until %s" % reset, "auth": False}
    assert len(linear.fake.requests) == 1


def test_refused_key_signs_out(linear):
    with_key(linear)
    linear.fake.answer("me", (401, {"errors": [{"message": "no"}]}, {}))
    events = serve(linear, {"op": "open"}, {"op": "poke"})
    assert events == [{"ev": "hello", "key": True},
                      {"ev": "error", "msg": "Linear refused the API key; paste a new one", "auth": True},
                      {"ev": "hello", "key": False}]


@pytest.mark.parametrize("answer, message", [
    ((500, {}, {}), "Linear is having trouble (500)"),
    ((200, b"<html>", {}), "Linear sent something unreadable (200)"),
    ((200, b"not gzip", {"Content-Encoding": "gzip"}), "Linear sent something unreadable (200)"),
    ((200, gzip.compress(b'{"data": {}}')[:-8], {"Content-Encoding": "gzip"}), "Linear sent something unreadable (200)"),
    ((200, {"errors": [{"message": "Bad\x01 query"}]}, {}), "Bad  query"),
    ((200, {"errors": [{"extensions": {"code": "FORBIDDEN"}}]}, {}), "Linear refused the API key; paste a new one"),
    (OSError("down"), "Couldn’t reach Linear"),
])
def test_api_failures_become_error_events(linear, answer, message):
    with_key(linear)
    linear.fake.answer("me", answer)
    events = serve(linear, {"op": "open"})
    assert events_named(events, "error")[0]["msg"] == message


def test_gzip_answers_are_read(linear):
    with_key(linear)
    linear.fake.answer("me", (200, gzip.compress(json.dumps({"data": ME}).encode()), {"Content-Encoding": "gzip"}))
    events = serve(linear, {"op": "open"})
    assert events_named(events, "me")[0]["org"] == "Org"


def test_a_dropped_connection_is_retried_once(linear):
    with_key(linear)
    linear.fake.answer("me", OSError("reset"), {"data": ME})
    events = serve(linear, {"op": "open"})
    assert events_named(events, "me") and not events_named(events, "error")
    assert len(linear.fake.connections) == 2


def test_unexpected_errors_are_reported(linear, monkeypatch):
    with_key(linear)
    linear.fake.answer("me", {"data": {"myTeams": {"teams": {"nodes": [{}]}}}})
    events = serve(linear, {"op": "open"})
    assert events_named(events, "error")[0]["msg"].startswith("Linear panel helper: ")


def test_issue_detail(linear):
    with_key(linear)
    comments = [{"id": "c2", "body": "Later **one**", "createdAt": "2025-01-05", "user": user_node()},
                {"id": "c1", "body": "Earlier", "createdAt": "2025-01-04", "user": user_node()}]
    linear.fake.answer("detail", {"data": {"issue": {
        "id": issue_id(1), "description": MARKDOWN,
        "children": {"nodes": [{"id": issue_id(3), "identifier": "ENG-3", "title": "Child", "state": {"name": "Todo", "type": "unstarted"},
                                "assignee": None}]},
        "comments": {"nodes": comments},
        "attachments": {"nodes": [{"title": "PR", "subtitle": "open", "url": "https://github.com/o/r/pull/12", "sourceType": ""},
                                  {"title": "Gh", "url": "https://example.org", "sourceType": "githubPr"},
                                  {"title": "Other", "url": "https://example.org", "sourceType": "slack"}]}}}})
    events = serve(linear, {"op": "open"}, {"op": "issue", "id": issue_id(1)}, {"op": "issue", "id": issue_id(1)},
                   {"op": "issue", "id": "nope"})
    details = events_named(events, "detail")
    assert len(details) == 3 and details[1] == details[0]
    detail = details[0]
    assert detail["blocks"] == BLOCKS
    assert detail["summary"] == "4 paragraphs · 3 images · a list · code"
    assert detail["kids"] == [{"id": issue_id(3), "key": "ENG-3", "title": "Child", "stType": "unstarted", "stName": "Todo", "who": ""}]
    assert detail["prs"] == [{"title": "PR", "sub": "open", "url": "https://github.com/o/r/pull/12"},
                             {"title": "Gh", "sub": "", "url": "https://example.org"}]
    assert (detail["comments"], detail["more"]) == (2, False)
    assert detail["last"] == {"who": USER, "at": "2025-01-05", "text": "Later one"}
    assert detail["people"][USER]["name"] == "ada"
    assert linear.fake.of("detail")[0]["variables"] == {"id": issue_id(1)}


@pytest.mark.parametrize("markdown, blocks", [
    ("", []),
    ("```\n```", []),
    ("text\n```", [{"t": "p", "text": "text"}]),
    ("".join("![a](https://x/%d.png)" % index for index in range(8)),
     [{"t": "img", "url": "https://x/%d.png" % index, "alt": "a"} for index in range(6)]),
])
def test_markdown_edges(linear, markdown, blocks):
    with_key(linear)
    linear.fake.answer("detail", {"data": {"issue": {"id": issue_id(1), "description": markdown}}})
    events = serve(linear, {"op": "open"}, {"op": "issue", "id": issue_id(1)})
    assert events_named(events, "detail")[0]["blocks"] == blocks


def test_markdown_caps_lines_and_blocks(linear):
    with_key(linear)
    linear.fake.answer("detail", {"data": {"issue": {"id": issue_id(1), "description": "\n".join(["- x"] * 900)}}})
    events = serve(linear, {"op": "open"}, {"op": "issue", "id": issue_id(1)})
    detail = events_named(events, "detail")[0]
    assert len(detail["blocks"]) == 300 and detail["summary"] == "a list"


def test_image_downloads_with_the_key_only_for_linear_uploads(linear):
    with_key(linear)
    events = serve(linear, {"op": "open"}, {"op": "image", "url": "https://uploads.linear.app/a.png"},
                   {"op": "image", "url": "https://elsewhere.example/b.png"}, {"op": "image", "url": "http://insecure/c.png"},
                   {"op": "image", "url": "https://uploads.linear.app/a.png"})
    images = events_named(events, "image")
    first = str(linear.cache / "images" / (hashlib.sha1(b"https://uploads.linear.app/a.png").hexdigest() + ".img"))
    assert images[0] == {"ev": "image", "url": "https://uploads.linear.app/a.png", "path": first}
    assert images[1]["path"].endswith(".img") and len(images) == 3 and images[2] == images[0]
    uploads, elsewhere = linear.download.requests[1:]
    assert uploads["unredirected"] == {"Authorization": KEY} and uploads["headers"] == {"User-agent": "linear-panel"}
    assert uploads["timeout"] == 20
    assert elsewhere["unredirected"] == {}
    assert mode_of(linear.cache / "images") == 0o700


@pytest.mark.parametrize("content_type, body", [("text/html", b"x" * 40), ("image/png", b"tiny"),
                                                ("image/png", b"x" * (10 * 1024 * 1024 + 1))])
def test_image_refuses_bad_downloads(linear, content_type, body):
    with_key(linear)
    serve(linear, {"op": "open"})
    linear.download.content_type, linear.download.body = content_type, body
    events = serve(linear, {"op": "image", "url": "https://uploads.linear.app/x.png"})
    assert events_named(events, "image") == [{"ev": "image", "url": "https://uploads.linear.app/x.png", "path": ""}]


def test_set_issue(linear):
    with_key(linear)
    linear.fake.answer("update", {"data": {"issueUpdate": {"success": True, "issue": issue_node(1, state=DONE, updated="2025-03-01T00:00:00.000Z")}}})
    events = serve(linear, {"op": "open"}, {"op": "set", "id": issue_id(1), "state": DONE, "priority": "1"},
                   {"op": "set", "id": issue_id(1), "priority": 9}, {"op": "set", "id": issue_id(99), "priority": 1})
    assert linear.fake.of("update")[0]["variables"] == {"id": issue_id(1), "input": {"stateId": DONE, "priority": 1}}
    assert len(linear.fake.of("update")) == 1
    assert events[-1] == {"ev": "done", "op": "set", "ok": True, "id": issue_id(1), "msg": ""}
    assert issue_id(1) not in {issue["id"] for issue in events[-2]["issues"]}


def test_set_issue_refused(linear):
    with_key(linear)
    linear.fake.answer("update", {"data": {"issueUpdate": {"success": False}}})
    events = serve(linear, {"op": "open"}, {"op": "set", "id": issue_id(1), "priority": 0})
    assert events[-1] == {"ev": "done", "op": "set", "ok": False, "id": issue_id(1), "msg": "Linear didn’t take that change"}


def test_search_and_set_a_found_issue(linear):
    with_key(linear)
    linear.fake.answer("search", {"data": {"issues": {"nodes": [issue_node(8, state=DONE), issue_node(9, trashed=True)]}}})
    linear.fake.answer("update", {"data": {"issueUpdate": {"success": True, "issue": issue_node(8, state=DONE, priority=4)}}})
    events = serve(linear, {"op": "open"}, {"op": "search", "q": "  eng-12 "}, {"op": "search", "q": "   "},
                   {"op": "set", "id": issue_id(8), "priority": 4})
    found = events_named(events, "found")
    assert len(found) == 1 and found[0]["q"] == "eng-12" and [issue["id"] for issue in found[0]["issues"]] == [issue_id(8)]
    variables = linear.fake.of("search")[0]["variables"]["f"]
    assert variables["or"] == [{"title": {"containsIgnoreCase": "eng-12"}}, {"number": {"eq": 12}}]
    assert variables["state"] == {"id": {"nin": sorted([TODO, DOING])}}
    assert events[-1]["ok"] is True


@pytest.mark.parametrize("op, message", [("read", "Marked read"), ("snooze", "Snoozed until tomorrow 9:00")])
def test_inbox_read_and_snooze(linear, op, message):
    with_key(linear)
    linear.fake.answer("note", {"data": {"notificationUpdate": {"success": True}}})
    events = serve(linear, {"op": "open"}, {"op": op, "id": NOTE_ID}, {"op": op, "id": issue_id(1)})
    assert events[-1] == {"ev": "done", "op": op, "ok": True, "id": NOTE_ID, "msg": message}
    assert events_named(events, "inbox")[-1]["items"] == []
    update = linear.fake.of("note")
    assert len(update) == 1 and update[0]["variables"]["id"] == NOTE_ID
    saved = json.loads((linear.cache / "inbox.json").read_text())[NOTE_ID]
    if op == "read":
        assert list(update[0]["variables"]["input"]) == ["readAt"] and saved["read"] is True
    else:
        today = time.localtime()
        nine = time.mktime((today.tm_year, today.tm_mon, today.tm_mday + 1, 9, 0, 0, 0, 0, -1))
        expected = time.strftime("%Y-%m-%dT%H:%M:%S.000Z", time.gmtime(nine))
        assert update[0]["variables"]["input"] == {"snoozedUntilAt": expected} and saved["snoozed"] == expected


def test_inbox_update_refused(linear):
    with_key(linear)
    events = serve(linear, {"op": "open"}, {"op": "read", "id": NOTE_ID})
    assert events[-1] == {"ev": "done", "op": "read", "ok": False, "id": NOTE_ID, "msg": "Linear didn’t take that"}


def test_close_and_refresh(linear):
    with_key(linear)
    events = serve(linear, {"op": "open"}, {"op": "refresh"}, {"op": "close"}, {"op": "poke"})
    assert [request["kind"] for request in linear.fake.requests] == ["me", "meta", "issues", "inbox", "delta",
                                                                      "meta", "issues", "delta"]
    assert events[-1]["ev"] == "synced"


def test_key_op_checks_and_saves_the_key(linear):
    events = serve(linear, {"op": "key", "key": "nope"}, {"op": "key", "key": "  " + KEY + " "})
    assert events == [{"ev": "hello", "key": False},
                      {"ev": "keyResult", "ok": False, "msg": "That isn’t a Linear personal API key (they start with lin_api_)"},
                      {"ev": "keyResult", "ok": True}, {"ev": "hello", "key": True}]
    assert (linear.state / "key").read_text() == KEY + "\n"
    assert mode_of(linear.state / "key") == 0o600 and mode_of(linear.state) == 0o700


def test_key_op_refused(linear):
    linear.fake.answer("check", (401, {}, {}))
    events = serve(linear, {"op": "key", "key": KEY})
    assert events[-1] == {"ev": "keyResult", "ok": False, "msg": "Linear didn’t accept that key"}
    linear.fake.answer("check", (503, {}, {}))
    events = serve(linear, {"op": "key", "key": KEY})
    assert events[-1] == {"ev": "keyResult", "ok": False, "msg": "Linear is having trouble (503)"}
    assert not (linear.state / "key").exists()


def test_key_op_while_open_syncs(linear):
    events = serve(linear, {"op": "open"}, {"op": "key", "key": KEY})
    assert [event["ev"] for event in events] == ["hello", "hello", "keyResult", "hello", "me", "team", "list", "inbox", "synced"]


def test_cli_key(linear):
    assert run_main(linear, ["key"], "bad\n") == (1, "", "That isn’t a Linear personal API key (they start with lin_api_)\n")
    assert run_main(linear, ["key"], KEY + "\n") == (0, "Saved; the panel uses it from now on\n", "")
    assert (linear.state / "key").read_text() == KEY + "\n"
    linear.fake.answer("check", (401, {}, {}))
    assert run_main(linear, ["key"], KEY + "\n") == (1, "", "Linear refused the API key; paste a new one\n")


def test_cli_forget(linear):
    with_key(linear)
    linear.cache.mkdir(parents=True)
    (linear.cache / "me.json").write_text("{}")
    assert run_main(linear, ["forget"]) == (0, "Removed the key and the cache\n", "")
    assert not (linear.state / "key").exists() and not linear.cache.exists()
    assert run_main(linear, ["forget"]) == (0, "Removed the key and the cache\n", "")


def test_cli_usage(linear):
    assert run_main(linear, ["usage"]) == (1, "", "No key yet: open the panel and paste one\n")
    with_key(linear)
    linear.fake.headers["X-RateLimit-Complexity-Remaining"] = "250000"
    linear.fake.headers["X-RateLimit-Complexity-Limit"] = "3000000"
    assert run_main(linear, ["usage"]) == (0, "requests left this hour: 1400 of 1500\ncomplexity left this hour: 250000 of 3000000\n", "")


@pytest.mark.parametrize("argv", [[], ["nope"], ["serve-ish"]])
def test_cli_unknown(linear, argv):
    code, stdout, stderr = run_main(linear, argv)
    assert (code, stdout) == (1, "")
    assert stderr.startswith("usage: linear-panel serve | key | forget | usage\n")
