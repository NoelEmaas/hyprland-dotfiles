import QtQuick
import qs.core
import qs.ui
import "../../services/power/Power.js" as Power

Column {
  id: root

  property var usage: ({ columns: [], used: 0 })

  readonly property var columns: usage.columns
  readonly property int hoveredIndex: pointer.containsMouse ? Math.max(0, Math.min(23, Math.floor(pointer.mouseX / chart.slot))) : -1
  readonly property var axis: Power.axisLabels(columns)

  width: parent ? parent.width : 0
  spacing: Style.space.md

  Item {
    width: parent.width
    implicitHeight: label.implicitHeight

    SectionLabel {
      id: label
      anchors.left: parent.left
      text: "Last 24 hours"
    }

    Label {
      anchors.right: parent.right
      anchors.rightMargin: 2
      anchors.verticalCenter: parent.verticalCenter
      text: root.hoveredIndex >= 0 ? Power.hourText(root.columns[root.hoveredIndex]) : ""
      color: Theme.muted
      font.pixelSize: Style.font.body
      font.features: { "tnum": 1 }
    }
  }

  Rectangle {
    width: parent.width
    implicitHeight: 14 + chart.height + 8 + axisRow.height + 10
    radius: Style.radius.group
    color: Theme.group

    Item {
      id: chart

      readonly property real gap: 3
      readonly property real slot: (width + gap) / 24
      readonly property bool empty: !root.columns.some(column => column.measured)

      x: 12
      y: 14
      width: parent.width - 24
      height: 64

      Label {
        anchors.centerIn: parent
        visible: chart.empty
        text: "Collecting battery history…"
        color: Theme.faint
        font.pixelSize: Style.font.body
      }

      Repeater {
        model: root.columns

        Item {
          id: hour

          required property var modelData
          required property int index

          x: Math.round(index * chart.slot)
          width: Math.round((index + 1) * chart.slot) - x - chart.gap
          height: chart.height

          Rectangle {
            visible: root.hoveredIndex === hour.index
            x: -1
            y: -3
            width: parent.width + 2
            height: parent.height + 6
            radius: 3
            color: Theme.tint(0.06)
          }

          Rectangle {
            visible: hour.modelData.level >= 0
            width: parent.width
            height: Math.max(2, Math.round(chart.height * hour.modelData.level / 100))
            y: chart.height - height
            radius: 2
            color: hour.index === 23 ? Theme.text : hour.modelData.plugged >= 1800 ? Theme.green : Theme.faint
            opacity: hour.modelData.measured ? 1 : 0.4
          }
        }
      }

      MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
      }
    }

    Item {
      id: axisRow
      x: 12
      y: chart.y + chart.height + 8
      width: parent.width - 24
      height: 15

      Repeater {
        model: root.axis

        Label {
          required property string modelData
          required property int index

          x: index === 0 ? 0 : index === 4 ? axisRow.width - implicitWidth : Math.round(axisRow.width * index / 4 - implicitWidth / 2)
          text: modelData
          color: Theme.faint
          font.pixelSize: Style.font.small
          font.features: { "tnum": 1 }
        }
      }
    }
  }
}
