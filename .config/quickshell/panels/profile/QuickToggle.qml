import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string iconPath: ""
  property bool lit: false

  readonly property bool hot: mouse.containsMouse

  signal flipped()

  height: Style.size.row
  radius: 10
  color: lit ? Theme.alpha(Theme.accent, 0.16) : Theme.tint(0.035)

  Behavior on color {
    ColorAnimation { duration: Style.duration(Style.motion.fast) }
  }

  RaisedTile {
    visible: opacity > 0
    anchors.fill: parent
    radius: root.radius
    ring: false
    opacity: root.hot && !root.lit ? 1 : 0

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
    }
  }

  Icon {
    anchors.centerIn: parent
    path: root.iconPath
    size: 17
    strokeWidth: 1.8
    color: root.lit ? Theme.accent : root.hot ? Theme.text : Theme.muted
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.flipped()
  }
}
