import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property var messages: [
    { name: "Maya Chen", hue: "orange", time: "13:42", text: "Pushed the new onboarding screens to the review board. The empty states still feel heavy to me." },
    { name: "Jonas Berg", hue: "cyan", time: "13:47", text: "Agreed on the empty states. Could we try the lighter illustration from the last round?" },
    { name: "Priya Nair", hue: "green", time: "13:58", text: "I can pair on it after lunch. The docs preview is live too if anyone wants a look before Monday." },
    { name: "Maya Chen", hue: "orange", time: "14:03", text: "Perfect, thanks both. I'll book us a room for half two." }
  ]

  color: Theme.light ? Theme.popup : Theme.background

  Rectangle {
    id: side
    width: 250
    height: parent.height
    color: Qt.tint(Theme.group, Theme.alpha(Theme.magenta, 0.12))

    Column {
      x: 24
      y: 28
      spacing: 14

      Label {
        bottomPadding: 6
        text: "Acme"
        font.pixelSize: 22
        font.weight: Font.Bold
      }

      Repeater {
        model: ["# general", "# design-crit", "# releases", "# random", "Maya Chen", "Jonas Berg"]

        Rectangle {
          required property string modelData
          required property int index
          width: 200
          height: 32
          radius: 8
          color: index === 1 ? Theme.alpha(Theme.magenta, 0.3) : "transparent"

          Label {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: parent.modelData
            color: parent.index === 1 ? Theme.text : Theme.muted
            font.pixelSize: 15
          }
        }
      }
    }
  }

  Column {
    x: side.width + 36
    y: 30
    width: parent.width - x - 32
    spacing: 28

    Label {
      text: "# design-crit"
      font.pixelSize: 22
      font.weight: Font.Bold
    }

    Repeater {
      model: root.messages

      Row {
        id: message

        required property var modelData

        width: parent.width
        spacing: 16

        Rectangle {
          width: 44
          height: 44
          radius: 12
          color: Theme[message.modelData.hue]

          Label {
            anchors.centerIn: parent
            text: message.modelData.name.split(" ").map(part => part[0]).join("")
            color: Theme.onColor
            font.pixelSize: 16
            font.weight: Font.Bold
          }
        }

        Column {
          width: parent.width - 60
          spacing: 6

          Row {
            spacing: 10

            Label {
              id: author
              text: message.modelData.name
              font.pixelSize: 16
              font.weight: Font.DemiBold
            }

            Label {
              anchors.baseline: author.baseline
              text: message.modelData.time
              color: Theme.faint
              font.pixelSize: 13
            }
          }

          MockProse {
            text: message.modelData.text
            font.pixelSize: 16
          }
        }
      }
    }
  }

  Rectangle {
    x: side.width + 36
    y: parent.height - 84
    width: parent.width - x - 32
    height: 56
    radius: 14
    color: "transparent"
    border.width: 2
    border.color: Theme.tint(0.12)

    Label {
      x: 20
      anchors.verticalCenter: parent.verticalCenter
      text: "Message #design-crit"
      color: Theme.faint
      font.pixelSize: 15
    }
  }
}
