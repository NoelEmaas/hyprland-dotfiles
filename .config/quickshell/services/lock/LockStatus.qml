import QtQuick
import Quickshell.Services.UPower
import qs.core
import qs.services.system
import qs.ui
import "../../ui/Icons.js" as Icons

Rectangle {
  id: root

  property bool active: true

  readonly property LockGlass glass: LockGlass {}
  readonly property var battery: PowerSupply.device
  readonly property bool batteryShown: !!battery && battery.isPresent && battery.isLaptopBattery !== false
  readonly property real percent: {
    const value = Number(battery?.percentage) || 0
    return Math.max(0, Math.min(100, value <= 1 ? value * 100 : value))
  }
  readonly property bool charging: !!battery && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)
  readonly property color outline: Theme.alpha(Theme.muted, 0.6)

  visible: batteryShown || layout.code !== ""
  height: 40
  width: row.implicitWidth + 28
  radius: 20
  color: glass.frosted(0.5)
  border.width: 1
  border.color: Theme.tint(0.08)

  KeyboardLayout {
    id: layout
    active: root.active
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: Style.space.lg

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      visible: layout.code !== ""
      path: Icons.keyboard
      size: 16
      color: Theme.muted
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      visible: layout.code !== ""
      text: layout.code
      color: Theme.muted
      font.pixelSize: Style.font.text
      font.weight: Style.weight.semibold
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      visible: layout.code !== "" && root.batteryShown
      width: 1
      height: 14
      color: Theme.tint(0.12)
    }

    Item {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.batteryShown
      width: 25
      height: 11

      Rectangle {
        width: 22
        height: 11
        radius: 3.5
        color: "transparent"
        border.width: 1.5
        border.color: root.outline

        Rectangle {
          x: 2.5
          y: 2.5
          height: parent.height - 5
          width: Math.max(1.5, (parent.width - 5) * root.percent / 100)
          radius: 1.5
          color: root.charging ? Theme.green : root.percent <= 15 ? Theme.red : Theme.muted
        }
      }

      Rectangle {
        x: 23
        y: 3.5
        width: 2
        height: 4
        radius: 1
        color: root.outline
      }
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      visible: root.batteryShown
      text: `${Math.round(root.percent)}%`
      color: Theme.muted
      font.pixelSize: Style.font.text
      font.weight: Style.weight.medium
    }
  }
}
