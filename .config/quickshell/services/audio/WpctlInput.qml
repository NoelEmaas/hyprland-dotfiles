import QtQuick
import Quickshell
import Quickshell.Io
import "Audio.js" as Audio

Scope {
  id: root

  property var node: null
  property bool live: false

  readonly property bool active: !!node && !node.audio
  readonly property int nodeId: active ? node.id : -1

  property bool known: false
  property real volume: 0
  property bool muted: false
  property var pendingVolume: null
  property var pendingMute: null

  function read() {
    if (nodeId < 0 || reader.running || writer.running)
      return
    reader.command = ["wpctl", "get-volume", `${nodeId}`]
    reader.running = true
  }

  function setVolume(value) {
    if (nodeId < 0)
      return
    volume = Audio.clamp(value, 0, 1)
    pendingVolume = ["wpctl", "set-volume", `${nodeId}`, volume.toFixed(2)]
    flush()
  }

  function setMuted(value) {
    if (nodeId < 0 || !known)
      return
    muted = value
    pendingMute = ["wpctl", "set-mute", `${nodeId}`, value ? "1" : "0"]
    flush()
  }

  function flush() {
    if (reader.running || writer.running)
      return
    const next = pendingMute || pendingVolume
    if (!next)
      return
    if (next === pendingMute)
      pendingMute = null
    else
      pendingVolume = null
    writer.command = next
    writer.running = true
  }

  onNodeIdChanged: {
    known = false
    pendingVolume = null
    pendingMute = null
    read()
  }

  Timer {
    interval: 2000
    running: root.live && root.active
    repeat: true
    triggeredOnStart: true
    onTriggered: root.read()
  }

  Process {
    id: reader
    stdout: StdioCollector {
      onStreamFinished: {
        const level = Audio.parseWpctlVolume(text)
        if (!level || reader.command[2] !== `${root.nodeId}` || root.pendingVolume || root.pendingMute)
          return
        root.volume = level.volume
        root.muted = level.muted
        root.known = true
      }
    }
    onExited: root.flush()
  }

  Process {
    id: writer
    onExited: {
      if (root.pendingMute || root.pendingVolume)
        root.flush()
      else
        root.read()
    }
  }
}
