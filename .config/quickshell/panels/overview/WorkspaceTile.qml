import QtQuick
import Quickshell.Widgets
import qs.core
import qs.ui
import "Layout.js" as Layout

Item {
  id: root

  required property int modelData
  required property int index
  property Controller controller: null
  property Item wallpaper: null
  property bool live: true

  readonly property int workspaceId: modelData
  readonly property bool picked: workspaceId === controller.selectedWs
  readonly property bool current: workspaceId === controller.activeWs
  readonly property bool dropping: controller.dragging && controller.dropWs === workspaceId
  readonly property bool lit: picked || dropping
  readonly property var windows: controller.byWs[workspaceId] || []
  readonly property real scaleDown: controller.tileWidth / controller.screenWidth

  function appear() {
    opacity = 0
    entrance.restart()
  }

  width: controller.tileWidth
  height: controller.tileHeight + 32
  opacity: 0
  Component.onCompleted: if (controller.opened) appear()

  Connections {
    target: root.controller
    function onOpenedChanged() {
      if (root.controller.opened)
        root.appear()
    }
  }

  SequentialAnimation {
    id: entrance
    PauseAnimation { duration: Style.duration(40 + root.index * 25) }
    NumberAnimation { target: root; property: "opacity"; to: 1; duration: Style.duration(Style.motion.slow); easing.type: Easing.OutCubic }
  }

  ClippingRectangle {
    id: face
    width: root.controller.tileWidth
    height: root.controller.tileHeight
    radius: Style.radius.window
    color: Theme.light ? Theme.wallpaper : Theme.inset

    ShaderEffectSource {
      anchors.fill: parent
      sourceItem: root.wallpaper
      live: true
    }

    Repeater {
      model: root.windows

      WindowShot {
        required property var modelData
        x: modelData.x * root.scaleDown
        y: modelData.y * root.scaleDown
        width: modelData.w * root.scaleDown
        height: modelData.h * root.scaleDown
        radius: 3
        source: root.live ? modelData.wayland : null
        appId: modelData.appId
        iconSize: 0
      }
    }

    Rectangle {
      anchors.fill: parent
      color: Theme.tint(0.05)
      visible: mouse.containsMouse || root.dropping
    }
  }

  Rectangle {
    anchors.fill: face
    anchors.margins: root.lit ? -2 : 0
    radius: root.lit ? 14 : 12
    color: "transparent"
    border.width: root.lit ? 2 : 1
    border.color: root.lit ? Theme.accent : mouse.containsMouse ? Theme.tint(0.24) : Theme.tint(0.12)
  }

  Row {
    anchors.horizontalCenter: face.horizontalCenter
    y: root.controller.tileHeight + 10
    spacing: Style.space.md

    Rectangle {
      width: Math.max(22, number.implicitWidth + 12)
      height: 22
      radius: 7
      color: root.current ? Theme.accent : Theme.tint(0.10)

      Label {
        id: number
        anchors.centerIn: parent
        text: String(root.workspaceId)
        color: root.current ? Theme.onColor : Theme.text
        font.pixelSize: Style.font.body
        font.weight: Style.weight.bold
      }
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, root.controller.tileWidth - 30)
      text: Layout.appsOn(root.windows)
      color: root.windows.length > 0 ? root.controller.quietText : Theme.faint
      font.pixelSize: Style.font.body
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: face
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.controller.goWorkspace(root.workspaceId)
  }
}
