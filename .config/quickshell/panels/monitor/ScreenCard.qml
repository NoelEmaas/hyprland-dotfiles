import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property Item map: null
  property var displays: null
  property Controller controller: null
  property var rect: null

  property real dragX: 0
  property real dragY: 0
  property real pressX: 0
  property real pressY: 0

  readonly property var mirrors: displays.mirroredBy[rect.name] || []
  readonly property bool isCurrent: displays.layoutMovable && controller.current !== null && controller.current.name === rect.name
  readonly property bool dragging: dragX !== 0 || dragY !== 0
  readonly property bool movable: displays.layoutMovable && !displays.pendingRects

  function release() {
    const moved = Math.abs(dragX) + Math.abs(dragY) > 3
    const spot = map.toLayout(x, y)
    dragX = 0
    dragY = 0
    if (moved)
      displays.dropDisplay(rect.name, spot.x, spot.y, 8 / map.ratio)
    else
      controller.select(rect.name)
  }

  x: map.offsetX + (rect.x - map.bounds.x) * map.ratio + dragX
  y: map.offsetY + (rect.y - map.bounds.y) * map.ratio + dragY
  width: Math.max(4, rect.w * map.ratio - 2)
  height: Math.max(4, rect.h * map.ratio - 2)
  z: dragging ? 1 : 0
  radius: 4
  color: isCurrent ? Theme.soft : Theme.raised
  border.width: isCurrent && map.hasCursor ? 2 : 1
  border.color: isCurrent ? Theme.accent : Theme.border

  Rectangle {
    anchors.fill: parent
    z: -1
    radius: parent.radius
    color: Theme.group
  }

  Repeater {
    model: root.mirrors.length

    Rectangle {
      required property int index

      x: (index + 1) * root.map.stackStep
      y: -(index + 1) * root.map.stackStep
      z: -2 - index
      width: root.width
      height: root.height
      radius: root.radius
      color: Theme.hover
      border.width: 1
      border.color: Theme.border
    }
  }

  Label {
    anchors.centerIn: parent
    width: Math.min(implicitWidth, parent.width - 6)
    horizontalAlignment: Text.AlignHCenter
    text: [root.rect.name, ...root.mirrors].join(" + ")
    color: root.isCurrent ? Theme.text : Theme.muted
    font.pixelSize: Style.font.small
    font.weight: root.isCurrent ? Style.weight.semibold : Style.weight.medium
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    preventStealing: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: !root.movable ? Qt.ArrowCursor : pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
    onPressed: event => {
      if (event.button === Qt.RightButton) {
        root.controller.openRotate(root.rect.name, root, event.x, event.y)
        return
      }
      const point = mapToItem(root.map, event.x, event.y)
      root.pressX = point.x
      root.pressY = point.y
    }
    onPositionChanged: event => {
      if (!root.movable || !(pressedButtons & Qt.LeftButton))
        return
      const point = mapToItem(root.map, event.x, event.y)
      root.dragX = point.x - root.pressX
      root.dragY = point.y - root.pressY
    }
    onReleased: event => {
      if (event.button !== Qt.RightButton)
        root.release()
    }
    onCanceled: {
      root.dragX = 0
      root.dragY = 0
    }
  }
}
