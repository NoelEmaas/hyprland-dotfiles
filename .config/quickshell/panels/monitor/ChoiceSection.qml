import QtQuick
import qs.core

Column {
  id: root

  property Controller controller: null
  property string section: ""
  property string title: ""
  property string note: ""
  property var labels: []
  property int activeIndex: -1

  readonly property int count: Math.max(1, labels.length)

  signal picked(int index)

  width: parent ? parent.width : 0
  spacing: Style.space.md

  Heading {
    title: root.title
    note: root.note
  }

  Rectangle {
    id: strip
    width: parent.width
    implicitHeight: 36
    radius: Style.radius.group
    color: Theme.group

    readonly property real cellWidth: (width - 6 - 2 * (root.count - 1)) / root.count

    Row {
      x: 3
      y: 3
      spacing: Style.space.xxs

      Repeater {
        model: root.labels

        Pill {
          id: pill

          required property string modelData
          required property int index

          width: strip.cellWidth
          height: 30
          label: modelData
          active: index === root.activeIndex
          hasCursor: root.controller.has(root.section, index)
          onHasCursorChanged: if (hasCursor) root.controller.reveal(pill)
          onClicked: root.picked(index)
          onHovered: root.controller.point(root.section, index)
        }
      }
    }
  }
}
