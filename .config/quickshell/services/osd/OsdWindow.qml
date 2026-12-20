import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core
import qs.services.system

Scope {
  id: root

  readonly property var targetScreen: {
    const focused = Compositor.focusedMonitor
    return Quickshell.screens.find(each => focused && each.name === focused.name) || Quickshell.screens[0] || null
  }

  Connections {
    target: Osd

    function onArrived() {
      card.pulse()
    }

    function onChanged() {
      card.bump()
    }
  }

  PanelWindow {
    screen: root.targetScreen
    visible: Osd.open || card.opacity > 0
    color: "transparent"
    anchors.bottom: true
    margins.bottom: 48 + Style.space.edge * 2 - 24
    implicitWidth: 420 + 96
    implicitHeight: card.height + 72
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    OsdCard {
      id: card
      anchors.horizontalCenter: parent.horizontalCenter
      y: 24 + (Osd.open ? 0 : 18)
      opacity: Osd.open ? 1 : 0
      scale: Osd.open ? 1 : 0.96
      key: Osd.key
      hasProgress: Osd.hasProgress
      level: Osd.level
      message: Osd.text
      animate: Osd.open

      Behavior on y {
        NumberAnimation {
          duration: Style.duration(Osd.open ? 260 : 160)
          easing.type: Osd.open ? Easing.Bezier : Easing.InCubic
          easing.bezierCurve: Style.easeOut
        }
      }

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(Osd.open ? 180 : 150); easing.type: Easing.OutCubic }
      }

      Behavior on scale {
        NumberAnimation { duration: Style.duration(Osd.open ? 240 : 150); easing.type: Easing.OutCubic }
      }
    }
  }

  IpcHandler {
    target: "osd"

    function show(kind: string, value: real): void {
      Osd.show(kind, value)
    }

    function message(kind: string, text: string): void {
      Osd.message(kind, text, 0)
    }

    function close(): void {
      Osd.close()
    }

    function state(): string {
      return Osd.snapshot()
    }
  }
}
