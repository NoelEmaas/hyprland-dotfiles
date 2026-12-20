import QtQuick
import qs.core
import qs.ui
import "Peek.js" as Peek

Item {
  id: root

  property int workspaceId: -1
  property var windows: []
  property string wallpaper: ""
  property real screenWidth: 1920
  property real screenHeight: 1200
  property real devicePixelRatio: 1
  property bool live: false

  readonly property real shoulder: 14
  readonly property real roundness: 18
  readonly property real shadowRoom: 40
  readonly property real pad: 12
  readonly property real headerHeight: 18
  readonly property real previewWidth: 320
  readonly property real previewHeight: Math.round(previewWidth * screenHeight / Math.max(1, screenWidth))
  readonly property real bodyWidth: previewWidth + pad * 2
  readonly property real bodyHeight: pad + headerHeight + 10 + previewHeight + pad
  readonly property real bodyX: shadowRoom + shoulder

  width: bodyWidth + (shoulder + shadowRoom) * 2
  height: bodyHeight + shadowRoom

  PeekShape {
    anchors.fill: parent
    devicePixelRatio: root.devicePixelRatio
    outline: Peek.outline(root.shadowRoom, root.shoulder, root.bodyWidth, root.bodyHeight, root.roundness)
  }

  Item {
    x: root.bodyX + root.pad
    y: root.pad
    width: root.previewWidth
    height: root.headerHeight

    Label {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      text: `Workspace ${root.workspaceId}`
      font.weight: Style.weight.semibold
    }

    Label {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      visible: root.windows.length > 0
      text: Peek.countText(root.windows.length)
      color: Theme.muted
      font.pixelSize: Style.font.body
      font.features: { "tnum": 1 }
    }
  }

  PeekScreen {
    x: root.bodyX + root.pad
    y: root.pad + root.headerHeight + 10
    width: root.previewWidth
    height: root.previewHeight
    wallpaper: root.wallpaper
    windows: root.windows
    screenWidth: root.screenWidth
    devicePixelRatio: root.devicePixelRatio
    live: root.live
  }
}
