import QtQuick
import Quickshell
import qs.core
import qs.ui

Scope {
  id: root

  readonly property string name: "session"
  readonly property string screenName: controller.targetScreen ? controller.targetScreen.name : ""

  function open(options) {
    controller.open(Panels.screenFor(options))
  }

  function close() {
    controller.close()
    Panels.closed(root)
  }

  Component.onCompleted: Panels.register(name, root)
  Component.onDestruction: Panels.unregister(name, root)

  Controller {
    id: controller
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
    onTriggered: if (!controller.opened) window.visible = false
  }

  OverlayWindow {
    id: window

    screen: controller.targetScreen
    visible: false
    namespace: "panel-session"
    focused: controller.opened

    SessionView {
      anchors.fill: parent
      controller: controller
      devicePixelRatio: window.devicePixelRatio
      onFaded: unmapSoon.restart()
    }
  }
}
