import QtQuick
import QtQuick.Effects
import qs.core

Item {
  id: root

  property real radius: 10
  property bool ring: true
  property real inset: 3
  property bool hot: false

  readonly property real faceInset: ring ? inset : 0
  readonly property real lift: hot ? 0.015 : 0
  readonly property color faceTop: Theme.light ? Theme.white : Qt.tint(Theme.group, Theme.tint(0.065 + lift))
  readonly property color faceBottom: Theme.light ? Qt.tint(Theme.group, Theme.alpha(Theme.white, 0.82)) : Qt.tint(Theme.group, Theme.tint(0.03 + lift))

  Rectangle {
    visible: root.ring
    anchors.fill: parent
    radius: root.radius
    color: Theme.group
    border.width: 1
    border.color: Theme.tint(Theme.light ? 0.045 : 0.03)
  }

  RectangularShadow {
    anchors.fill: face
    radius: face.radius
    offset: Qt.vector2d(0, 1)
    blur: 5
    color: Theme.shade(Theme.light ? 0.1 : 0.32)
  }

  Rectangle {
    id: face
    anchors.fill: parent
    anchors.margins: root.faceInset
    radius: Math.max(0, root.radius - root.faceInset)
    border.width: 1
    border.color: Theme.tint(Theme.light ? 0.06 : 0.035)
    gradient: Gradient {
      GradientStop { position: 0; color: root.faceTop }
      GradientStop { position: 1; color: root.faceBottom }
    }

    Rectangle {
      x: face.radius
      y: 1
      width: face.width - 2 * face.radius
      height: 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "transparent" }
        GradientStop { position: 0.5; color: Theme.light ? Theme.white : Theme.tint(0.075) }
        GradientStop { position: 1; color: "transparent" }
      }
    }
  }
}
