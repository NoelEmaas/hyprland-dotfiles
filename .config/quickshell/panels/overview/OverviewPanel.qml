import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

Scope {
  id: root

  readonly property string name: "overview"
  readonly property string screenName: controller.targetScreen ? controller.targetScreen.name : ""

  function open(options) {
    const wanted = (options && options.screen) || Panels.focusedScreen()
    unmapSoon.stop()
    controller.open(wanted, Panels.screenNamed(wanted))
    window.visible = true
    Qt.callLater(view.focusKeys)
  }

  function close() {
    controller.close()
  }

  Component.onCompleted: Panels.register(name, root)
  Component.onDestruction: Panels.unregister(name, root)

  Controller {
    id: controller
    onFaded: unmapSoon.restart()
    onOpenedChanged: if (!opened) Panels.closed(root)
  }

  Timer {
    id: unmapSoon
    interval: 90
    onTriggered: if (!controller.opened) window.visible = false
  }

  PanelWindow {
    id: window

    screen: controller.targetScreen
    visible: false
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.top: Style.size.bar
    WlrLayershell.namespace: "panel-overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: controller.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    OverviewView {
      id: view
      anchors.fill: parent
      controller: controller
      devicePixelRatio: window.devicePixelRatio
      live: window.visible
    }
  }
}
