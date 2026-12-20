pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland as Hypr
import Quickshell.Wayland

Singleton {
  id: root

  readonly property var monitors: Hypr.Hyprland.monitors
  readonly property var workspaces: Hypr.Hyprland.workspaces
  readonly property var toplevels: Hypr.Hyprland.toplevels
  readonly property var focusedMonitor: Hypr.Hyprland.focusedMonitor
  readonly property var activeToplevel: Hypr.Hyprland.activeToplevel
  readonly property var activeWindow: ToplevelManager.activeToplevel

  signal rawEvent(var event)

  function monitorFor(screen) {
    return Hypr.Hyprland.monitorFor(screen)
  }

  function dispatch(request) {
    Hypr.Hyprland.dispatch(request)
  }

  function refreshMonitors() {
    Hypr.Hyprland.refreshMonitors()
  }

  function refreshWorkspaces() {
    Hypr.Hyprland.refreshWorkspaces()
  }

  function refreshToplevels() {
    Hypr.Hyprland.refreshToplevels()
  }

  Connections {
    target: Hypr.Hyprland

    function onRawEvent(event) {
      root.rawEvent(event)
    }
  }
}
