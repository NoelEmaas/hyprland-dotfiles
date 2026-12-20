import QtQuick
import qs.core

Rectangle {
  id: root

  property bool hot: false
  property real strength: 0.5

  anchors.fill: parent
  radius: parent.radius
  color: Theme.tint(0.10)
  opacity: hot ? 0.65 * strength : 0
  visible: opacity > 0.01

  Behavior on opacity {
    NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
  }

  Rectangle {
    x: Math.max(7, root.radius - 2)
    width: parent.width - x * 2
    height: 1
    color: Theme.tint(0.07)
  }
}
