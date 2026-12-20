import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Rectangle {
  id: root

  property Controller controller: null
  property var segment: null
  property int position: 0

  readonly property bool shown: controller.currentIndex === position
  readonly property bool picked: controller.has("displays", position)
  readonly property bool hot: mouse.containsMouse || picked

  width: Style.size.tile
  height: Style.size.tile
  radius: Style.radius.tile
  color: shown ? Theme.soft : Theme.group
  onPickedChanged: if (picked) controller.reveal(root)

  Rectangle {
    anchors.fill: parent
    radius: parent.radius
    color: Theme.tint(0.04)
    border.width: root.picked ? 1 : 0
    border.color: Theme.tint(0.10)
    visible: root.hot
  }

  Icon {
    anchors.centerIn: parent
    size: 16
    strokeWidth: 1.75
    color: root.shown ? Theme.accent : root.hot ? Theme.text : Theme.muted
    path: root.segment && root.segment.builtIn ? Icons.laptop : Icons.monitor
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.controller.select(root.segment.name)
    onContainsMouseChanged: if (containsMouse) root.controller.point("displays", root.position)
  }
}
