import QtQuick
import Quickshell.Io
import Quickshell.Widgets
import qs.core

Item {
  id: root

  property real size: 26
  property real ring: 2
  property string initial: "?"
  property string facePath: `${Paths.home}/.face`
  property bool pictured: false

  implicitWidth: size
  implicitHeight: size

  FileView {
    path: root.facePath
    printErrors: false
    onLoaded: root.pictured = true
    onLoadFailed: root.pictured = false
  }

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0.0; color: Theme.accent }
      GradientStop { position: 0.55; color: Theme.magenta }
      GradientStop { position: 1.0; color: Theme.orange }
    }
  }

  ClippingRectangle {
    anchors.fill: parent
    anchors.margins: root.ring
    radius: width / 2
    color: Theme.light ? Theme.inset : Theme.track

    Image {
      id: picture
      anchors.fill: parent
      source: root.pictured ? `file://${root.facePath}` : ""
      fillMode: Image.PreserveAspectCrop
      sourceSize: Qt.size(Math.round(root.size * 3), Math.round(root.size * 3))
      asynchronous: true
      smooth: true
      mipmap: true
    }

    Text {
      visible: picture.status !== Image.Ready
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: root.initial
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: Math.round(root.size * 0.42)
      font.weight: Style.weight.semibold
    }
  }
}
