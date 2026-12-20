import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property bool chosen: store.repo !== ""
  readonly property var badge: controller.badge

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
        path: Icons.repo
      }
    }

    Column {
      anchors.left: tile.right
      anchors.leftMargin: Style.space.xl
      anchors.right: trailing.left
      anchors.rightMargin: 16
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xxs

      Row {
        width: parent.width

        Label {
          text: root.chosen ? root.store.owner + " / " : "GitHub"
          font.pixelSize: Style.font.title
          font.weight: root.chosen ? Style.weight.medium : Style.weight.semibold
          color: root.chosen ? Theme.faint : Theme.text
        }

        Label {
          width: Math.min(implicitWidth, parent.width - 120)
          text: root.store.name
          font.pixelSize: Style.font.title
          font.weight: Style.weight.semibold
        }
      }

      Label {
        width: parent.width
        font.pixelSize: Style.font.body
        color: root.store.error && !root.controller.repo ? Theme.red : Theme.muted
        text: root.controller.subtitle
      }
    }

    Row {
      id: trailing
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xl

      Badge {
        id: badge
        visible: root.badge !== null && !root.controller.picking
        anchors.verticalCenter: parent.verticalCenter
        text: root.badge ? root.badge.text : ""
        tint: root.badge ? Theme[root.badge.tone] : Theme.muted
        spinning: root.badge !== null && root.badge.spin
      }

      Rectangle {
        visible: badge.visible
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 20
        color: Theme.tint(0.1)
      }

      KeyHint {
        anchors.verticalCenter: parent.verticalCenter
        key: "/"
        label: "Switch repo"
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.picking ? root.controller.closePicker() : root.controller.openPicker()
    }
  }
}
