import QtQuick
import qs.core

Item {
  property alias image: wallpaper

  Image {
    id: wallpaper
    anchors.fill: parent
    source: Paths.wallpaper
    fillMode: Image.PreserveAspectCrop
    sourceSize: Qt.size(width * 2, height * 2)
    cache: false
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0.0; color: Theme.dim(0.62) }
      GradientStop { position: 0.38; color: Theme.dim(0.18) }
      GradientStop { position: 0.55; color: Theme.dim(0.18) }
      GradientStop { position: 1.0; color: Theme.dim(0.75) }
    }
  }
}
