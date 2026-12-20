import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.core

Scope {
  id: root

  readonly property string link: Paths.state + "/theme/background"
  property int generation: 0

  IpcHandler {
    target: "wallpaper"

    function reload(): void {
      root.generation++
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData

      screen: modelData
      anchors { top: true; left: true; right: true; bottom: true }
      exclusionMode: ExclusionMode.Ignore
      color: Theme.wallpaper
      WlrLayershell.namespace: "wallpaper"
      WlrLayershell.layer: WlrLayer.Background
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      WallpaperImage {
        anchors.fill: parent
        source: `file://${root.link}?${root.generation}`
        sourceSize: Qt.size(parent.width * parent.devicePixelRatio, parent.height * parent.devicePixelRatio)
      }
    }
  }
}
