import QtQuick
import qs.core

Item {
  id: root

  property var bar: null
  property real arrived: 0

  readonly property real inset: 12

  height: Style.size.bar
  Component.onCompleted: arrived = 1

  Behavior on arrived {
    NumberAnimation { duration: Style.duration(420); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
  }

  Item {
    anchors.fill: parent
    opacity: root.arrived
    transform: Translate { y: -8 * (1 - root.arrived) }

    Section {
      x: root.inset
      anchors.verticalCenter: parent.verticalCenter
      widgets: Settings.bar.left || []
      bar: root.bar
    }

    Section {
      anchors.centerIn: parent
      widgets: Settings.bar.center || []
      bar: root.bar
    }

    Section {
      anchors.right: parent.right
      anchors.rightMargin: root.inset
      anchors.verticalCenter: parent.verticalCenter
      widgets: Settings.bar.right || []
      bar: root.bar
    }
  }
}
