import QtQuick
import qs.core
import qs.ui
import "Spotify.js" as Spotify

Flickable {
  id: root

  property Controller controller: null

  readonly property int listMax: 470
  readonly property var blocks: controller.model.blocks

  function ensureVisible(index) {
    const at = Spotify.blockIndexOf(blocks, index)
    const block = at >= 0 ? repeater.itemAt(at) : null
    if (!block)
      return
    const top = block.y + content.y
    const bottom = top + block.height
    if (top < contentY + 8)
      contentY = Math.max(0, top - (at > 0 && blocks[at - 1].type === "head" ? 30 : 8))
    else if (bottom > contentY + height - 8)
      contentY = Math.min(contentHeight - height, bottom - height + 14)
  }

  visible: controller.store.ready
  x: controller.side
  width: parent.width - controller.side * 2
  height: visible ? Math.min(contentHeight, listMax) : 0
  contentHeight: content.implicitHeight + 28
  clip: true
  interactive: contentHeight > height
  boundsBehavior: Flickable.StopAtBounds

  Behavior on height {
    NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
  }

  Column {
    id: content
    y: 14
    width: parent.width
    opacity: root.controller.stale ? 0.4 : 1
    enabled: !root.controller.stale

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.OutCubic }
    }

    Repeater {
      id: repeater
      model: root.blocks

      Block {
        controller: root.controller
      }
    }
  }
}
