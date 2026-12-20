import QtQuick
import Quickshell
import qs.core
import qs.services.system

Item {
  id: root

  property int revision: 0

  readonly property var screenNames: Quickshell.screens.map(screen => String(screen.name))
  readonly property string focusedScreen: {
    const name = Compositor.focusedMonitor ? Compositor.focusedMonitor.name : ""
    return screenNames.includes(name) ? name : screenNames[0] || ""
  }

  signal urgent(string address)

  function screenFor(name) {
    return Quickshell.screens.find(screen => String(screen.name) === name) || null
  }

  function monitorFor(name) {
    const screen = screenFor(name)
    return screen ? Compositor.monitorFor(screen) : null
  }

  function barHidden(name) {
    const monitor = monitorFor(name)
    return !!(monitor && monitor.activeWorkspace && monitor.activeWorkspace.hasFullscreen)
  }

  function topInset(name) {
    revision
    return (barHidden(name) ? 0 : Style.size.bar) + Style.space.edge * 2
  }

  function hasRealFullscreen(toplevels) {
    return toplevels.some(toplevel => (Number((toplevel.lastIpcObject || {}).fullscreen) & 2) !== 0)
  }

  function fullscreenOn(name) {
    revision
    const monitor = monitorFor(name)
    if (!monitor)
      return false
    const special = monitor.lastIpcObject ? monitor.lastIpcObject.specialWorkspace : null
    const specialName = special && special.name ? String(special.name) : ""
    if (specialName) {
      const all = Compositor.toplevels ? Compositor.toplevels.values : []
      return hasRealFullscreen(all.filter(toplevel => toplevel && toplevel.workspace && toplevel.workspace.name === specialName))
    }
    const workspace = monitor.activeWorkspace
    if (!workspace || !workspace.hasFullscreen)
      return false
    return hasRealFullscreen(workspace.toplevels ? workspace.toplevels.values : [])
  }

  Connections {
    target: Compositor

    function onRawEvent(event) {
      if (event.name === "urgent") {
        root.urgent(String(event.data || ""))
        return
      }
      const watched = ["fullscreen", "openwindow", "closewindow", "movewindowv2", "activewindowv2", "workspacev2",
        "focusedmonv2", "changefloatingmode", "activespecial", "activespecialv2"]
      if (watched.includes(event.name))
        refresh.restart()
    }
  }

  Timer {
    id: refresh
    interval: 100
    onTriggered: {
      Compositor.refreshMonitors()
      Compositor.refreshWorkspaces()
      Compositor.refreshToplevels()
      settle.restart()
    }
  }

  Timer {
    id: settle
    interval: 250
    onTriggered: root.revision++
  }
}
