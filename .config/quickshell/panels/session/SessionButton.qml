import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property var action: ({})
  property bool picked: false
  property bool armed: false

  readonly property color resting: Theme.light ? Theme.muted : Qt.tint(Theme.muted, Theme.tint(0.2))

  signal hovered()
  signal chosen()

  opacity: armed && !picked ? 0.35 : 1

  Behavior on opacity {
    NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.OutCubic }
  }

  Icon {
    anchors.centerIn: parent
    size: 24
    path: root.action.path || ""
    strokeWidth: root.picked && root.armed ? 2 : 1.75
    color: !root.picked ? root.resting : root.armed ? Theme.onColor : root.action.hue
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: root.hovered()
    onClicked: root.chosen()
  }
}
