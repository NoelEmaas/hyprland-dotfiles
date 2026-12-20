import QtQuick
import qs.core
import qs.ui

Item {
  height: 5

  Rectangle {
    anchors.centerIn: parent
    width: parent.width + 10
    height: parent.height + 8
    radius: height / 2
    color: Theme.accent
    opacity: 0.22
  }

  Stripes {
    anchors.fill: parent
    radius: 2.5
    progress: 1
    showCap: false
    animate: false
  }
}
