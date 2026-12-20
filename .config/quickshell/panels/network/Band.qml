import QtQuick
import Quickshell.Io
import qs.core
import "../../services/network/Network.js" as Net

Item {
  id: root

  property bool active: false
  property bool holding: false
  property string current: ""
  property string selected: "auto"
  property var available: []
  property string pending: ""

  readonly property bool busy: pending !== ""
  readonly property string effective: busy ? pending : selected
  readonly property bool pinned: effective !== "auto"
  readonly property string summary: {
    if (busy)
      return `Switching to ${pending === "auto" ? "automatic" : Net.bandName(pending)}…`
    if (pinned)
      return `Pinned to ${Net.bandName(effective)}`
    return current !== "" ? `Automatic · on ${Net.bandName(current)}` : "Automatic"
  }

  function update(raw) {
    const next = Net.parseBand(raw)
    if ((busy || holding) && next.available.length === 0)
      return
    current = next.current
    selected = next.selected
    available = next.available
  }

  function refresh() {
    if (!reader.running)
      reader.running = true
  }

  function choose(band) {
    if (!band || writer.running)
      return
    pending = band
    writer.command = [Paths.script("network.sh"), "band", band]
    writer.running = true
  }

  function toggleAuto() {
    if (selected !== "auto")
      choose("auto")
    else if (current !== "")
      choose(current)
  }

  Process {
    id: reader
    command: [Paths.script("network.sh"), "band"]
    stdout: StdioCollector {
      onStreamFinished: root.update(text)
    }
  }

  Process {
    id: writer
    onExited: code => {
      if (code === 0)
        root.selected = root.pending
      root.pending = ""
      root.refresh()
    }
  }

  Timer {
    interval: 4000
    repeat: true
    triggeredOnStart: true
    running: root.active
    onTriggered: root.refresh()
  }
}
