import QtQuick
import qs.core

Rectangle {
  id: root

  signal clicked()

  width: caption.implicitWidth + 14
  height: 22
  radius: 5
  color: mouse.containsMouse ? Theme.hover : Theme.group
  border.width: 1
  border.color: Theme.tint(0.06)

  Text {
    id: caption
    anchors.centerIn: parent
    text: "Esc"
    color: Theme.muted
    font.family: Theme.mono
    font.pixelSize: Style.font.small
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
