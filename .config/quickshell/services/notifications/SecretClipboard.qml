import QtQuick
import Quickshell
import Quickshell.Io

Item {
  id: root

  property string held: ""

  function copySecret(text) {
    const value = String(text || "")
    if (!value || value.length > 64)
      return
    Quickshell.execDetached(["wl-copy", "--sensitive", "--", value])
    held = value
    life.restart()
  }

  Timer {
    id: life
    interval: 60000
    onTriggered: reader.running = true
  }

  Process {
    id: reader
    command: ["wl-paste", "--no-newline"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        if (root.held && String(text) === root.held)
          Quickshell.execDetached(["wl-copy", "--clear"])
        root.held = ""
      }
    }
  }
}
