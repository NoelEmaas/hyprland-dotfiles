import QtQuick
import Quickshell.Io
import qs.services.system

Item {
  id: root

  property bool active: true
  property string layoutName: ""

  readonly property string code: {
    const name = layoutName.replace(/\(.*\)/, "").trim()
    return name.slice(0, 2).toUpperCase()
  }

  Process {
    command: ["hyprctl", "devices", "-j"]
    running: root.active
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const keyboards = JSON.parse(text).keyboards || []
          const main = keyboards.find(keyboard => keyboard.main) || keyboards[keyboards.length - 1]
          root.layoutName = main ? String(main.active_keymap || "") : ""
        } catch (error) {
          root.layoutName = ""
        }
      }
    }
  }

  Connections {
    target: Compositor

    function onRawEvent(event) {
      if (event.name !== "activelayout")
        return
      const parts = String(event.data || "").split(",")
      if (parts.length > 1)
        root.layoutName = parts.slice(1).join(",")
    }
  }
}
