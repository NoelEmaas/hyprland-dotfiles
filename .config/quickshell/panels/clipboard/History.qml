import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import qs.services.system
import "Clipboard.js" as Clip

Item {
  id: root

  property var entries: []
  property var meta: ({})
  property bool loaded: false
  property bool failed: false
  property bool watching: true
  property string fullText: ""
  property string fullId: ""
  property int thumbRevision: 0
  property bool stampNext: false
  property double watchStarted: 0
  property var wanted: null
  property var ready: ({})

  readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR") || ""
  readonly property string cacheDir: runtimeDir === "" ? "" : runtimeDir + "/clipboard-panel"
  readonly property string metaDir: Paths.stateOf("clipboard")

  function refresh() {
    if (lister.running)
      listAgain.restart()
    else
      lister.running = true
  }

  function decode(row) {
    if (!row || row.kind === "image")
      return
    wanted = row.id === fullId ? null : row
    if (wanted && !decoder.running)
      decodeWanted()
  }

  function decodeWanted() {
    const row = wanted
    wanted = null
    if (!row)
      return
    fullId = row.id
    fullText = ""
    decoder.command = ["sh", "-c", "printf '%s\\n' \"$1\" | cliphist decode | head -c 20000", "sh", row.line]
    decoder.running = true
  }

  function thumbnails() {
    const pairs = entries
      .map(entry => Clip.rowOf(entry, meta, 0, cacheDir))
      .filter(row => row.kind === "image")
      .slice(0, 60)
      .reduce((list, row) => list.concat([row.cache, row.line]), [])
    if (cacheDir === "" || pairs.length === 0 || thumbs.running)
      return
    thumbs.command = ["sh", "-c", "dir=\"$1\"; shift; mkdir -p -m 700 \"$dir\"; while [ $# -gt 1 ]; do [ -s \"$1\" ] || printf '%s\\n' \"$2\" | cliphist decode > \"$1\"; [ -s \"$1\" ] && echo \"$1\"; shift 2; done", "sh", cacheDir, ...pairs]
    thumbs.running = true
  }

  function remove(rows) {
    const lines = rows.map(row => row.line)
    if (lines.length === 0)
      return
    const gone = new Set(rows.map(row => row.id))
    entries = entries.filter(entry => !gone.has(entry.id))
    Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$@\" | cliphist delete", "sh", ...lines])
    listAgain.restart()
  }

  function togglePin(row) {
    meta = Clip.pinToggled(meta, row.preview)
    save()
  }

  function copy(row) {
    Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$1\" | cliphist decode | wl-copy", "sh", row.line])
  }

  function paste(row) {
    Quickshell.execDetached(["sh", "-c", "sleep 0.25; printf '%s\\n' \"$1\" | cliphist decode | wl-copy && sleep 0.15 && wtype -M shift -k Insert -m shift", "sh", row.line])
  }

  function open(target) {
    if (target !== "")
      Quickshell.execDetached(["xdg-open", target])
  }

  function save() {
    metaFile.setText(JSON.stringify(meta))
  }

  function activeApp() {
    const toplevel = Compositor.activeToplevel
    if (!toplevel)
      return ""
    return String((toplevel.wayland && toplevel.wayland.appId) || (toplevel.lastIpcObject || {})["class"] || "")
  }

  Component.onCompleted: Quickshell.execDetached(["sh", "-c", "mkdir -p -m 700 \"$1\" && chmod 700 \"$1\"", "sh", metaDir])

  FileView {
    id: metaFile
    path: root.metaDir + "/meta.json"
    printErrors: false
    onLoaded: {
      const parsed = Clip.parseMeta(text())
      root.meta = Clip.hashed(parsed)
      if (Object.keys(root.meta).length !== Object.keys(parsed).length)
        root.save()
    }
  }

  Process {
    id: lister
    command: ["cliphist", "-preview-width", "1000", "list"]
    stdout: StdioCollector {
      id: listed
    }
    onExited: code => {
      root.failed = code !== 0
      if (code !== 0)
        return
      root.entries = Clip.parseList(listed.text)
      root.loaded = true
      if (root.stampNext && root.entries.length > 0) {
        root.stampNext = false
        root.meta = Clip.stamped(Clip.pruned(root.meta, root.entries), root.entries[0].preview, Date.now() / 1000, root.activeApp())
        root.save()
      }
      root.thumbnails()
    }
  }

  Process {
    id: decoder
    onExited: root.decodeWanted()
    stdout: StdioCollector {
      onStreamFinished: root.fullText = text
    }
  }

  Process {
    id: thumbs
    stdout: StdioCollector {
      onStreamFinished: {
        root.ready = text.split("\n").filter(Boolean).reduce((found, path) => Object.assign(found, { [path]: true }), {})
        root.thumbRevision++
      }
    }
  }

  Process {
    id: watcher
    running: root.watching
    command: ["wl-paste", "--watch", "echo", "changed"]
    onStarted: root.watchStarted = Date.now()
    onRunningChanged: if (!running && root.watching) watchAgain.restart()
    stdout: SplitParser {
      onRead: if (Date.now() - root.watchStarted > 1500) stampSoon.restart()
    }
  }

  Timer {
    id: stampSoon
    interval: 250
    onTriggered: {
      root.stampNext = true
      root.refresh()
    }
  }

  Timer {
    id: listAgain
    interval: 200
    onTriggered: root.refresh()
  }

  Timer {
    id: watchAgain
    interval: 5000
    onTriggered: watcher.running = root.watching
  }
}
