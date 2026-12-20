import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property bool ready: false
  property bool pulsing: false

  readonly property color tone: ready ? Theme.green : Theme.yellow

  height: Style.size.badge
  width: content.implicitWidth + 18
  radius: 12
  color: Theme.alpha(tone, 0.14)

  Row {
    id: content
    anchors.centerIn: parent
    spacing: Style.space.sm

    Rectangle {
      id: dot
      anchors.verticalCenter: parent.verticalCenter
      width: 6
      height: 6
      radius: 3
      color: root.tone

      SequentialAnimation on opacity {
        running: root.pulsing && Settings.animations
        loops: Animation.Infinite
        onStopped: dot.opacity = 1

        NumberAnimation { to: 0.3; duration: Style.duration(700); easing.type: Easing.OutCubic }
        NumberAnimation { to: 1; duration: Style.duration(700); easing.type: Easing.OutCubic }
      }
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.ready ? "Ready" : "Searching"
      font.pixelSize: Style.font.body
      font.weight: Style.weight.semibold
      color: root.tone
    }
  }
}
