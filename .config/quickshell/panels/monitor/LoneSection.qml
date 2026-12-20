import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Column {
  id: root

  property Controller controller: null

  readonly property var current: controller.current

  width: parent ? parent.width : 0
  spacing: Style.space.md

  SectionLabel {
    text: "Displays"
  }

  Group {
    width: parent.width

    Item {
      id: lone
      width: parent.width
      height: Style.size.row

      Icon {
        id: icon
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        size: 16
        strokeWidth: 1.75
        color: Theme.accent
        path: root.current && root.current.builtIn ? Icons.laptop : Icons.monitor
      }

      Label {
        anchors.left: icon.right
        anchors.leftMargin: Style.space.xl
        anchors.right: note.left
        anchors.rightMargin: Style.space.xl
        anchors.verticalCenter: parent.verticalCenter
        text: root.current ? root.current.title : ""
        font.weight: Style.weight.medium
      }

      Label {
        id: note
        anchors.right: parent.right
        anchors.rightMargin: Style.space.xl
        anchors.verticalCenter: parent.verticalCenter
        text: "Main"
        color: Theme.muted
        font.pixelSize: Style.font.body
      }

      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onPressed: event => {
          if (root.current)
            root.controller.openRotate(root.current.name, lone, event.x, event.y)
        }
      }
    }

    Item {
      width: parent.width
      height: Style.size.row

      Rectangle {
        x: 40
        width: parent.width - 40
        height: 1
        color: Theme.divider
      }

      Icon {
        id: plus
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        size: 16
        strokeWidth: 1.75
        color: Theme.muted
        path: "M12 5v14M5 12h14"
      }

      Label {
        anchors.left: plus.right
        anchors.leftMargin: Style.space.xl
        anchors.right: parent.right
        anchors.rightMargin: Style.space.xl
        anchors.verticalCenter: parent.verticalCenter
        text: "Connect a display to arrange it here"
        color: Theme.muted
      }
    }
  }
}
