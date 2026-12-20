import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Rectangle {
  id: root

  property Controller controller: null

  width: parent ? parent.width : 0
  height: 40
  radius: Style.radius.group
  color: Theme.alpha(Theme.yellow, mouse.containsMouse ? 0.2 : 0.14)
  border.width: controller.cursor.on("portal") ? 1 : 0
  border.color: Theme.yellow

  Icon {
    id: icon
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    path: Icons.globe
    size: 16
    strokeWidth: 1.75
    color: Theme.yellow
  }

  Label {
    anchors.left: icon.right
    anchors.leftMargin: Style.space.xl
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    text: "Sign into network"
    color: Theme.yellow
    font.weight: Style.weight.semibold
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onContainsMouseChanged: if (containsMouse) root.controller.cursor.point("portal")
    onClicked: root.controller.openPortal()
  }
}
