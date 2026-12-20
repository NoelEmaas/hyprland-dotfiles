import QtQuick
import qs.core
import "Layout.js" as Layout

Item {
  id: root

  property string wallpaper: ""
  property real screenWidth: 1920
  property real screenHeight: 1200
  property real devicePixelRatio: 1

  readonly property alias wallpaperItem: image
  readonly property color floor: Theme.light ? Theme.wallpaper : Theme.inset

  signal clicked()

  Rectangle {
    anchors.fill: parent
    color: root.floor
  }

  Image {
    id: image
    y: -Style.size.bar
    width: root.screenWidth
    height: root.screenHeight
    source: root.wallpaper
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    sourceSize: Qt.size(Math.round(root.screenWidth * root.devicePixelRatio), Math.round(root.screenHeight * root.devicePixelRatio))
  }

  Rectangle {
    anchors.fill: parent
    color: Theme.shade(0.62)
  }

  MouseArea {
    anchors.fill: parent
    onClicked: root.clicked()
  }

  Canvas {
    id: frame

    readonly property string outline: Layout.framePath(width, 16)

    anchors.fill: parent
    renderStrategy: Canvas.Cooperative
    onOutlineChanged: requestPaint()
    onPaint: {
      const context = getContext("2d")
      context.reset()
      context.fillStyle = Theme.solidWindowBorder
      context.save()
      context.translate(0, 1.5 / Math.max(1, root.devicePixelRatio))
      context.path = outline
      context.fill()
      context.restore()
      context.fillStyle = Theme.background
      context.path = outline
      context.fill()
    }

    Connections {
      target: Theme
      function onValuesChanged() { frame.requestPaint() }
    }
  }
}
