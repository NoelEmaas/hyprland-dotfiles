import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.core
import qs.ui

Scope {
  id: root

  readonly property string name: "switcher"
  readonly property string screenName: controller.targetScreen ? controller.targetScreen.name : ""

  function open(options) {
    controller.open(Panels.screenFor(options), options && options.delta ? options.delta : 1)
  }

  function close() {
    const unmapNow = controller.opened && !controller.shown
    controller.close()
    Panels.closed(root)
    if (unmapNow)
      unmapSoon.restart()
  }

  Component.onCompleted: Panels.register(name, root)
  Component.onDestruction: Panels.unregister(name, root)

  Controller {
    id: controller
    onOpenRequested: options => Panels.open(root.name, options)
    onCloseRequested: root.close()
    onOpenedChanged: {
      if (opened) {
        unmapSoon.stop()
        window.visible = true
      }
    }
  }

  Timer {
    id: unmapSoon
    interval: 90
    onTriggered: if (!controller.shown) window.visible = false
  }

  GlobalShortcut {
    appid: "shell"
    name: "switcher-next"
    description: "Switch to the next window"
    onPressed: controller.step(1)
  }

  GlobalShortcut {
    appid: "shell"
    name: "switcher-prev"
    description: "Switch to the previous window"
    onPressed: controller.step(-1)
  }

  GlobalShortcut {
    appid: "shell"
    name: "switcher-commit"
    description: "Open the window picked in the switcher"
    onPressed: controller.commit()
    onReleased: controller.commit()
  }

  GlobalShortcut {
    appid: "shell"
    name: "switcher-cancel"
    description: "Close the switcher without switching"
    onPressed: controller.dismiss()
  }

  IpcHandler {
    target: "switcher"

    function next(): void {
      controller.step(1)
    }

    function prev(): void {
      controller.step(-1)
    }

    function commit(): void {
      controller.commit()
    }

    function cancel(): void {
      controller.dismiss()
    }
  }

  OverlayWindow {
    id: window

    screen: controller.targetScreen
    visible: false
    namespace: "panel-switcher"
    focused: controller.opened
    maskItem: view.hitArea

    SwitcherView {
      id: view
      anchors.fill: parent
      controller: controller
      devicePixelRatio: window.devicePixelRatio
      onFaded: unmapSoon.restart()
    }
  }
}
