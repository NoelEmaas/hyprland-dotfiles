import QtQuick
import qs.core

Item {
  id: avatar

  property string user: ""

  width: 84
  height: 84

  Rectangle {
    anchors.fill: parent
    anchors.margins: -1
    radius: width / 2
    color: Theme.tint(0.16)
  }

  Image {
    id: face
    anchors.fill: parent
    source: Paths.face
    sourceSize: Qt.size(168, 168)
    fillMode: Image.PreserveAspectCrop
    cache: false
    visible: false
    layer.enabled: true
  }

  Rectangle {
    id: circle
    anchors.fill: parent
    radius: width / 2
    visible: false
    layer.enabled: true
  }

  MaskedFill {
    visible: face.status === Image.Ready
    source: face
    mask: circle
    maskSpreadAtMin: 1.0
  }

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    visible: face.status !== Image.Ready
    color: Theme.hover

    Label {
      anchors.centerIn: parent
      text: avatar.user.charAt(0).toUpperCase()
      font.pixelSize: 32
      font.weight: Style.weight.semibold
    }
  }
}
