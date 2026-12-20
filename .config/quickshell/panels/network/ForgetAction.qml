import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property bool locked: false
  property bool forgettable: false
  property bool focused: false
  property bool enabledNow: true

  readonly property alias containsMouse: mouse.containsMouse
  readonly property bool armed: forgettable && (!locked || focused || mouse.containsMouse)

  signal forgot()
  signal hovered()

  visible: locked || forgettable
  width: 22
  height: 22

  Rectangle {
    anchors.fill: parent
    radius: Style.radius.chip
    visible: root.focused || (root.armed && mouse.containsMouse)
    color: Theme.alpha(Theme.red, 0.16)
    border.width: root.focused ? 1 : 0
    border.color: Theme.red
  }

  Icon {
    anchors.centerIn: parent
    path: root.armed ? Icons.close : Icons.lock
    size: 14
    strokeWidth: 1.75
    color: root.armed ? Theme.red : Theme.muted
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    enabled: root.forgettable && root.enabledNow
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onContainsMouseChanged: if (containsMouse) root.hovered()
    onClicked: root.forgot()
  }
}
