import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property string time: ""
  property bool hot: false

  signal dismissed()

  width: Math.max(timeLabel.implicitWidth, 20)
  height: 20

  Label {
    id: timeLabel
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    visible: !root.hot
    text: root.time
    color: Theme.faint
    font.family: Theme.mono
    font.pixelSize: Style.font.small
  }

  Rectangle {
    visible: root.hot
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    width: 20
    height: 20
    radius: Style.radius.chip
    color: mouse.containsMouse ? Theme.raised : Theme.tint(0.06)

    Icon {
      anchors.centerIn: parent
      size: 11
      strokeWidth: 2
      color: mouse.containsMouse ? Theme.text : Theme.muted
      path: Icons.close
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.dismissed()
    }
  }
}
