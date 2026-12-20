import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import "LocalSend.js" as LocalSend

Item {
  id: root

  readonly property string runDir: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/localsend-panel"

  property var snapshot: ({})
  property bool alive: false
  property string clipKind: ""
  property string clipText: ""

  readonly property var devices: snapshot.devices || []
  readonly property var received: snapshot.received || []
  readonly property var outgoing: snapshot.outgoing || null
  readonly property var incoming: snapshot.incoming || null
  readonly property bool receivingOn: snapshot.receiving === true
  readonly property string alias: snapshot.alias || ""
  readonly property string destination: LocalSend.tilde(snapshot.destination || Paths.home + "/Downloads", Paths.home)
  readonly property string destinationPath: snapshot.destination || Paths.home + "/Downloads"
  readonly property bool sending: !!outgoing && (outgoing.state === "waiting" || outgoing.state === "sending")
  readonly property bool asking: !!incoming && incoming.state === "asking"
  readonly property bool receiving: !!incoming && incoming.state === "receiving"
  readonly property string clipboard: LocalSend.clipSummary(clipKind, clipText)

  function run(args) {
    Quickshell.execDetached([Paths.script("localsend-panel")].concat(args))
  }

  function refresh() {
    stateFile.reload()
    run(["refresh"])
    clip.running = true
  }

  function receive(line) {
    try {
      snapshot = JSON.parse(line) || {}
      alive = true
    } catch (error) {
    }
  }

  function describeClipboard(output) {
    const text = String(output || "")
    const newline = text.indexOf("\n")
    clipKind = (newline < 0 ? text : text.slice(0, newline)).trim()
    clipText = newline < 0 ? "" : text.slice(newline + 1).replace(/\s+/g, " ").trim()
  }

  FileView {
    id: stateFile
    path: root.runDir + "/state.json"
    watchChanges: true
    printErrors: false
    onLoaded: root.receive(text())
    onLoadFailed: root.alive = false
    onFileChanged: reload()
  }

  Process {
    id: clip
    command: ["sh", "-c", "types=$(wl-paste --list-types 2>/dev/null); case \"$types\" in "
      + "*image/*) echo IMAGE;; "
      + "*text/uri-list*) echo FILES; wl-paste -t text/uri-list 2>/dev/null | grep -c '^file://';; "
      + "'') echo EMPTY;; "
      + "*) echo TEXT; wl-paste --no-newline 2>/dev/null | head -c 160;; esac"]
    stdout: StdioCollector {
      onStreamFinished: root.describeClipboard(text)
    }
  }
}
