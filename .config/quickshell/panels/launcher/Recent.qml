import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import "Launcher.js" as Launcher

Item {
  id: root

  property var ids: []

  function remember(id) {
    ids = Launcher.rememberRecent(ids, id)
    Quickshell.execDetached(["sh", "-c", "mkdir -p \"$1\" && printf '%s' \"$2\" > \"$1/recent.json\"", "sh", Paths.stateOf("launcher"), JSON.stringify(ids)])
  }

  FileView {
    id: file
    path: Paths.stateOf("launcher") + "/recent.json"
    printErrors: false
    onLoaded: {
      try {
        const parsed = JSON.parse(text())
        root.ids = Array.isArray(parsed) ? parsed.map(String) : []
      } catch (error) {
        root.ids = []
      }
    }
  }
}
