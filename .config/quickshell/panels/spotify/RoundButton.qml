import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string icon: ""
  property bool filled: true
  property real iconSize: 14
  property color fill: "transparent"
  property color ink: Theme.text
  property bool ring: false
  property bool raised: false

  readonly property bool solid: fill.a > 0

  signal clicked()

  Rectangle {
    visible: !(root.raised && !root.solid)
    anchors.fill: parent
    radius: width / 2
    color: root.solid ? (mouse.containsMouse ? Qt.lighter(root.fill, 1.12) : root.fill) : mouse.containsMouse ? Theme.hover : "transparent"
    border.width: root.ring ? 1 : 0
    border.color: Theme.tint(0.09)
  }

  RaisedTile {
    visible: root.raised && !root.solid && mouse.containsMouse
    anchors.fill: parent
    radius: width / 2
    ring: false
    hot: true
  }

  Icon {
    anchors.centerIn: parent
    path: root.icon
    filled: root.filled
    size: root.iconSize
    color: root.ink
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
