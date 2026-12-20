import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Column {
  id: root

  property var request: null

  signal triggered()

  spacing: Style.space.md

  SectionTitle {
    title: "Pull request"
  }

  Rectangle {
    width: parent.width
    height: 50
    radius: 10
    color: "transparent"
    border.width: 1
    border.color: Theme.tint(0.09)

    Icon {
      id: icon
      x: 14
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.pr
      size: 15
      strokeWidth: 1.9
      color: Theme.green
    }

    Column {
      anchors.left: icon.right
      anchors.leftMargin: Style.space.xl
      anchors.right: shortcut.left
      anchors.rightMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xxs

      Label {
        width: parent.width
        text: root.request ? root.request.title : ""
        font.weight: Style.weight.medium
      }

      Label {
        visible: text !== ""
        width: parent.width
        text: root.request ? root.request.sub || "" : ""
        font.pixelSize: Style.font.body
        color: Theme.faint
      }
    }

    KeyCap {
      id: shortcut
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      label: "H"
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.triggered()
    }
  }
}
