import QtQuick

Item {
  id: root

  required property DropPanel panel
  required property QtObject controller
  required property Item view
  property real maxHeight: Infinity

  implicitHeight: Math.min(view.implicitHeight, maxHeight)

  Connections {
    target: root.panel

    function onAboutToOpen(options) {
      root.controller.open(options)
      Qt.callLater(root.view.focusKeys)
    }

    function onDismissed() {
      root.controller.close()
    }
  }

  Connections {
    target: root.controller

    function onCloseRequested() {
      root.panel.close()
    }
  }
}
