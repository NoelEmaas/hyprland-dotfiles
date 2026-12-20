import QtQuick
import qs.core
import qs.ui
import "Github.js" as Github

Flickable {
  id: root

  property Controller controller: null
  property real maxHeight: 0

  readonly property var store: controller.store
  readonly property bool failed: store.error !== "" && controller.repo === null

  function reveal() {
    const item = rows.itemAt(controller.sel)
    if (!item)
      return
    let top = item.y
    let bottom = item.y + controller.rowHeight
    const checkY = controller.checkSel >= 0 ? item.checkY(controller.checkSel) : -1
    if (checkY >= 0) {
      top = item.y + checkY - 40
      bottom = item.y + checkY + 70
    } else if (controller.openN === item.pr.n)
      bottom = item.y + Math.min(item.height, height - 20)
    if (top < contentY)
      contentY = Math.max(0, top)
    else if (bottom > contentY + height)
      contentY = Math.min(Math.max(0, contentHeight - height), bottom - height)
  }

  function scrollToTop() {
    contentY = 0
  }

  visible: !controller.picking
  x: controller.side
  width: parent.width - controller.side * 2
  height: visible ? Math.min(box.height, maxHeight) : 0
  contentHeight: box.height
  clip: true
  interactive: contentHeight > height
  boundsBehavior: Flickable.StopAtBounds

  Box {
    id: box
    height: Math.max(root.store.waiting ? 216 : 64, column.implicitHeight)

    Label {
      visible: root.controller.pulls.length === 0 && !root.store.waiting
      anchors.centerIn: parent
      width: Math.min(implicitWidth, parent.width - 40)
      color: root.failed ? Theme.red : Theme.faint
      text: root.controller.repo === null ? root.store.error : Github.emptyText(root.controller.tab, root.store.name)
    }

    Ghosts {
      visible: root.store.waiting
      widths: [0.55, 0.4, 0.62, 0.34]
    }

    Runner {
      x: 12
      y: root.contentY
      z: 5
      width: parent.width - 24
      busy: root.store.loading
    }

    Column {
      id: column
      width: parent.width

      Repeater {
        id: rows
        model: root.controller.pulls

        PullRow {
          controller: root.controller
          count: root.controller.pulls.length
        }
      }
    }
  }
}
