import QtQuick
import Quickshell.Widgets
import qs.core

Item {
  id: root

  property real progress: 0
  property color color: Theme.accent
  property bool showCap: true
  property bool hot: false
  property bool animate: true
  property real radius: 5
  property color trackColor: Theme.trough

  readonly property real shown: Math.max(0, Math.min(1, progress))

  implicitHeight: 14

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: root.trackColor
    border.width: 1
    border.color: Theme.tint(0.045)

    Rectangle {
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: 1
      height: Math.max(1, Math.round(parent.height * 0.3))
      radius: root.radius
      gradient: Gradient {
        GradientStop { position: 0; color: Theme.shade(0.55) }
        GradientStop { position: 1; color: "transparent" }
      }
    }
  }

  ClippingRectangle {
    id: fill
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    width: root.width * root.shown
    radius: root.radius
    topRightRadius: 0
    bottomRightRadius: 0
    color: Qt.rgba(root.color.r * 0.62, root.color.g * 0.62, root.color.b * 0.62, 1)
    visible: width > 0.5

    Behavior on width {
      enabled: root.animate
      NumberAnimation { duration: Style.duration(Style.motion.medium); easing.type: Easing.OutCubic }
    }

    Repeater {
      model: Math.max(0, Math.ceil((root.width + root.height * 2) / 9) + 1)

      Rectangle {
        required property int index

        x: index * 9 - root.height
        y: -root.height
        width: 5
        height: root.height * 3
        rotation: 35
        antialiasing: true
        color: root.color
      }
    }
  }

  Item {
    visible: root.showCap
    width: 4
    height: root.height + (root.hot ? 10 : 6)
    anchors.verticalCenter: parent.verticalCenter
    x: Math.max(0, Math.min(root.width - width, fill.width - width / 2))

    Behavior on height {
      NumberAnimation { duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
    }

    Rectangle {
      anchors.centerIn: parent
      width: parent.width + 8
      height: parent.height + 6
      radius: width / 2
      color: root.color
      opacity: root.hot ? 0.32 : 0.2

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
      }
    }

    Rectangle {
      anchors.fill: parent
      radius: 2
      color: Qt.lighter(root.color, 1.15)
    }
  }
}
