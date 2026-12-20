import QtQuick
import qs.core

Item {
  id: root

  property Controller controller: null
  property real devicePixelRatio: 1
  property bool live: true

  function focusKeys() {
    keys.forceActiveFocus()
  }

  enabled: controller.opened

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Backdrop {
    id: backdrop
    anchors.fill: parent
    opacity: root.controller.shown
    wallpaper: root.controller.wallpaper
    screenWidth: root.controller.screenWidth
    screenHeight: root.controller.screenHeight
    devicePixelRatio: root.devicePixelRatio
    onClicked: root.controller.close()
  }

  WorkspaceSheet {
    id: sheet
    x: Math.round((root.width - width) / 2)
    controller: root.controller
    wallpaper: backdrop.wallpaperItem
    devicePixelRatio: root.devicePixelRatio
    live: root.live
  }

  Stage {
    x: 96
    y: root.controller.sheetHeight + 40
    width: root.width - 192
    height: root.height - y - 104
    controller: root.controller
    live: root.live
    onDragged: (x, y) => root.controller.dragTo(x, y, sheet.workspaceAt(sheet.mapFromItem(root, x, y)))
    sceneItem: root
  }

  DragGhost {
    controller: root.controller
    live: root.live
  }

  HintPill {
    anchors.horizontalCenter: parent.horizontalCenter
    y: root.height - 30 - height
    opacity: root.controller.shown
    transform: Translate { y: 10 * (1 - root.controller.shown) }
  }
}
