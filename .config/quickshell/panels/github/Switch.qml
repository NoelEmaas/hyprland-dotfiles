import QtQuick
import qs.core

Rectangle {
  id: root

  property bool on: false

  signal toggled()

  width: 30
  height: 18
  radius: 9
  color: on ? Theme.accent : Theme.tint(0.14)

  Rectangle {
    y: 2
    x: root.on ? root.width - width - 2 : 2
    width: 14
    height: 14
    radius: 7
    color: root.on ? Theme.onAccent : Theme.muted

    Behavior on x {
      NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
    }
  }

  MouseArea {
    anchors.fill: parent
    anchors.margins: -6
    cursorShape: Qt.PointingHandCursor
    onClicked: root.toggled()
  }
}
