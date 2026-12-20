import QtQuick
import Quickshell
import qs.core
import qs.services.notifications
import "../../ui/Solid.js" as Solid
import qs.panels.bell
import ".."

BarButton {
  id: root

  readonly property bool silenced: Notifications.doNotDisturb
  readonly property int unread: Notifications.unreadCount
  property int lastUnread: 0

  iconBody: silenced ? Solid.bellOff(Theme.muted) : Solid.bell(Theme.magenta, unread > 0, Theme.accent)
  iconSize: 16
  iconColor: silenced ? Theme.muted : Theme.text
  tooltipText: silenced ? "Do Not Disturb" : unread > 0 ? `${unread} new` : "Notifications on"
  panel: panel
  onPressed: button => {
    if (button === Qt.RightButton)
      Notifications.toggleDoNotDisturb()
  }
  Component.onCompleted: lastUnread = unread
  onUnreadChanged: {
    if (unread > lastUnread && !silenced)
      ring.restart()
    lastUnread = unread
  }

  SequentialAnimation {
    id: ring
    NumberAnimation { target: root; property: "iconRotation"; to: 16; duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
    NumberAnimation { target: root; property: "iconRotation"; to: -13; duration: Style.duration(130); easing.type: Easing.OutCubic }
    NumberAnimation { target: root; property: "iconRotation"; to: 8; duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
    NumberAnimation { target: root; property: "iconRotation"; to: -4; duration: Style.duration(110); easing.type: Easing.OutCubic }
    NumberAnimation { target: root; property: "iconRotation"; to: 0; duration: Style.duration(Style.motion.fast); easing.type: Easing.OutCubic }
  }

  Rectangle {
    visible: !root.silenced && root.unread > 0
    x: root.tileWidth / 2 + 1
    y: root.height / 2 - 11
    width: 10
    height: 10
    radius: 5
    color: Theme.accent
    border.width: 2
    border.color: Theme.background
    scale: root.pressScale
  }

  BellPanel {
    id: panel
    screen: root.QsWindow.window ? root.QsWindow.window.screen : null
    anchorItem: root
  }
}
