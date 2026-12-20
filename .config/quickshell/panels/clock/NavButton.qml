import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string iconPath: ""
  property string tipText: ""

  signal clicked()

  width: 36
  height: 36
  radius: 18
  color: mouse.containsMouse ? Theme.hover : "transparent"
  border.width: 1
  border.color: Theme.tint(mouse.containsMouse ? 0.12 : 0.08)

  Behavior on color {
    ColorAnimation { duration: Style.duration(Style.motion.fast) }
  }

  Icon {
    anchors.centerIn: parent
    size: 16
    strokeWidth: 1.75
    color: mouse.containsMouse ? Theme.text : Theme.muted
    path: root.iconPath
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }

  Tip {
    text: root.tipText
    shown: mouse.containsMouse
  }
}
