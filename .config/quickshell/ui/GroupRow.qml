import QtQuick
import qs.core

Item {
  id: root

  property bool first: true
  property bool last: true
  property bool active: false
  property bool hasCursor: false
  property real dividerInset: 0

  Rectangle {
    id: surface
    anchors.fill: parent
    color: Theme.group
    topLeftRadius: root.first ? Style.radius.group : 0
    topRightRadius: topLeftRadius
    bottomLeftRadius: root.last ? Style.radius.group : 0
    bottomRightRadius: bottomLeftRadius

    Rectangle {
      anchors.fill: parent
      visible: root.active
      color: Theme.soft
      topLeftRadius: surface.topLeftRadius
      topRightRadius: surface.topRightRadius
      bottomLeftRadius: surface.bottomLeftRadius
      bottomRightRadius: surface.bottomRightRadius
    }

    Rectangle {
      anchors.fill: parent
      color: Theme.tint(0.04)
      opacity: root.hasCursor ? 1 : 0
      topLeftRadius: surface.topLeftRadius
      topRightRadius: surface.topRightRadius
      bottomLeftRadius: surface.bottomLeftRadius
      bottomRightRadius: surface.bottomRightRadius

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
      }
    }
  }

  Rectangle {
    visible: !root.first
    x: root.dividerInset
    width: parent.width - x
    height: 1
    color: Theme.divider
  }
}
