import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property Controller controller: null
  property string iconPath: Icons.speaker
  property real value: 0
  property bool muted: false
  property bool usable: true
  property bool hasCursor: false
  property bool roundBottom: true

  signal moved(real value)
  signal rightClicked()
  signal hovered()

  width: parent ? parent.width : 0
  height: 48

  onHasCursorChanged: if (hasCursor) controller.reveal(root)

  CursorFill {
    shown: root.hasCursor
    roundBottom: root.roundBottom
  }

  Icon {
    id: icon
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    size: 16
    strokeWidth: 1.75
    color: Theme.muted
    path: root.iconPath
  }

  Slider {
    id: slider
    anchors.left: icon.right
    anchors.leftMargin: 12 - knobSize / 2
    anchors.right: percent.left
    anchors.rightMargin: 12 - knobSize / 2
    anchors.verticalCenter: parent.verticalCenter
    value: root.value
    opacity: root.muted ? 0.5 : 1
    enabled: root.usable
    onMoved: next => root.moved(next)
    onRightClicked: root.rightClicked()
  }

  Percent {
    id: percent
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    level: slider.dragging ? slider.liveValue : root.value
  }

  HoverHandler {
    onHoveredChanged: if (hovered) root.hovered()
  }
}
