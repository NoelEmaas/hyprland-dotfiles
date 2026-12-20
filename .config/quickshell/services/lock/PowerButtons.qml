import QtQuick
import Quickshell
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property string armed: ""

  signal activity()

  function power(action) {
    activity()
    if (action !== "suspend" && armed !== action) {
      armed = action
      disarm.restart()
      return
    }
    armed = ""
    Quickshell.execDetached(["systemctl", action])
  }

  implicitWidth: buttons.implicitWidth
  implicitHeight: buttons.implicitHeight

  Timer {
    id: disarm
    interval: 3000
    onTriggered: root.armed = ""
  }

  Label {
    anchors.right: buttons.right
    anchors.bottom: buttons.top
    anchors.bottomMargin: Style.space.lg
    visible: root.armed !== ""
    text: root.armed === "reboot" ? "Click again to restart" : "Click again to shut down"
    color: root.armed === "reboot" ? Theme.yellow : Theme.red
    font.pixelSize: Style.font.body
    font.weight: Style.weight.medium
  }

  Row {
    id: buttons
    spacing: Style.space.lg

    LockRoundButton {
      iconPath: Icons.moon
      onActivated: root.power("suspend")
    }

    LockRoundButton {
      iconPath: Icons.restart
      armed: root.armed === "reboot"
      hue: Theme.yellow
      onActivated: root.power("reboot")
    }

    LockRoundButton {
      iconPath: Icons.power
      armed: root.armed === "poweroff"
      hue: Theme.red
      onActivated: root.power("poweroff")
    }
  }
}
