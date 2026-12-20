import QtQuick
import qs.core

Item {
  id: root

  property bool checked: false
  property bool busy: false
  property bool hasCursor: false

  readonly property alias containsMouse: mouse.containsMouse

  signal toggled()
  signal hovered(bool isHovered)

  implicitWidth: 38
  implicitHeight: 22

  Rectangle {
    anchors.fill: parent
    anchors.margins: -3
    radius: height / 2
    color: "transparent"
    border.width: 1.5
    border.color: Theme.accent
    opacity: root.hasCursor ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
    }
  }

  Rectangle {
    id: track
    anchors.fill: parent
    radius: height / 2
    color: root.checked ? Theme.accent : Theme.track
    opacity: root.busy ? 0.6 : 1

    Behavior on color {
      ColorAnimation { duration: Style.duration(Style.motion.fast) }
    }

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
    }

    Rectangle {
      x: knob.x
      y: knob.y + 1
      width: knob.width
      height: knob.height
      radius: knob.radius
      color: Theme.shade(0.3)
    }

    Rectangle {
      id: knob
      x: root.checked ? track.width - width - 2 : 2
      y: 2
      width: track.height - 4
      height: width
      radius: width / 2
      color: Theme.onAccent

      Behavior on x {
        NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    anchors.margins: -3
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onContainsMouseChanged: root.hovered(containsMouse)
    onClicked: if (!root.busy) root.toggled()
  }
}
