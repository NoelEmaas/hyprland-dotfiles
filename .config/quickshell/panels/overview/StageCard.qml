import QtQuick
import QtQuick.Effects
import qs.core
import qs.ui

Item {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null
  property var place: ({ x: 0, y: 0, w: 0, h: 0 })
  property bool live: true
  property Item sceneItem: null
  property real appearance: 0

  readonly property bool hot: controller.stageIndex === index && !controller.dragging
  readonly property bool lifted: controller.dragging && controller.dragWindow.address === modelData.address

  signal dragged(real x, real y)

  function appear() {
    appearance = 0
    entrance.restart()
  }

  x: place.x
  y: place.y
  width: place.w
  height: place.h
  opacity: appearance * (lifted ? 0.35 : 1)
  scale: 0.96 + 0.04 * appearance
  Component.onCompleted: if (controller.opened) appear()

  Connections {
    target: root.controller
    function onOpenedChanged() {
      if (root.controller.opened)
        root.appear()
    }
    function onSelectedWsChanged() {
      root.appear()
    }
  }

  SequentialAnimation {
    id: entrance
    PauseAnimation { duration: Style.duration(60 + root.index * 30) }
    NumberAnimation { target: root; property: "appearance"; to: 1; duration: Style.duration(Style.motion.slower); easing.type: Easing.OutCubic }
  }

  RectangularShadow {
    anchors.fill: shot
    radius: Style.radius.window
    blur: 48
    offset.y: 22
    color: Theme.shade(0.6)
  }

  WindowShot {
    id: shot
    anchors.fill: parent
    radius: Style.radius.window
    source: root.live ? root.modelData.wayland : null
    appId: root.modelData.appId
  }

  Rectangle {
    anchors.fill: parent
    anchors.margins: root.hot ? -2 : 0
    radius: root.hot ? 14 : 12
    color: "transparent"
    border.width: root.hot ? 2 : 1
    border.color: root.hot ? Theme.accent : Theme.tint(0.10)
  }

  Row {
    y: root.height + 12
    width: root.width
    spacing: Style.space.lg

    Rectangle {
      width: Style.size.tileMini
      height: Style.size.tileMini
      radius: 7
      color: Theme.tint(0.06)
      border.width: 1
      border.color: Theme.tint(0.08)

      AppIcon {
        anchors.centerIn: parent
        size: 16
        appId: root.modelData.appId
      }
    }

    Label {
      id: appName
      anchors.verticalCenter: parent.verticalCenter
      text: root.modelData.app
      font.weight: Style.weight.semibold
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.max(0, root.width - 24 - appName.implicitWidth - 20)
      text: root.modelData.title
      color: root.controller.quietText
      font.pixelSize: Style.font.body
    }
  }

  MouseArea {
    id: mouse

    property point pressedAt: Qt.point(0, 0)
    property bool moved: false

    anchors.fill: parent
    hoverEnabled: true
    preventStealing: true
    cursorShape: root.controller.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
    onEntered: root.controller.hoverStage(root.index)
    onPressed: event => {
      pressedAt = Qt.point(event.x, event.y)
      moved = false
    }
    onPositionChanged: event => {
      if (!pressed)
        return
      if (!moved && Math.abs(event.x - pressedAt.x) + Math.abs(event.y - pressedAt.y) > 10) {
        moved = true
        root.controller.startDrag(root.modelData)
      }
      if (moved) {
        const point = mapToItem(root.sceneItem, event.x, event.y)
        root.dragged(point.x, point.y)
      }
    }
    onReleased: if (moved) root.controller.endDrag()
    onCanceled: root.controller.cancelDrag()
    onClicked: if (!moved) root.controller.focusWindow(root.modelData)
  }

  CloseBadge {
    x: root.width - 13
    y: -13
    visible: root.hot
    onClicked: root.controller.closeWindow(root.modelData)
  }
}
