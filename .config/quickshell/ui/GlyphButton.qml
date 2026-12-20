import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string iconPath: ""
  property real iconSize: 15
  property bool hasCursor: false
  property color iconColor: Theme.text

  readonly property alias containsMouse: mouse.containsMouse

  signal clicked()
  signal hovered()

  implicitWidth: 30
  implicitHeight: 30
  radius: 7
  color: Theme.raised
  border.width: hasCursor ? 1 : 0
  border.color: Theme.accent
  opacity: enabled ? 1 : 0.4

  Rectangle {
    anchors.fill: parent
    radius: parent.radius
    color: Theme.tint(0.06)
    visible: mouse.containsMouse
  }

  Icon {
    anchors.centerIn: parent
    path: root.iconPath
    size: root.iconSize
    strokeWidth: 1.75
    color: root.iconColor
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
