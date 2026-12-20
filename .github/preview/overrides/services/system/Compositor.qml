pragma Singleton
import QtQuick
import Quickshell
import qs.preview
import "Desk.js" as Desk

Singleton {
  id: root

  readonly property var screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
  readonly property real screenWidth: screen ? screen.width : 1280
  readonly property real screenHeight: screen ? screen.height : 800
  readonly property real screenScale: Stage.pixelRatio
  readonly property var desk: Desk.build(monitor, screenWidth, screenHeight)
  readonly property var monitors: ({ values: [] })
  readonly property var workspaces: ({ values: desk.workspaces })
  readonly property var toplevels: ({ values: desk.toplevels })
  readonly property var focusedMonitor: monitor
  readonly property var activeToplevel: desk.toplevels[0]
  readonly property var activeWindow: activeToplevel.wayland

  signal rawEvent(var event)

  function monitorFor(screen) {
    return monitor
  }

  function dispatch(request) {}
  function refreshMonitors() {}
  function refreshWorkspaces() {}
  function refreshToplevels() {}

  QtObject {
    id: monitor

    readonly property string name: "DP-1"
    readonly property string description: "Demo display"
    readonly property var activeWorkspace: root.desk.workspaces[0]
    readonly property var lastIpcObject: ({ name: "DP-1", x: 0, y: 0, width: root.screenWidth * root.screenScale, height: root.screenHeight * root.screenScale, scale: root.screenScale })
  }
}
