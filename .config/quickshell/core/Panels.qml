pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services.system

Singleton {
  id: root

  property var registry: ({})
  property string currentName: ""
  property var current: null

  function register(name, panel) {
    registry[name] = (registry[name] || []).concat([panel])
  }

  function unregister(name, panel) {
    registry[name] = (registry[name] || []).filter(each => each !== panel)
    if (current === panel)
      closed(panel)
  }

  function focusedScreen() {
    return Compositor.focusedMonitor ? Compositor.focusedMonitor.name : ""
  }

  function screenNamed(name) {
    const screens = Array.from(Quickshell.screens)
    return screens.find(screen => screen.name === name) || screens[0] || null
  }

  function screenFor(options) {
    return screenNamed((options && options.screen) || focusedScreen())
  }

  function pick(name, screen) {
    const panels = registry[name] || []
    const wanted = screen || focusedScreen()
    return panels.find(panel => panel.screenName === wanted) || panels[0] || null
  }

  function open(name, payload) {
    const options = payload || {}
    const panel = pick(name, options.screen)
    if (!panel)
      return false
    if (current && current !== panel)
      current.close()
    current = panel
    currentName = name
    panel.open(options)
    return true
  }

  function close(name) {
    if (current && (!name || currentName === name))
      current.close()
  }

  function closed(panel) {
    if (current !== panel)
      return
    current = null
    currentName = ""
  }

  function isOpen(name, screen) {
    return current !== null && currentName === name && (!screen || current.screenName === screen)
  }

  function toggle(name, payload) {
    const options = payload || {}
    if (isOpen(name, options.screen)) {
      close(name)
      return true
    }
    return open(name, options)
  }

  IpcHandler {
    target: "panel"

    function toggle(name: string): void {
      root.toggle(name)
    }

    function open(name: string): void {
      root.open(name)
    }

    function close(name: string): void {
      root.close(name)
    }
  }
}
