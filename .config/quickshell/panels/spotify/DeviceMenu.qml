import QtQuick
import QtQuick.Effects
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var store: controller.store

  visible: controller.devicesOpen && store.ready
  z: 5
  width: 280
  x: parent.width - controller.side - width
  height: column.implicitHeight + 12

  RectangularShadow {
    anchors.fill: box
    anchors.topMargin: 12
    anchors.bottomMargin: -12
    radius: box.radius
    blur: 32
    color: Theme.shade(0.5)
  }

  Rectangle {
    id: box
    anchors.fill: parent
    radius: Style.radius.menu
    color: Theme.light ? Theme.background : Qt.lighter(Theme.group, 1.08)
    border.width: 1
    border.color: Theme.tint(0.09)

    MouseArea {
      anchors.fill: parent
    }
  }

  Column {
    id: column
    x: 6
    y: 6
    width: parent.width - 12

    Item {
      width: parent.width
      height: 26

      SectionLabel {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.store.pendingPlay ? "Play where?" : "Play on"
        color: Theme.faint
      }
    }

    Repeater {
      model: root.store.devices

      DeviceChoice {
        controller: root.controller
      }
    }

    Item {
      visible: root.store.devices.length === 0
      width: parent.width
      height: 40

      Label {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        text: "No devices yet. Open Spotify somewhere."
        font.pixelSize: Style.font.body
        color: Theme.muted
      }
    }

    Rectangle {
      x: 6
      width: parent.width - 12
      height: 1
      color: Theme.divider
    }

    Item {
      width: parent.width
      height: 34

      Rectangle {
        anchors.fill: parent
        anchors.topMargin: 3
        radius: 8
        color: showApp.containsMouse ? Theme.hover : "transparent"
      }

      Icon {
        x: 14
        y: 10
        path: Icons.appWindow
        size: 14
        color: Theme.muted
      }

      Label {
        x: 44
        y: 11
        text: "Show the Spotify app"
        color: Theme.muted
      }

      MouseArea {
        id: showApp
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          root.store.showApp()
          root.controller.dismiss()
        }
      }
    }
  }
}
