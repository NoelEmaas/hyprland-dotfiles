import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string text: ""
  property bool selected: false
  property bool live: false
  property bool hasCursor: false

  readonly property bool dotted: live && !selected

  signal clicked()
  signal hovered()

  height: Style.size.control
  radius: Style.radius.chip
  color: selected ? Theme.raised : "transparent"
  border.width: hasCursor ? 1 : 0
  border.color: Theme.accent

  Rectangle {
    anchors.fill: parent
    radius: parent.radius
    color: Theme.tint(0.05)
    visible: mouse.containsMouse && !root.selected
  }

  Row {
    anchors.centerIn: parent
    spacing: Style.space.sm

    Rectangle {
      visible: root.dotted
      width: 5
      height: 5
      radius: 2.5
      anchors.verticalCenter: parent.verticalCenter
      color: Theme.green
    }

    Label {
      width: Math.min(implicitWidth, root.width - 16 - (root.dotted ? 11 : 0))
      text: root.text
      color: root.selected || mouse.containsMouse ? Theme.text : Theme.muted
      font.pixelSize: Style.font.body
      font.weight: Style.weight.medium
    }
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
