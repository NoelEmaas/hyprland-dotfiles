import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core
import qs.services.system
import "Peek.js" as Peek

PanelWindow {
  id: root

  property var monitor: null
  property int workspaceId: -1
  property bool opened: false
  property real anchorX: 0
  property real reachX: 400
  property real shown: 0
  property string wallpaper: ""

  readonly property var monitorInfo: monitor && monitor.lastIpcObject ? monitor.lastIpcObject : ({})
  readonly property var origin: ({ x: Number(monitorInfo.x) || 0, y: Number(monitorInfo.y) || 0 })
  readonly property var screenSize: ({ width: screen ? screen.width : 1920, height: screen ? screen.height : 1200 })
  readonly property var windows: Peek.windowsOn(Compositor.toplevels.values, workspaceId, origin, screenSize)

  visible: false
  color: "transparent"
  WlrLayershell.namespace: "workspace-peek"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore
  anchors { top: true; left: true }
  margins.top: Style.size.bar
  implicitWidth: Math.ceil(Math.max(reachX + card.width / 2, card.width))
  implicitHeight: card.height
  mask: Region {}

  onOpenedChanged: {
    fade.stop()
    if (opened) {
      unmap.stop()
      Compositor.refreshToplevels()
      wallpaperLink.running = true
      visible = true
      fade.to = 1
      fade.duration = Style.duration(Style.motion.slow)
    } else {
      fade.to = 0
      fade.duration = Style.duration(Style.motion.fast)
    }
    fade.start()
  }
  onWorkspaceIdChanged: if (opened) Compositor.refreshToplevels()

  NumberAnimation {
    id: fade
    target: root
    property: "shown"
    easing.type: Easing.OutCubic
    onFinished: if (!root.opened) unmap.restart()
  }

  Timer {
    id: unmap
    interval: 90
    onTriggered: if (!root.opened && root.shown === 0) root.visible = false
  }

  Process {
    id: wallpaperLink
    command: ["readlink", "-e", Paths.stateOf("theme") + "/background"]
    stdout: StdioCollector {
      onStreamFinished: {
        const path = text.trim()
        if (path.startsWith("/"))
          root.wallpaper = "file://" + path.split("/").map(encodeURIComponent).join("/")
      }
    }
  }

  PeekCard {
    id: card
    x: Math.max(0, Math.round(root.anchorX - width / 2))
    opacity: root.shown
    transform: Translate { y: -12 * (1 - root.shown) }
    workspaceId: root.workspaceId
    windows: root.windows
    wallpaper: root.wallpaper
    screenWidth: root.screenSize.width
    screenHeight: root.screenSize.height
    devicePixelRatio: root.devicePixelRatio
    live: root.visible

    Behavior on x {
      enabled: root.opened && root.shown > 0.9
      NumberAnimation { duration: Style.duration(Style.motion.medium); easing.type: Easing.OutCubic }
    }
  }
}
