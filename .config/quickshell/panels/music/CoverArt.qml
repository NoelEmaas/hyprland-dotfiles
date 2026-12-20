import QtQuick
import Quickshell.Widgets
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

ClippingRectangle {
  id: root

  property string source: ""
  property real iconSize: 12
  property real iconStroke: 2.2
  property real iconArtMargin: 0
  property bool placeholder: false

  readonly property bool iconArt: probe.isIcon

  color: "transparent"

  ArtProbe {
    id: probe
    source: root.source
  }

  Rectangle {
    anchors.fill: parent
    visible: !root.iconArt
    gradient: Gradient {
      GradientStop { position: 0; color: Theme.artTop }
      GradientStop { position: 1; color: Theme.artBottom }
    }

    Icon {
      anchors.centerIn: parent
      visible: art.status !== Image.Ready || root.placeholder
      path: Icons.music
      size: root.iconSize
      strokeWidth: root.iconStroke
      color: Theme.artInk
    }
  }

  Image {
    id: art
    anchors.fill: parent
    anchors.margins: root.iconArt ? root.iconArtMargin : 0
    visible: status === Image.Ready && !root.placeholder
    source: root.source
    sourceSize: Qt.size(root.width * 2.2, root.height * 2.2)
    fillMode: root.iconArt ? Image.PreserveAspectFit : Image.PreserveAspectCrop
    asynchronous: true
    onStatusChanged: if (status === Image.Ready) probe.check()
  }
}
