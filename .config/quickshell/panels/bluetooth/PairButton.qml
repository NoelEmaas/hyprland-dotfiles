import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string text: ""
  property bool hasCursor: false

  signal clicked()
  signal hovered()

  width: label.implicitWidth + 20
  height: Style.size.control
  radius: 7
  color: mouse.containsMouse ? Theme.tint(0.1) : Theme.raised
  border.width: hasCursor ? 1 : 0
  border.color: Theme.accent

  Label {
    id: label
    anchors.centerIn: parent
    text: root.text
    font.pixelSize: Style.font.body
    font.weight: Style.weight.medium
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onContainsMouseChanged: if (containsMouse) root.hovered()
    onClicked: root.clicked()
  }
}
