import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property color hue: Theme.accent
  property string iconPath: ""
  property bool filled: false

  function pulse() {
    arrival.restart()
  }

  function bump() {
    beat.restart()
  }

  width: 34
  height: 34
  radius: Style.radius.tileLarge
  color: Theme.alpha(hue, 0.16)
  border.width: 1
  border.color: Theme.alpha(hue, 0.22)

  Icon {
    anchors.centerIn: parent
    path: root.iconPath
    filled: root.filled
    size: 18
    strokeWidth: 1.9
    color: root.hue
  }

  SequentialAnimation {
    id: beat

    NumberAnimation { target: root; property: "scale"; to: 1.08; duration: Style.duration(70); easing.type: Easing.OutCubic }
    NumberAnimation { target: root; property: "scale"; to: 1; duration: Style.duration(Style.motion.base); easing.type: Easing.OutCubic }
  }

  SequentialAnimation {
    id: arrival

    PropertyAction { target: root; property: "scale"; value: 0.7 }
    PauseAnimation { duration: Style.duration(Style.motion.instant) }
    NumberAnimation { target: root; property: "scale"; to: 1; duration: Style.duration(Style.motion.slower); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
  }
}
