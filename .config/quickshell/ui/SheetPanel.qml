import QtQuick
import Quickshell
import qs.core

Scope {
  id: root

  required property string name
  required property Item controller
  property real contentWidth: 680
  property real contentHeight: 0
  default property alias content: sheet.content

  readonly property string screenName: ""
  readonly property real sheetHeight: sheet.height

  function open(options) {
    controller.open(options)
  }

  function close() {
    controller.close()
    Panels.closed(root)
  }

  Component.onCompleted: Panels.register(name, root)
  Component.onDestruction: Panels.unregister(name, root)

  Connections {
    target: root.controller

    function onCloseRequested() {
      root.close()
    }
  }

  Sheet {
    id: sheet
    name: root.name
    open: root.controller.opened
    contentWidth: root.contentWidth
    contentHeight: root.contentHeight
    onOutsideClicked: root.controller.dismiss()
  }
}
