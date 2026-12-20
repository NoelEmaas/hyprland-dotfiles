import QtQuick
import Quickshell.Io
import "Launcher.js" as Launcher

Item {
  id: root

  property string raw: "[]"

  readonly property var rows: Launcher.bindRows(raw)

  function refresh() {
    reader.running = true
  }

  Process {
    id: reader
    command: ["hyprctl", "binds", "-j"]
    stdout: StdioCollector {
      onStreamFinished: if (text.trim().startsWith("[")) root.raw = text
    }
  }
}
