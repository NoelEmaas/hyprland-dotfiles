import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property bool good: false
  property color tone: Theme.green

  function play() {
    animation.restart()
  }

  width: 30
  height: 30

  Rectangle {
    id: pulse
    anchors.centerIn: parent
    width: 30
    height: 30
    radius: 15
    color: "transparent"
    border.width: 1.5
    border.color: root.tone
    opacity: 0
  }

  Rectangle {
    id: disc
    anchors.fill: parent
    radius: 15
    color: Theme.alpha(root.tone, 0.16)
    border.width: 1
    border.color: Theme.alpha(root.tone, 0.4)

    Item {
      id: reveal
      x: 7
      y: 7
      width: 16
      height: 16
      clip: true

      Icon {
        size: 16
        strokeWidth: 2.2
        path: root.good ? Icons.check : Icons.cross
        color: root.tone
      }
    }
  }

  ParallelAnimation {
    id: animation

    NumberAnimation { target: disc; property: "scale"; from: 0.82; to: 1; duration: Style.duration(Style.motion.slower); easing.type: Easing.OutCubic }
    NumberAnimation { target: reveal; property: "width"; from: 0; to: 16; duration: Style.duration(Style.motion.slowest); easing.type: Easing.OutCubic }

    SequentialAnimation {
      PauseAnimation { duration: Style.duration(80) }

      ParallelAnimation {
        NumberAnimation { target: pulse; property: "scale"; from: 1; to: 1.7; duration: Style.duration(560); easing.type: Easing.OutCubic }
        NumberAnimation { target: pulse; property: "opacity"; from: 0.55; to: 0; duration: Style.duration(560); easing.type: Easing.OutCubic }
      }
    }
  }
}
