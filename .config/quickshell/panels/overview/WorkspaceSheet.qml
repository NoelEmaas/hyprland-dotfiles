import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property Item wallpaper: null
  property real devicePixelRatio: 1
  property bool live: true

  function workspaceAt(point) {
    for (let index = 0; index < tiles.count; index++) {
      const tile = tiles.itemAt(index)
      const corner = tile ? tile.mapToItem(root, 0, 0) : null
      if (corner && point.x >= corner.x - 8 && point.x <= corner.x + tile.width + 8 && point.y >= corner.y - 8 && point.y <= corner.y + controller.tileHeight + 8)
        return tile.workspaceId
    }
    return -1
  }

  width: controller.sheetWidth
  height: controller.sheetHeight
  opacity: Math.min(1, controller.shown * 1.4)
  transform: Translate { y: -18 * (1 - root.controller.shown) }

  SheetShape {
    bodyWidth: root.width
    bodyHeight: root.height
    devicePixelRatio: root.devicePixelRatio
  }

  MouseArea {
    anchors.fill: parent
  }

  SectionTitle {
    anchors.horizontalCenter: parent.horizontalCenter
    y: 10
    title: "Workspaces"
  }

  Row {
    x: root.controller.sheetPadding
    y: root.controller.tileTop
    spacing: root.controller.tileGap

    Repeater {
      id: tiles
      model: root.controller.workspaceIds

      WorkspaceTile {
        controller: root.controller
        wallpaper: root.wallpaper
        live: root.live
      }
    }
  }
}
