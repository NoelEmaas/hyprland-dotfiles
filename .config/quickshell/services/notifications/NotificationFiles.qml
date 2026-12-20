import QtQuick
import Quickshell
import Quickshell.Io
import "Store.js" as Store

Scope {
  id: root

  required property var store

  property var unsaved: ({})
  property bool liveLoaded: false
  property bool historyLoaded: false
  property bool quietLoaded: false

  readonly property string directory: store.stateDir
  readonly property bool ready: store.storeReady

  function save(file) {
    unsaved[file] = true
    if (!saveTimer.running)
      saveTimer.start()
  }

  function flush() {
    if (unsaved.live && liveLoaded) {
      delete unsaved.live
      liveFile.setText(Store.serialise(store.liveEntries))
    }
    if (unsaved.history && historyLoaded) {
      delete unsaved.history
      historyFile.setText(Store.serialise(store.historyEntries))
    }
    if (unsaved.quiet && quietLoaded) {
      delete unsaved.quiet
      quietFile.setText(Store.serialiseQuiet({ dnd: store.doNotDisturb }))
    }
    if (unsaved.appQuiet) {
      delete unsaved.appQuiet
      appQuietFile.setText(JSON.stringify(store.appQuiet))
    }
  }

  function loadLive(text) {
    if (liveLoaded)
      return
    const stored = Store.parseLive(text)
    liveLoaded = true
    if (store.deck) {
      const kept = store.deck.restoreRows(stored, false)
      store.liveEntries = Store.mergeLive(stored.filter(entry => kept.has(entry.key)), store.liveEntries)
    } else {
      stored.forEach(entry => store.storeRecord(entry, "expired"))
    }
    if (unsaved.live || Store.serialise(store.liveEntries) !== String(text))
      save("live")
  }

  function loadHistory(text) {
    if (historyLoaded)
      return
    store.historyEntries = Store.retain(store.historyEntries.concat(Store.parseHistory(text)), Date.now() / 1000)
    historyLoaded = true
    if (unsaved.history || Store.serialise(store.historyEntries) !== String(text))
      save("history")
  }

  function loadQuiet(text) {
    if (quietLoaded)
      return
    const read = Store.parseQuiet(text)
    if (read)
      store.doNotDisturb = read.dnd
    quietLoaded = true
    if (unsaved.quiet)
      save("quiet")
  }

  Timer {
    id: saveTimer
    interval: 250
    onTriggered: root.flush()
  }

  FileView {
    id: liveFile
    path: root.ready ? root.directory + "/live.json" : ""
    atomicWrites: true
    printErrors: false
    onLoaded: root.loadLive(text())
    onLoadFailed: root.loadLive("")
  }

  FileView {
    id: historyFile
    path: root.ready ? root.directory + "/history.json" : ""
    atomicWrites: true
    printErrors: false
    onLoaded: root.loadHistory(text())
    onLoadFailed: root.loadHistory("")
  }

  FileView {
    id: quietFile
    path: root.ready ? root.directory + "/quiet.json" : ""
    atomicWrites: true
    printErrors: false
    onLoaded: root.loadQuiet(text())
    onLoadFailed: root.loadQuiet("")
  }

  FileView {
    id: appQuietFile
    path: root.ready ? root.directory + "/app-quiet.json" : ""
    atomicWrites: true
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.store.appQuiet = Store.parseAppQuiet(text())
    onLoadFailed: root.store.appQuiet = ({})
  }

  Process {
    running: true
    command: ["bash", "-c", `umask 077
dir=$1
mkdir -p -- "$dir" && chmod 700 -- "$dir" || exit 1
for name in live.json history.json quiet.json app-quiet.json; do
  file=$dir/$name
  [[ -L $file ]] && rm -f -- "$file"
  if [[ -f $file ]]; then chmod 600 -- "$file"; elif [[ ! -e $file ]]; then : >"$file"; fi
done`, "notifications-state", root.directory]
    onExited: code => root.store.storeReady = code === 0
  }

  Component.onDestruction: flush()
}
