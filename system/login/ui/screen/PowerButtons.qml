import QtQuick
import Quickshell
import qs.core
import "Icons.js" as Icons

Item {
  id: power

  property string armed: ""

  readonly property var confirmations: ({
    reboot: { text: "Click again to restart", color: Theme.yellow },
    poweroff: { text: "Click again to shut down", color: Theme.red }
  })

  width: row.width
  height: row.height

  function press(action) {
    if (action !== "suspend" && armed !== action) {
      armed = action
      disarm.restart()
      return
    }
    armed = ""
    Quickshell.execDetached(["systemctl", action])
  }

  Timer {
    id: disarm
    interval: 3000
    onTriggered: power.armed = ""
  }

  Label {
    anchors.right: parent.right
    anchors.bottom: parent.top
    anchors.bottomMargin: Style.space.lg
    visible: power.armed !== ""
    text: power.confirmations[power.armed]?.text ?? ""
    color: power.confirmations[power.armed]?.color ?? Theme.text
    font.pixelSize: Style.font.body
    font.weight: Style.weight.medium
  }

  Row {
    id: row
    spacing: Style.space.lg

    RoundButton {
      icon: Icons.sleep
      onActivated: power.press("suspend")
    }

    RoundButton {
      icon: Icons.restart
      armed: power.armed === "reboot"
      armedColor: Theme.yellow
      onActivated: power.press("reboot")
    }

    RoundButton {
      icon: Icons.shutDown
      armed: power.armed === "poweroff"
      armedColor: Theme.red
      onActivated: power.press("poweroff")
    }
  }
}
