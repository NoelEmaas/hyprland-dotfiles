import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property var notes: [["Inbox", "Today"], ["Weekly review", "Today"], ["Reading list", "Tue"], ["Coast trip", "Mon"], ["Recipes", "12 Dec"], ["Ideas", "9 Dec"]]
  readonly property var tasks: [
    [true, "Publish the getting started guide"],
    [true, "Reply to Maya about the workshop"],
    [false, "Book train tickets for the 27th"],
    [false, "Back up the photo library"]
  ]

  color: Theme.light ? Theme.popup : Theme.background

  Rectangle {
    id: side
    width: 260
    height: parent.height
    color: Theme.group

    Column {
      x: 20
      y: 28
      width: parent.width - 40
      spacing: 6

      Label {
        bottomPadding: 10
        text: "Notes"
        color: Theme.muted
        font.pixelSize: 15
        font.weight: Font.DemiBold
      }

      Repeater {
        model: root.notes

        Rectangle {
          required property var modelData
          required property int index
          width: parent.width
          height: 36
          radius: 8
          color: index === 1 ? Theme.alpha(Theme.magenta, 0.2) : "transparent"

          Label {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: parent.modelData[0]
            color: parent.index === 1 ? Theme.text : Theme.muted
            font.pixelSize: 15
          }

          Label {
            x: parent.width - width - 12
            anchors.verticalCenter: parent.verticalCenter
            text: parent.modelData[1]
            color: Theme.faint
            font.pixelSize: 13
          }
        }
      }
    }
  }

  Column {
    x: side.width + 64
    y: 56
    width: Math.min(760, parent.width - x - 56)
    spacing: 18

    Label {
      text: "Weekly review"
      font.pixelSize: 38
      font.weight: Font.Bold
    }

    Label {
      text: "Friday 18 December  ·  #review"
      color: Theme.faint
      font.pixelSize: 15
    }

    MockProse {
      topPadding: 6
      text: "A calm week. The docs rewrite went out on Wednesday and the inbox was empty before the weekend for the first time in a month."
    }

    Label {
      topPadding: 14
      text: "This week"
      font.pixelSize: 24
      font.weight: Font.DemiBold
    }

    Repeater {
      model: root.tasks

      Row {
        id: task

        required property var modelData

        spacing: 14

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: 20
          height: 20
          radius: 6
          color: task.modelData[0] ? Theme.magenta : "transparent"
          border.width: 2
          border.color: task.modelData[0] ? Theme.magenta : Theme.tint(0.25)
        }

        Label {
          text: task.modelData[1]
          color: task.modelData[0] ? Theme.faint : Theme.text
          font.pixelSize: 17
          font.strikeout: task.modelData[0]
        }
      }
    }

    Label {
      topPadding: 14
      text: "Next week"
      font.pixelSize: 24
      font.weight: Font.DemiBold
    }

    MockProse {
      text: "Keep mornings for writing. Draft the templates chapter, then ask Jonas to review it before the holidays."
    }

    MockProse {
      text: "Read two more chapters of the lighthouse novel and the long piece on night trains Priya sent."
      color: Theme.muted
    }
  }
}
