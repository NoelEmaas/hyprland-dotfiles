import QtQuick
import Quickshell.Wayland
import Quickshell.Widgets
import qs.core
import qs.ui

ClippingRectangle {
  id: root

  property string wallpaper: ""
  property var windows: []
  property real screenWidth: 1920
  property real devicePixelRatio: 1
  property bool live: false

  readonly property real factor: width / Math.max(1, screenWidth)

  radius: 10
  color: Theme.sunken

  Image {
    anchors.fill: parent
    source: root.wallpaper
    fillMode: Image.PreserveAspectCrop
    sourceSize.width: Math.round(root.width * root.devicePixelRatio * 1.5)
    asynchronous: true
    mipmap: true
    opacity: root.windows.length === 0 ? 0.55 : 1
  }

  Repeater {
    model: root.windows

    ClippingRectangle {
      id: shot

      required property var modelData

      x: modelData.x * root.factor
      y: modelData.y * root.factor
      width: modelData.width * root.factor
      height: modelData.height * root.factor
      radius: 3
      color: Theme.background

      ScreencopyView {
        anchors.fill: parent
        captureSource: root.live ? shot.modelData.source : null
        live: true
        paintCursor: false
      }
    }
  }

  Label {
    anchors.centerIn: parent
    visible: root.windows.length === 0
    text: "Empty"
    font.pixelSize: Style.font.body
    font.weight: Style.weight.medium
    opacity: 0.85
  }

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: "transparent"
    border.width: 1
    border.color: Theme.tint(0.12)
  }
}
