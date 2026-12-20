import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import "Linear.js" as Linear

Item {
  id: root

  readonly property string stateDir: Paths.stateOf("linear-panel")

  property bool active: false
  property var hasKey: null
  property bool keyBusy: false
  property string keyError: ""
  property var me: null
  property var people: ({})
  property string listTeam: ""
  property var issues: []
  property var meta: ({})
  property var inbox: []
  property bool inboxSeen: false
  property var details: ({})
  property var images: ({})
  property string error: ""
  property bool loading: false
  property var far: null
  property var lastChange: null
  property var saved: ({ team: "", group: "status" })
  property double lastPoke: 0
  property int retryDelay: 3000

  readonly property var teams: me ? me.teams : []
  readonly property var team: Linear.find(teams, listTeam)
  readonly property bool allTeams: listTeam === "all"
  readonly property var cycle: !allTeams && meta[listTeam] && meta[listTeam].cycles ? meta[listTeam].cycle || null : null
  readonly property var openIssues: issues.filter(issue => Linear.isOpen(meta, issue))

  signal message(string text, bool alarming)
  signal keyAccepted()
  signal listReset()

  function send(request) {
    if (helper.running)
      helper.write(JSON.stringify(request) + "\n")
  }

  function open() {
    active = true
    loading = true
    if (helper.running)
      send({ op: "open", team: saved.team })
    else if (!restart.running)
      helper.running = true
  }

  function close() {
    active = false
    send({ op: "close" })
  }

  function poke() {
    const now = Date.now()
    if (now - lastPoke > 10000) {
      lastPoke = now
      send({ op: "poke" })
    }
  }

  function save(change) {
    saved = Object.assign({}, saved, change)
    savedFile.setText(JSON.stringify(saved))
  }

  function chooseTeam(id) {
    if (id === listTeam)
      return
    save({ team: id })
    loading = true
    send({ op: "team", team: id })
  }

  function refresh() {
    loading = true
    send({ op: "refresh" })
  }

  function submitKey(key) {
    keyBusy = true
    keyError = ""
    send({ op: "key", key })
  }

  function stateOf(issue) {
    return Linear.stateOf(meta, issue, Theme.hex(Theme.muted))
  }

  function statesFor(team) {
    return Linear.statesFor(meta, team)
  }

  function projectOf(issue) {
    return Linear.projectOf(meta, issue)
  }

  function nameOf(id) {
    return people[id] ? people[id].name : ""
  }

  function findIssue(id) {
    return Linear.find(issues, id) || Linear.find(far ? far.issues : [], id)
  }

  function patch(id, fields) {
    const update = list => list.map(issue => issue.id === id ? Object.assign({}, issue, fields) : issue)
    issues = update(issues)
    if (far)
      far = Object.assign({}, far, { issues: update(far.issues || []) })
  }

  function change(issue, field, value) {
    const from = field === "state" ? issue.st : issue.p
    if (from === value)
      return
    lastChange = { id: issue.id, field, from }
    patch(issue.id, field === "state" ? { st: value } : { p: value })
    send({ op: "set", id: issue.id, [field]: value })
    const label = field === "state" ? stateOf(Object.assign({}, issue, { st: value })).name : Linear.priorityNames[value]
    message(issue.key + " → " + label, false)
  }

  function undo() {
    const last = lastChange
    const issue = last ? Linear.find(issues, last.id) : null
    if (!issue) {
      message("Nothing to undo", false)
      return
    }
    lastChange = null
    change(issue, last.field, last.from)
    lastChange = null
  }

  function searchAll(query, text) {
    if (!query || (far && far.query === query && !far.failed))
      return
    far = { query, issues: [], busy: true, failed: false }
    send({ op: "search", q: text })
  }

  function clearSearch() {
    far = null
  }

  function requestIssue(id) {
    send({ op: "issue", id })
  }

  function requestImage(url) {
    if (images[url] === undefined)
      send({ op: "image", url })
  }

  function markRead(note) {
    send({ op: "read", id: note.id })
  }

  function snooze(note) {
    send({ op: "snooze", id: note.id })
  }

  function withEntry(map, key, value) {
    const next = Object.assign({}, map)
    next[key] = value
    return next
  }

  function receive(line) {
    let event
    try {
      event = JSON.parse(line)
    } catch (error) {
      return
    }
    if (!event || typeof event !== "object")
      return
    if (event.people && typeof event.people === "object")
      people = event.people
    switch (event.ev) {
    case "hello": return handleHello(event)
    case "keyResult": return handleKeyResult(event)
    case "me": return handleMe(event)
    case "team": return handleTeam(event)
    case "list": return handleList(event)
    case "inbox": return handleInbox(event)
    case "found": return handleFound(event)
    case "detail": return handleDetail(event)
    case "image": return handleImage(event)
    case "synced": return handleSynced()
    case "error": return handleError(event)
    case "done": return handleDone(event)
    }
  }

  function handleHello(event) {
    hasKey = event.key === true
    if (hasKey && active)
      send({ op: "open", team: saved.team })
  }

  function handleKeyResult(event) {
    keyBusy = false
    keyError = event.ok ? "" : String(event.msg || "Linear didn’t accept that key")
    if (event.ok) {
      loading = true
      keyAccepted()
    }
  }

  function handleMe(event) {
    me = { id: event.id || "", org: event.org || "", orgKey: event.orgKey || "", teams: Array.isArray(event.teams) ? event.teams : [] }
  }

  function handleTeam(event) {
    if (event.team !== listTeam) {
      issues = []
      listReset()
    }
    listTeam = event.team || ""
    if (event.team && event.team !== saved.team)
      save({ team: event.team })
  }

  function handleList(event) {
    listTeam = event.team || ""
    issues = Array.isArray(event.issues) ? event.issues : []
    meta = event.meta || {}
    loading = false
  }

  function handleInbox(event) {
    inbox = Array.isArray(event.items) ? event.items : []
    inboxSeen = true
  }

  function handleFound(event) {
    if (far && String(event.q || "").toLowerCase() === far.query)
      far = { query: far.query, issues: Array.isArray(event.issues) ? event.issues : [], busy: false, failed: false }
  }

  function handleDetail(event) {
    details = withEntry(details, event.id, event)
  }

  function handleImage(event) {
    images = withEntry(images, event.url, event.path || "")
  }

  function handleSynced() {
    error = ""
    loading = false
  }

  function handleError(event) {
    error = String(event.msg || "")
    loading = false
    if (far && far.busy)
      far = { query: far.query, issues: [], busy: false, failed: true }
    if (active && error)
      message(error, true)
  }

  function handleDone(event) {
    if (event.msg)
      message(event.msg, event.ok !== true)
  }

  function loadSaved(text) {
    try {
      const value = JSON.parse(text) || {}
      saved = {
        team: typeof value.team === "string" && /^([0-9a-f-]{36}|all)$/.test(value.team) ? value.team : "",
        group: Linear.isGrouping(value.group) ? value.group : "status"
      }
    } catch (error) {
    }
  }

  Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", "-m", "700", stateDir])

  FileView {
    id: savedFile
    path: root.stateDir + "/saved.json"
    printErrors: false
    onLoaded: root.loadSaved(text())
  }

  Process {
    id: helper
    command: [Paths.script("linear-panel"), "serve"]
    stdinEnabled: true
    stdout: SplitParser {
      onRead: line => {
        root.retryDelay = 3000
        root.receive(line)
      }
    }
    onStarted: {
      if (root.active)
        root.send({ op: "open", team: root.saved.team })
    }
    onExited: code => {
      if (code === 127) {
        root.hasKey = false
        return
      }
      if (!root.active)
        return
      restart.interval = root.retryDelay
      restart.restart()
      root.retryDelay = Math.min(60000, root.retryDelay * 2)
    }
  }

  Timer {
    id: restart
    onTriggered: helper.running = true
  }
}
