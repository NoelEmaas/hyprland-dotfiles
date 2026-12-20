import QtQuick
import qs.core
import qs.ui

Flickable {
  id: root

  property Controller controller: null
  property real maxHeight: 0

  readonly property var store: controller.store
  readonly property bool waiting: store.reposLoading && store.repos.length === 0

  function reveal() {
    const item = rows.itemAt(controller.pickSel)
    if (!item)
      return
    if (item.y < contentY)
      contentY = item.y
    else if (item.y + item.height > contentY + height)
      contentY = item.y + item.height - height
  }

  function scrollToTop() {
    contentY = 0
  }

  visible: controller.picking
  x: controller.side
  width: parent.width - controller.side * 2
  height: visible ? Math.min(box.height, maxHeight) : 0
  contentHeight: box.height
  clip: true
  interactive: contentHeight > height
  boundsBehavior: Flickable.StopAtBounds

  Box {
    id: box
    height: Math.max(root.waiting ? 250 : 52, column.implicitHeight)

    Label {
      visible: root.controller.repoRows.length === 0 && !root.waiting
      anchors.centerIn: parent
      color: Theme.faint
      text: root.controller.query ? "No repository matches “" + root.controller.query + "”" : "No repositories"
    }

    Ghosts {
      visible: root.waiting
      rowHeight: 50
      widths: [0.42, 0.3, 0.5, 0.36, 0.26]
    }

    Runner {
      x: 12
      y: root.contentY
      z: 5
      width: parent.width - 24
      busy: root.store.reposLoading
    }

    Column {
      id: column
      width: parent.width

      Repeater {
        id: rows
        model: root.controller.repoRows

        RepoRow {
          controller: root.controller
          count: root.controller.repoRows.length
        }
      }
    }
  }
}
