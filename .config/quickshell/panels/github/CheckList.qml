import QtQuick
import qs.core
import "Github.js" as Github

Column {
  id: root

  property Controller controller: null
  property var pr: null
  property int pullIndex: 0
  property bool here: false

  readonly property var rows: Github.checkRows(pr, controller.showAll)

  function rowY(navIndex) {
    for (let i = 0; i < repeater.count; i++) {
      const item = repeater.itemAt(i)
      if (item && item.navIndex === navIndex)
        return y + item.y
    }
    return -1
  }

  width: parent ? parent.width : 0
  topPadding: Style.space.xs
  bottomPadding: Style.space.md

  Repeater {
    id: repeater
    model: root.rows

    Loader {
      id: entry

      required property var modelData

      readonly property int navIndex: modelData.type === "check" ? modelData.nav : -1

      width: root.width
      sourceComponent: modelData.type === "group" ? group : check

      Component {
        id: group

        CheckGroup {
          label: entry.modelData.label
          folded: entry.modelData.folded
        }
      }

      Component {
        id: check

        CheckRow {
          controller: root.controller
          check: entry.modelData.check
          navIndex: entry.modelData.nav
          pullIndex: root.pullIndex
          first: entry.modelData.first
          selected: root.here && root.controller.checkSel === entry.modelData.nav && root.controller.sel === root.pullIndex
        }
      }
    }
  }
}
