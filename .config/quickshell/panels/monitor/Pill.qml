import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  property bool active: false
  property bool hasCursor: false
  property bool brightWhenHot: false
  property real radius: 7

  readonly property bool hot: mouse.containsMouse || hasCursor

  signal clicked()
  signal hovered()

  Rectangle {
    visible: root.active
    y: 1
    width: parent.width
    height: parent.height
    radius: root.radius
    color: Theme.shade(0.35)
  }

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: root.active ? Theme.raised : "transparent"
  }

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: Theme.tint(0.04)
    border.width: root.hasCursor ? 1 : 0
    border.color: Theme.tint(0.10)
    visible: root.hot
  }

  implicitWidth: caption.implicitWidth + 20

  Label {
    id: caption
    anchors.centerIn: parent
    width: Math.min(implicitWidth, parent.width - 4)
    horizontalAlignment: Text.AlignHCenter
    text: root.label
    color: root.active || (root.brightWhenHot && root.hot) ? Theme.text : Theme.muted
    font.pixelSize: Style.font.body
    font.weight: Style.weight.medium
    font.features: { "tnum": 1 }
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
