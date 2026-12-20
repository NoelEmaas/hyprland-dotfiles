import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string iconPath: ""
  property bool armed: false
  property color hue: Theme.text

  readonly property LockGlass glass: LockGlass {}

  signal activated()

  width: 40
  height: 40
  radius: 20
  color: armed ? Theme.alpha(hue, 0.18) : area.containsMouse ? Theme.tint(0.1) : glass.frosted(0.5)
  border.width: 1
  border.color: armed ? Theme.alpha(hue, 0.6) : Theme.tint(0.08)

  Behavior on color {
    ColorAnimation { duration: Style.duration(Style.motion.fast) }
  }

  Icon {
    anchors.centerIn: parent
    path: root.iconPath
    size: 17
    strokeWidth: 1.75
    color: root.armed ? root.hue : root.glass.textAt(0.85)
  }

  MouseArea {
    id: area
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.activated()
  }
}
