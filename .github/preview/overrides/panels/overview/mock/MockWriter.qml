import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property var days: [
    ["Sat 26", "Train out in the morning, check in, walk the harbour wall at sunset."],
    ["Sun 27", "Lighthouse trail and lunch in the village. Ferry back if the sea is calm."],
    ["Mon 28", "Slow morning, market, last swim. Evening train home."]
  ]

  color: Theme.light ? Theme.wallpaper : Theme.inset

  Rectangle {
    id: toolbar
    width: parent.width
    height: 56
    color: Theme.group

    Row {
      x: 18
      anchors.verticalCenter: parent.verticalCenter
      spacing: 10

      Repeater {
        model: [["Heading 1", 150], ["Inter", 170], ["12 pt", 80]]

        Rectangle {
          required property var modelData
          width: modelData[1]
          height: 34
          radius: 8
          color: Theme.light ? Theme.popup : Theme.raised

          Label {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: parent.modelData[0]
            color: Theme.text
            font.pixelSize: 14
          }
        }
      }

      Repeater {
        model: ["B", "I", "U"]

        Rectangle {
          required property string modelData
          required property int index
          width: 34
          height: 34
          radius: 8
          color: index === 0 ? Theme.selected : "transparent"

          Label {
            anchors.centerIn: parent
            text: parent.modelData
            font.pixelSize: 16
            font.weight: parent.index === 0 ? Font.Bold : Font.Normal
            font.italic: parent.index === 1
            font.underline: parent.index === 2
          }
        }
      }
    }
  }

  Rectangle {
    id: sheet
    anchors.horizontalCenter: parent.horizontalCenter
    y: toolbar.height + 36
    width: Math.min(900, parent.width - 120)
    height: parent.height - y + 40
    color: Theme.light ? Theme.white : Theme.raised
    border.width: 1
    border.color: Theme.tint(0.08)

    Column {
      x: 90
      y: 90
      width: parent.width - 180
      spacing: 20

      Label {
        text: "Coast trip"
        font.pixelSize: 40
        font.weight: Font.Bold
      }

      Label {
        text: "26 – 28 December  ·  three days, two nights"
        color: Theme.muted
        font.pixelSize: 16
      }

      MockProse {
        topPadding: 8
        text: "A short break by the sea before the new year. Everything is walkable from the guesthouse, so no car this time. Pack layers, the wind is cold even when it is sunny."
      }

      Label {
        topPadding: 12
        text: "Plan"
        font.pixelSize: 24
        font.weight: Font.DemiBold
      }

      Repeater {
        model: root.days

        Row {
          id: day

          required property var modelData

          width: parent.width
          spacing: 18

          Label {
            width: 80
            text: day.modelData[0]
            font.pixelSize: 16
            font.weight: Font.DemiBold
          }

          MockProse {
            width: parent.width - 98
            text: day.modelData[1]
            font.pixelSize: 16
          }
        }
      }

      Label {
        topPadding: 12
        text: "Bring"
        font.pixelSize: 24
        font.weight: Font.DemiBold
      }

      MockProse {
        text: "Walking boots, a rain jacket, the small camera, chargers, a book for the train."
      }
    }
  }
}
