import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  signal clicked()

  width: 26
  height: 26
  radius: 13
  color: mouse.containsMouse ? Theme.red : Theme.raised
  border.width: 1
  border.color: Theme.tint(0.16)

  Icon {
    anchors.centerIn: parent
    path: "M7 7l10 10M17 7L7 17"
    size: 11
    strokeWidth: 2.6
    color: mouse.containsMouse ? Theme.onColor : Theme.text
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
