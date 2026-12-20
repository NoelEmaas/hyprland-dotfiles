import QtQuick
import qs.core
import qs.ui
import "Github.js" as Github

Row {
  id: root

  property var pr: null

  width: parent ? parent.width : 0

  Repeater {
    model: Github.stripCells(root.pr)

    Item {
      id: cell

      required property var modelData
      required property int index

      width: root.width / 3
      height: 54

      Rectangle {
        visible: cell.index > 0
        width: 1
        height: parent.height
        color: Theme.edge
      }

      Row {
        x: 14
        y: 12
        spacing: Style.space.md

        Label {
          text: cell.modelData.label
          font.pixelSize: Style.font.body
          font.weight: Style.weight.semibold
        }

        Label {
          width: Math.min(implicitWidth, cell.width - 90)
          text: cell.modelData.value
          font.pixelSize: Style.font.body
          color: Theme.faint
        }
      }

      Segments {
        x: 14
        y: 36
        width: parent.width - 28
        parts: cell.modelData.parts
      }
    }
  }
}
