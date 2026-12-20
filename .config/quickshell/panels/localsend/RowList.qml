import QtQuick
import qs.core
import qs.ui

Flickable {
  id: root

  property Controller controller: null
  property real maxHeight: 0

  function reveal(index) {
    const item = rows.itemAt(index)
    if (!item)
      return
    const top = item.y + item.rowTop
    const bottom = item.y + item.height
    if (top < contentY + 4)
      contentY = Math.max(0, top - 34)
    else if (bottom > contentY + height - 4)
      contentY = Math.min(contentHeight - height, bottom - height + 8)
  }

  function scrollToTop() {
    contentY = 0
  }

  x: controller.side
  width: parent.width - controller.side * 2
  height: Math.min(column.implicitHeight, maxHeight)
  contentHeight: column.implicitHeight
  clip: true
  interactive: contentHeight > height
  boundsBehavior: Flickable.StopAtBounds

  Column {
    id: column
    width: parent.width
    spacing: root.controller.rowSpacing

    Item {
      visible: root.controller.rows.length === 0
      width: parent.width
      height: visible ? 84 : 0

      Label {
        anchors.centerIn: parent
        color: Theme.faint
        text: root.controller.devicesOpen ? "No devices yet. Open LocalSend on a device on the same Wi‑Fi."
          : "Nothing received yet. Send from LocalSend on another device to " + (root.controller.store.alias || "this PC") + "."
      }
    }

    Repeater {
      id: rows
      model: root.controller.rows

      ListRow {
        controller: root.controller
      }
    }
  }
}
