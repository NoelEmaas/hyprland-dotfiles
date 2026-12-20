import QtQuick
import Quickshell.Io
import qs.core
import qs.ui

SheetPanel {
  id: root

  name: "launcher"
  contentWidth: 752
  contentHeight: view.implicitHeight
  controller: Controller {}

  IpcHandler {
    target: "launcher"

    function toggle(scope: string): void {
      Panels.toggle(root.name, { scope })
    }

    function open(scope: string): void {
      Panels.open(root.name, { scope })
    }
  }

  LauncherView {
    id: view
    controller: root.controller
  }
}
