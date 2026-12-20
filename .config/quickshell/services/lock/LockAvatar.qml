import QtQuick
import Quickshell.Widgets
import qs.core

Item {
  id: root

  property string userName: ""
  property string facePath: ""

  width: 84
  height: 84

  Rectangle {
    anchors.fill: parent
    anchors.margins: -1
    radius: width / 2
    color: Theme.tint(0.16)
  }

  ClippingRectangle {
    anchors.fill: parent
    radius: 42
    color: Theme.hover

    Image {
      id: face
      anchors.fill: parent
      source: root.facePath ? `file://${root.facePath}` : ""
      sourceSize: Qt.size(168, 168)
      fillMode: Image.PreserveAspectCrop
      asynchronous: true
      cache: false
      visible: status === Image.Ready
    }

    Text {
      anchors.centerIn: parent
      visible: face.status !== Image.Ready
      textFormat: Text.PlainText
      text: root.userName.charAt(0).toUpperCase()
      color: Theme.text
      font.family: Theme.font
      font.pixelSize: 32
      font.weight: Style.weight.semibold
    }
  }
}
