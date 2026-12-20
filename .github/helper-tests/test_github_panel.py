import json
import subprocess
import time

import pytest

from conftest import json_lines, load_helper, run_main

SHA = "a" * 40


class FakeGh:
    def __init__(self):
        self.calls = []
        self.routes = []
        self.raise_error = None

    def route(self, match, stdout="", returncode=0, stderr=""):
        self.routes.append((match, stdout, returncode, stderr))

    def __call__(self, args, capture_output=False, text=False, timeout=None):
        self.calls.append((args, timeout))
        if self.raise_error:
            raise self.raise_error
        joined = " ".join(args)
        for match, stdout, returncode, stderr in self.routes:
            if match(joined) if callable(match) else match in joined:
                return subprocess.CompletedProcess(args, returncode, stdout, stderr)
        return subprocess.CompletedProcess(args, 0, "", "")


@pytest.fixture
def github(xdg_dirs, monkeypatch):
    module = load_helper("github-panel")
    fake = FakeGh()
    opened = []
    monkeypatch.setattr(module.subprocess, "run", fake)
    monkeypatch.setattr(module.subprocess, "Popen", lambda args, **kwargs: opened.append(args))
    module.fake = fake
    module.opened = opened
    module.xdg_dirs = xdg_dirs
    return module


def gh_args(github):
    return [args[1:] for args, _ in github.fake.calls]


@pytest.mark.parametrize("argv", [[], ["nope"], ["prs"], ["pr", "o/r"], ["merge", "o/r", "1"], ["close", "o/r", "1"]])
def test_usage_goes_to_stderr_with_code_2(github, argv):
    code, stdout, stderr = run_main(github, argv)
    assert (code, stdout) == (2, "")
    assert stderr.startswith("usage: github-panel COMMAND\n")
    assert stderr.rstrip("\n").endswith("open an https address in the browser")


@pytest.mark.parametrize("argv, message", [
    (["prs", "not-a-repo"], "Not a repository name"),
    (["pr", "o/r", "x1"], "Not a number"),
    (["pr", "o/r", "1234567890"], "Not a number"),
    (["annotation", "o/r", "1" * 21], "Not a number"),
    (["merge", "o/r", "1", "fast", "0", "0", SHA], "Bad merge arguments"),
    (["merge", "o/r", "1", "squash", "2", "0", SHA], "Bad merge arguments"),
    (["merge", "o/r", "1", "squash", "0", "0", "abc"], "Bad head commit"),
    (["close", "o/r", "1", "yes"], "Bad close arguments"),
    (["open", "http://example.org"], "Only https addresses open from here"),
])
def test_bad_arguments_are_refused(github, argv, message):
    assert run_main(github, argv) == (2, "", message + "\n")
    assert github.fake.calls == []


def test_merge_builds_the_gh_command_and_prints_its_last_line(github):
    github.fake.route("pr merge", stdout="working\n\n✓ Merged\n  \n")
    code, stdout, _ = run_main(github, ["merge", "o/r", "12", "squash", "1", "1", SHA, "Title\x01here"])
    assert (code, stdout) == (0, "✓ Merged\n")
    assert gh_args(github) == [["pr", "merge", "12", "-R", "o/r", "--squash", "--match-head-commit", SHA,
                                "--delete-branch", "--auto", "--subject", "Title here"]]
    assert github.fake.calls[0][1] == 90


def test_rebase_merge_drops_the_subject(github):
    run_main(github, ["merge", "o/r", "12", "rebase", "0", "0", SHA, "Title"])
    assert gh_args(github) == [["pr", "merge", "12", "-R", "o/r", "--rebase", "--match-head-commit", SHA]]


@pytest.mark.parametrize("argv, expected", [
    (["ready", "o/r", "3"], ["pr", "ready", "3", "-R", "o/r"]),
    (["draft", "o/r", "3"], ["pr", "ready", "3", "-R", "o/r", "--undo"]),
    (["reopen", "o/r", "3"], ["pr", "reopen", "3", "-R", "o/r"]),
    (["close", "o/r", "3", "1"], ["pr", "close", "3", "-R", "o/r", "--delete-branch"]),
    (["close", "o/r", "3", "0"], ["pr", "close", "3", "-R", "o/r"]),
    (["rerun", "o/r", "99999999999"], ["run", "rerun", "99999999999", "--failed", "-R", "o/r"]),
])
def test_pull_request_actions(github, argv, expected):
    assert run_main(github, argv) == (0, "", "")
    assert gh_args(github) == [expected]


def test_open_hands_https_to_xdg_open(github):
    assert run_main(github, ["open", "https://github.com/o/r/pull/1"]) == (0, "", "")
    assert github.opened == [["xdg-open", "https://github.com/o/r/pull/1"]]


def test_gh_failures_map_to_messages_and_codes(github):
    github.fake.raise_error = FileNotFoundError()
    assert run_main(github, ["ready", "o/r", "1"]) == (127, "", "gh isn’t installed\n")
    github.fake.raise_error = subprocess.TimeoutExpired("gh", 1)
    assert run_main(github, ["ready", "o/r", "1"]) == (3, "", "GitHub didn’t answer in time\n")
    github.fake.raise_error = None
    github.fake.route("pr ready", returncode=4, stderr="first\nlast line\x07\n")
    assert run_main(github, ["ready", "o/r", "1"]) == (4, "", "last line\n")


def test_gh_signed_out_message(github):
    github.fake.route("pr ready", returncode=1, stderr="To get started run: gh auth login\n")
    assert run_main(github, ["ready", "o/r", "1"]) == (1, "", "gh isn’t signed in: run gh auth login\n")


def test_gh_empty_failure_message(github):
    github.fake.route("pr ready", returncode=5)
    assert run_main(github, ["ready", "o/r", "1"]) == (5, "", "gh failed\n")


def repo_line(name, pushed, node_id, archived=False, private=False):
    return json.dumps({"repo": name, "pushed": pushed, "private": private, "archived": archived, "id": node_id})


def route_repos(github):
    lines = [repo_line("me/old", "2024-01-01T00:00:00Z", "R_old"),
             repo_line("me/new", "2025-01-01T00:00:00Z", "R_new", private=True),
             repo_line("me/new", "2025-01-01T00:00:00Z", "R_dup"),
             repo_line("me/gone", "2025-02-01T00:00:00Z", "R_gone", archived=True),
             repo_line("bad name", "2025-02-01T00:00:00Z", "R_bad"),
             repo_line("me/noid", "2023-01-01T00:00:00Z", "bad id!"),
             "not json"]
    github.fake.route("--paginate", stdout="\n".join(lines) + "\n")
    github.fake.route("nodes(ids:$ids)", stdout=json.dumps({"data": {"nodes": [
        {"id": "R_new", "pullRequests": {"totalCount": 3}}, None, {"id": "R_other"}]}}))
    github.fake.route("api user --jq .login", stdout="me\n")
    github.fake.route("/users/me/events", stdout="PushEvent\tme/old\t2025-03-01T00:00:00Z\nWatchEvent\tme/new\t2025-03-02T00:00:00Z\n")


def test_repos_lists_counts_activity_and_caches(github):
    route_repos(github)
    code, stdout, _ = run_main(github, ["repos"])
    expected = [
        {"repo": "me/new", "pushed": "2025-01-01T00:00:00Z", "private": True, "open": 3},
        {"repo": "me/old", "pushed": "2024-01-01T00:00:00Z", "private": False, "open": 0, "active": "2025-03-01T00:00:00Z"},
        {"repo": "me/noid", "pushed": "2023-01-01T00:00:00Z", "private": False, "open": 0},
    ]
    assert code == 0 and json.loads(stdout) == expected
    cache = github.xdg_dirs["cache"] / "github-panel" / "repos.json"
    assert json.loads(cache.read_text()) == expected
    assert stdout == cache.read_text() + "\n"
    counts = [args for args in gh_args(github) if "graphql" in args]
    assert counts[0][:3] == ["api", "graphql", "-f"] and counts[0][4:] == ["-f", "ids[]=R_old", "-f", "ids[]=R_new"]
    assert github.fake.calls[0][1] == 60
    assert ["api", "/users/me/events?per_page=100&page=1", "--jq", ".[] | [.type, .repo.name, .created_at] | @tsv"] in gh_args(github)
    assert run_main(github, ["repos", "--cached"])[1] == stdout


def test_repos_survives_failing_counts_and_activity(github):
    github.fake.route("--paginate", stdout=repo_line("me/a", "2025-01-01T00:00:00Z", "R_a") + "\n")
    github.fake.route("graphql", returncode=1, stderr="boom")
    github.fake.route("api user", returncode=1, stderr="boom")
    code, stdout, stderr = run_main(github, ["repos"])
    assert code == 0 and json.loads(stdout) == [{"repo": "me/a", "pushed": "2025-01-01T00:00:00Z", "private": False, "open": 0}]
    assert stderr == "boom\nboom\n"


def test_repos_cached_without_a_cache(github):
    assert run_main(github, ["repos", "--cached"]) == (0, "[]\n", "")


def check_run(name, conclusion, started, status="COMPLETED", database_id=1):
    return {"__typename": "CheckRun", "databaseId": database_id, "name": name, "status": status, "conclusion": conclusion,
            "startedAt": started, "completedAt": "", "detailsUrl": "https://x/" + name,
            "checkSuite": {"workflowRun": {"databaseId": 7, "event": "push", "workflow": {"name": "ci"}}, "app": {"name": "Actions"}}}


def open_pr(number, author="me"):
    contexts = [check_run("lint", "FAILURE", "2025-01-01T00:00:00Z", database_id=1),
                check_run("lint", "SUCCESS", "2025-01-02T00:00:00Z", database_id=2),
                check_run("test", None, "", status="IN_PROGRESS", database_id=3),
                check_run("queued", None, "", status="QUEUED", database_id=4),
                check_run("skip", "SKIPPED", "", database_id=5),
                check_run("stop", "CANCELLED", "", database_id=6),
                {"__typename": "StatusContext", "context": "ext", "state": "ERROR", "targetUrl": "https://ext",
                 "description": "bad\x01", "createdAt": "2025-01-03T00:00:00Z"}]
    return {"number": number, "title": "Fix it", "url": "https://github.com/o/r/pull/%d" % number, "isDraft": False,
            "state": "OPEN", "createdAt": "c", "updatedAt": "u", "author": {"login": author},
            "headRefName": "feature", "baseRefName": "main", "headRefOid": SHA, "headRepositoryOwner": {"login": "o"},
            "mergeable": "MERGEABLE", "mergeStateStatus": "CLEAN", "reviewDecision": "APPROVED", "viewerCanUpdate": True,
            "comments": {"totalCount": 2}, "commitCount": {"totalCount": 4}, "autoMergeRequest": None,
            "reviewRequests": {"nodes": [{"requestedReviewer": {"login": "me"}}, {"requestedReviewer": {"slug": "core"}},
                                         {"requestedReviewer": {}}]},
            "latestOpinionatedReviews": {"nodes": [{"state": "APPROVED", "author": {"login": "ann"}},
                                                   {"state": "CHANGES_REQUESTED", "author": {"login": "bob"}},
                                                   {"state": "COMMENTED", "author": {"login": "cy"}}]},
            "last": {"nodes": [{"commit": {"committedDate": "p", "statusCheckRollup": {"contexts": {"nodes": contexts}}}}]}}


def test_prs_shapes_open_and_recently_closed(github):
    recent = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() - 3600))
    older = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() - 7200))
    stale = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(time.time() - 200000))
    closed = [{"number": 8, "state": "MERGED", "mergedAt": older, "author": None},
              {"number": 9, "state": "CLOSED", "closedAt": recent, "author": {"login": "x"}},
              {"number": 10, "state": "CLOSED", "closedAt": stale}]
    data = {"viewer": {"login": "me"}, "repository": {
        "nameWithOwner": "o/r", "url": "https://github.com/o/r", "viewerPermission": "MAINTAIN",
        "squashMergeAllowed": True, "mergeCommitAllowed": False, "rebaseMergeAllowed": True, "autoMergeAllowed": True,
        "deleteBranchOnMerge": False, "owner": {"login": "o"},
        "open": {"totalCount": 1, "nodes": [open_pr(5)]}, "closed": {"nodes": closed}}}
    github.fake.route("graphql", stdout=json.dumps({"data": data}))
    code, stdout, _ = run_main(github, ["prs", "o/r"])
    result = json.loads(stdout)
    assert code == 0
    assert result["at"] >= int(time.time()) - 5
    del result["at"]
    pr = result["open"][0]
    assert [check["name"] for check in pr["checks"]] == ["lint", "test", "queued", "skip", "stop", "ext"]
    assert [check["state"] for check in pr["checks"]] == ["pass", "run", "queued", "skip", "cancel", "fail"]
    assert pr["checks"][0] == {"kind": "run", "id": 2, "run": 7, "name": "lint", "workflow": "ci", "event": "push",
                               "state": "pass", "started": "2025-01-02T00:00:00Z", "completed": "", "url": "https://x/lint"}
    assert pr["checks"][-1] == {"kind": "status", "id": 0, "run": 0, "name": "ext", "workflow": "", "event": "",
                                "state": "fail", "started": "2025-01-03T00:00:00Z", "completed": "", "url": "https://ext",
                                "note": "bad"}
    del pr["checks"]
    assert pr == {"n": 5, "title": "Fix it", "url": "https://github.com/o/r/pull/5", "draft": False, "state": "open",
                  "author": "me", "mine": True, "updated": "u", "created": "c", "merged": "", "closed": "",
                  "head": "feature", "base": "main", "headOwner": "o", "comments": 2, "headSha": SHA, "commits": 4,
                  "mergeable": "MERGEABLE", "mergeState": "CLEAN", "review": "APPROVED", "canUpdate": True,
                  "auto": False, "requested": ["me", "@core", "@team"], "reviewMe": True, "approved": ["ann"],
                  "changes": ["bob"], "pushed": "p"}
    assert [pr["n"] for pr in result.pop("closed")] == [9, 8]
    del result["open"]
    assert result == {"viewer": "me", "repo": "o/r", "url": "https://github.com/o/r", "owner": "o", "write": True,
                      "methods": ["squash", "rebase"], "autoMerge": True, "deleteOnMerge": False, "openCount": 1,
                      "closedCount": 2}
    args = gh_args(github)[0]
    assert args[:3] == ["api", "graphql", "-f"] and args[4:] == ["-f", "owner=o", "-f", "name=r"]


def test_prs_missing_repository(github):
    github.fake.route("graphql", stdout=json.dumps({"data": {"viewer": {"login": "me"}, "repository": None}}))
    assert run_main(github, ["prs", "o/r"]) == (2, "", "That repository isn’t there, or you can’t see it\n")


def test_graphql_errors_without_data(github):
    github.fake.route("graphql", stdout=json.dumps({"errors": [{"message": "Nope\x02"}]}))
    assert run_main(github, ["prs", "o/r"]) == (2, "", "Nope\n")
    github.fake.routes.clear()
    github.fake.route("graphql", stdout=json.dumps({"errors": [{}]}))
    assert run_main(github, ["pr", "o/r", "5"]) == (2, "", "GitHub refused the query\n")


def test_pr_prints_one_pull_request(github):
    github.fake.route("graphql", stdout=json.dumps({"data": {"viewer": {"login": "zed"},
                                                             "repository": {"pullRequest": open_pr(5, author=None)}}}))
    code, stdout, _ = run_main(github, ["pr", "o/r", "5"])
    pr = json.loads(stdout)
    assert code == 0 and pr["n"] == 5 and pr["author"] == "ghost" and not pr["mine"] and not pr["reviewMe"]
    assert gh_args(github)[0][4:] == ["-f", "owner=o", "-f", "name=r", "-F", "n=5"]


def test_pr_missing(github):
    github.fake.route("graphql", stdout=json.dumps({"data": {"repository": {"pullRequest": None}}}))
    assert run_main(github, ["pr", "o/r", "5"]) == (2, "", "That pull request isn’t there\n")


@pytest.mark.parametrize("notes, lines", [
    ([], []),
    ("not a list", []),
    ([{"annotation_level": "warning", "path": "a.py", "start_line": 3, "message": "warn"},
      {"annotation_level": "failure", "path": "b.py", "start_line": 9, "title": "Boom",
       "message": "\n first\n\nsecond\nthird\nfourth"}],
     ["b.py:9 › Boom", "first", "second"]),
    ([{"annotation_level": "notice", "path": ".github", "message": "one\ntwo\nthree\nfour"}], ["one", "two", "three"]),
    ([{"annotation_level": "notice", "path": "c.py", "message": "x"}], ["c.py", "x"]),
])
def test_annotation_picks_the_first_failure(github, notes, lines):
    github.fake.route("annotations", stdout=json.dumps(notes))
    code, stdout, _ = run_main(github, ["annotation", "o/r", "123"])
    assert (code, json_lines(stdout)) == (0, [{"lines": lines}])
    assert gh_args(github) == [["api", "repos/o/r/check-runs/123/annotations", "-q", "."]]
    assert github.fake.calls[0][1] == 20


def test_annotation_with_unreadable_output(github):
    github.fake.route("annotations", stdout="{oops")
    assert run_main(github, ["annotation", "o/r", "123"]) == (0, '{"lines": []}\n', "")
