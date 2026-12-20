import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Rectangle {
  id: root

  property Controller controller: null

  readonly property bool selected: visible && controller.current !== null && controller.current.everywhere === true

  visible: controller.searching && !controller.farHere
  width: parent.width
  height: visible ? 50 : 0
  radius: Style.radius.card
  color: selected ? Theme.selected : "transparent"
  border.width: 1
  border.color: Theme.edge

  Item {
    id: tile
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    width: 26
    height: 26

    Rectangle {
      anchors.fill: parent
      radius: Style.radius.tileSmall
      color: Theme.selected
      border.width: 1
      border.color: Theme.tint(0.09)
    }

    Icon {
      anchors.centerIn: parent
      path: Icons.search
      size: 13
      strokeWidth: 2
      color: Theme.muted
    }
  }

  Column {
    anchors.left: tile.right
    anchors.leftMargin: Style.space.xl
    anchors.right: enter.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxs

    Label {
      width: parent.width
      text: "Search all of Linear for “" + root.controller.findText.trim() + "”"
      font.weight: Style.weight.medium
    }

    Label {
      width: parent.width
      text: "Backlog, Done and every other status · one request"
      font.pixelSize: Style.font.body
      color: Theme.faint
    }
  }

  KeyCap {
    id: enter
    visible: root.selected
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    label: "↵"
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.controller.select(root.controller.nav.length - 1)
  }
}
