import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import "Github.js" as Github

Item {
  id: root

  readonly property string stateDir: Paths.stateOf("github-panel")
  readonly property string helper: Paths.script("github-panel")

  property var saved: ({ repo: "", visits: {}, method: "squash" })
  property var pulls: null
  property string error: ""
  property bool queued: false
  property var repos: []
  property var notes: ({})
  property var actions: []
  property var watched: ({})
  property int watchTurn: 0

  readonly property string repo: saved.repo || ""
  readonly property string owner: repo.split("/")[0] || ""
  readonly property string name: repo.split("/")[1] || ""
  readonly property var repoData: pulls && pulls.repo === repo ? pulls : null
  readonly property bool loading: pullsProcess.running
  readonly property bool waiting: !repoData && (!error || loading)
  readonly property bool reposLoading: reposProcess.running
  readonly property bool busy: actionProcess.running
  readonly property bool canWrite: repoData !== null && repoData.write === true
  readonly property bool anyRunning: repoData !== null && repoData.open.some(pr => Github.counts(pr).running > 0)
  readonly property int watchCount: Object.keys(watched).length

  signal message(string text, bool alarming)

  function save(change) {
    saved = Object.assign({}, saved, change)
    savedFile.setText(JSON.stringify(saved))
  }

  function loadSaved(text) {
    try {
      saved = Github.readSaved(text)
    } catch (error) {
    }
  }

  function lastLine(text) {
    return String(text || "").trim().split("\n").pop()
  }

  function refresh() {
    if (repo === "")
      return
    if (pullsProcess.running) {
      queued = true
      return
    }
    pullsProcess.forRepo = repo
    pullsProcess.command = [helper, "prs", repo]
    pullsProcess.running = true
  }

  function receivePulls(code) {
    if (pullsProcess.forRepo !== repo)
      return
    if (code !== 0) {
      const text = lastLine(pullsErrors.text)
      error = code === 127 ? "gh isn’t installed" : text ? text.slice(0, 140) : "Couldn’t reach GitHub"
      return
    }
    try {
      const value = JSON.parse(String(pullsOutput.text || ""))
      if (value && Array.isArray(value.open) && Array.isArray(value.closed)) {
        pulls = value
        error = ""
      }
    } catch (failure) {
      error = "GitHub sent something unreadable"
    }
  }

  function chooseRepo(next) {
    const changed = next !== repo
    save({ repo: next, visits: Github.countVisit(saved.visits || {}, next) })
    if (changed) {
      pulls = null
      error = ""
      notes = {}
    }
    refresh()
    return changed
  }

  function loadRepos() {
    if (reposProcess.running)
      return
    reposProcess.command = repos.length > 0 ? [helper, "repos"] : [helper, "repos", "--cached"]
    reposProcess.running = true
  }

  function receiveRepos() {
    try {
      const list = JSON.parse(String(reposOutput.text || "")) || []
      if (Array.isArray(list) && list.length > 0)
        repos = list.filter(item => item && Github.isRepo(item.repo)).slice(0, 300)
          .map(item => Object.assign({}, item, { active: String(item.active || "").slice(0, 40) }))
    } catch (error) {
    }
    if (reposProcess.command.includes("--cached")) {
      reposProcess.command = [helper, "repos"]
      reposProcess.running = true
    }
  }

  function requestNote(check) {
    if (!check || check.state !== "fail" || check.kind !== "run" || !check.id || notes[check.id] !== undefined || noteProcess.running)
      return
    noteProcess.forId = check.id
    noteProcess.command = [helper, "annotation", repo, String(check.id)]
    noteProcess.running = true
  }

  function receiveNote(text) {
    let lines = []
    try {
      const value = JSON.parse(String(text || "")) || {}
      lines = Array.isArray(value.lines) ? value.lines.slice(0, 3).map(line => String(line).slice(0, 140)) : []
    } catch (error) {
    }
    notes = Object.assign({}, notes, { [noteProcess.forId]: lines })
  }

  function act(args, done, then) {
    actions = actions.concat([{ args, done, then: then || null }])
    if (!actionProcess.running)
      nextAction()
  }

  function nextAction() {
    if (actions.length === 0)
      return
    actionProcess.pending = actions[0]
    actions = actions.slice(1)
    actionProcess.command = [helper].concat(actionProcess.pending.args)
    actionProcess.running = true
  }

  function finishAction(code) {
    const action = actionProcess.pending
    if (code === 0) {
      if (action && action.done)
        message(action.done, false)
      if (action && action.then)
        action.then()
    } else {
      const text = lastLine(actionErrors.text)
      message(text ? text.slice(0, 110) : "GitHub didn’t do that", true)
    }
    refreshSoon.restart()
    nextAction()
  }

  function openUrl(url) {
    Quickshell.execDetached([helper, "open", String(url)])
  }

  function isWatched(pr) {
    return !!watched[repo + "#" + pr.n]
  }

  function toggleWatch(pr) {
    const key = repo + "#" + pr.n
    const next = Object.assign({}, watched)
    if (next[key]) {
      delete next[key]
      message("Stopped watching #" + pr.n, false)
    } else if (Github.counts(pr).running === 0) {
      message("Nothing is running on #" + pr.n, false)
      return
    } else {
      next[key] = { repo, n: pr.n, title: pr.title }
      message("You’ll get a notification when #" + pr.n + "’s CI is done", false)
    }
    watched = next
  }

  function pollWatched() {
    const keys = Object.keys(watched)
    if (watchProcess.running || keys.length === 0)
      return
    const entry = watched[keys[watchTurn++ % keys.length]]
    watchProcess.key = entry.repo + "#" + entry.n
    watchProcess.command = [helper, "pr", entry.repo, String(entry.n)]
    watchProcess.running = true
  }

  function receiveWatched(text) {
    let pr = null
    try {
      pr = JSON.parse(String(text || ""))
    } catch (error) {
      return
    }
    const entry = watched[watchProcess.key]
    const result = pr && entry ? Github.watchResult(pr) : ""
    if (result === "")
      return
    const next = Object.assign({}, watched)
    delete next[watchProcess.key]
    watched = next
    Quickshell.execDetached(["notify-send", "-a", "GitHub", `CI finished on #${pr.n} · ${Github.markup(entry.repo)}`,
      Github.markup(String(entry.title).slice(0, 120)) + "\n" + result])
  }

  Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", "-m", "700", stateDir])

  FileView {
    id: savedFile
    path: root.stateDir + "/saved.json"
    printErrors: false
    onLoaded: root.loadSaved(text())
  }

  Process {
    id: pullsProcess

    property string forRepo: ""

    stdout: StdioCollector {
      id: pullsOutput
    }
    stderr: StdioCollector {
      id: pullsErrors
    }
    onExited: code => {
      root.receivePulls(code)
      if (root.queued) {
        root.queued = false
        root.refresh()
      }
    }
  }

  Process {
    id: reposProcess
    stdout: StdioCollector {
      id: reposOutput
    }
    onExited: root.receiveRepos()
  }

  Process {
    id: noteProcess

    property double forId: 0

    stdout: StdioCollector {
      onStreamFinished: root.receiveNote(text)
    }
  }

  Process {
    id: actionProcess

    property var pending: null

    stderr: StdioCollector {
      id: actionErrors
    }
    onExited: code => root.finishAction(code)
  }

  Process {
    id: watchProcess

    property string key: ""

    stdout: StdioCollector {
      onStreamFinished: root.receiveWatched(text)
    }
  }

  Timer {
    id: refreshSoon
    interval: 1500
    onTriggered: root.refresh()
  }

  Timer {
    interval: 30000
    repeat: true
    running: root.watchCount > 0
    onTriggered: root.pollWatched()
  }
}
