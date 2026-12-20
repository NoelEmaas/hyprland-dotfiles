import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string iconPath: ""
  property bool stroke: false
  property bool mirrored: false
  property bool available: true
  property bool active: false
  property string badge: ""

  signal activated()

  width: 40
  height: 40
  opacity: available ? 1 : 0.35

  Rectangle {
    anchors.fill: parent
    radius: 20
    color: root.active ? Theme.alpha(Theme.accent, 0.16) : mouse.containsMouse && root.available ? Theme.tint(0.07) : "transparent"
    scale: mouse.pressed ? 0.92 : 1

    Behavior on scale {
      NumberAnimation { duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
    }
  }

  Icon {
    anchors.centerIn: parent
    path: root.iconPath
    filled: !root.stroke
    size: root.stroke ? 17 : 18
    strokeWidth: 1.9
    color: root.active ? Theme.accent : mouse.containsMouse && root.available ? Theme.text : Theme.muted
    transform: Scale { origin.x: 9; xScale: root.mirrored ? -1 : 1 }
  }

  Label {
    visible: root.badge !== ""
    x: 25
    y: 6
    text: root.badge
    color: Theme.accent
    font.pixelSize: 8
    font.weight: Style.weight.bold
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    enabled: root.available
    cursorShape: Qt.PointingHandCursor
    onClicked: root.activated()
  }
}
