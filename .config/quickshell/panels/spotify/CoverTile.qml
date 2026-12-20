import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  required property var modelData
  property Controller controller: null
  property real size: 80

  readonly property bool current: modelData.idx === controller.sel

  width: size
  height: size + 24

  Rectangle {
    visible: root.current
    x: -3
    y: -3
    width: root.size + 6
    height: root.size + 6
    radius: 11
    color: "transparent"
    border.width: 2
    border.color: Theme.accent
  }

  Cover {
    width: root.size
    height: root.size
    corner: 8
    item: root.modelData.item
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onPositionChanged: root.controller.hover(root.modelData.idx)
    onClicked: mouse => {
      root.controller.focusField()
      root.controller.activate(root.modelData.idx, (mouse.modifiers & Qt.ControlModifier) !== 0)
    }
  }

  RoundButton {
    visible: root.current || mouse.containsMouse
    x: root.size - 34
    y: root.size - 34
    width: 28
    height: 28
    icon: Icons.play
    iconSize: 13
    fill: Theme.accent
    ink: Theme.onColor
    onClicked: {
      root.controller.hover(root.modelData.idx)
      root.controller.play(root.modelData.item)
    }
  }

  Label {
    y: root.size + 6
    width: root.size
    text: root.modelData.item.title || ""
    font.pixelSize: Style.font.body
    font.weight: Style.weight.medium
  }
}
