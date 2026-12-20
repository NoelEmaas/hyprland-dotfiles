import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "LocalSend.js" as LocalSend

Item {
  id: root

  property Controller controller: null

  readonly property var device: controller.device
  readonly property string status: !controller.store.alive ? "The LocalSend service isn’t running"
    : device ? "LocalSend open · " + device.ip
    : "Open LocalSend on a device on the same Wi‑Fi"

  width: parent.width
  height: 74

  Rectangle {
    x: root.controller.side
    y: 14
    width: parent.width - root.controller.side * 2
    height: 60
    radius: Style.radius.card
    color: Theme.tint(0.035)
    border.width: 1
    border.color: Theme.tint(0.07)

    Item {
      id: tile
      x: 12
      anchors.verticalCenter: parent.verticalCenter
      width: Style.size.tileLarge
      height: Style.size.tileLarge

      RaisedTile {
        anchors.fill: parent
        radius: Style.radius.tileLarge
        hot: mouse.containsMouse
      }

      Icon {
        anchors.centerIn: parent
        size: 17
        strokeWidth: 1.75
        path: LocalSend.isComputer(root.device) ? Icons.laptop : Icons.phone
        color: root.controller.ready ? Theme.green : Theme.muted
      }
    }

    Column {
      anchors.left: tile.right
      anchors.leftMargin: Style.space.xl
      anchors.right: trailing.left
      anchors.rightMargin: 16
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xxs

      Label {
        width: parent.width
        font.pixelSize: Style.font.title
        font.weight: Style.weight.semibold
        text: root.device ? root.controller.deviceName : "Searching for devices…"
      }

      Label {
        width: parent.width
        font.pixelSize: Style.font.body
        color: Theme.muted
        text: root.status
      }
    }

    Row {
      id: trailing
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xl

      StatusBadge {
        anchors.verticalCenter: parent.verticalCenter
        ready: root.controller.ready
        pulsing: !root.controller.ready && root.controller.opened
      }

      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 20
        color: Theme.tint(0.1)
      }

      KeyHint {
        anchors.verticalCenter: parent.verticalCenter
        key: "D"
        label: "Devices"
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.toggleDevices()
    }
  }
}
