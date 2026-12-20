import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property var covers: [
    ["Night Tram", "magenta", "accent"],
    ["Paper Lanterns", "orange", "red"],
    ["Low Tide", "cyan", "green"],
    ["Amber Hours", "yellow", "orange"],
    ["Blue Rooms", "accent", "cyan"],
    ["Orchard", "green", "yellow"],
    ["Slow Fires", "red", "magenta"],
    ["Midnight Static", "blue", "magenta"]
  ]

  color: Theme.light ? Theme.popup : Theme.background

  Rectangle {
    id: side
    x: 10
    y: 10
    width: 150
    height: player.y - 20
    radius: 10
    color: Theme.group

    Column {
      x: 16
      y: 20
      spacing: 14

      Repeater {
        model: ["Home", "Search", "Your library"]

        Label {
          required property string modelData
          required property int index
          text: modelData
          color: index === 0 ? Theme.text : Theme.muted
          font.pixelSize: 15
          font.weight: Font.DemiBold
        }
      }

      Item {
        width: 1
        height: 8
      }

      Repeater {
        model: root.covers.slice(0, 5)

        Row {
          required property var modelData
          spacing: 10

          Rectangle {
            width: 34
            height: 34
            radius: 6
            gradient: Gradient {
              GradientStop { position: 0; color: Theme[modelData[1]] }
              GradientStop { position: 1; color: Theme[modelData[2]] }
            }
          }

          Label {
            width: 64
            anchors.verticalCenter: parent.verticalCenter
            text: modelData[0]
            color: Theme.muted
            font.pixelSize: 12
          }
        }
      }
    }
  }

  Rectangle {
    id: hero
    x: side.width + 20
    y: 10
    width: parent.width - x - 10
    height: 150
    radius: 10
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: Theme.alpha(Theme.green, 0.75) }
      GradientStop { position: 1; color: Theme.alpha(Theme.cyan, 0.25) }
    }

    Label {
      x: 24
      y: 40
      text: "Good afternoon"
      font.pixelSize: 30
      font.weight: Font.Bold
    }

    Label {
      x: 24
      y: 90
      text: "Picked up where you left off"
      color: Theme.secondary
      font.pixelSize: 16
    }
  }

  Grid {
    x: hero.x
    y: hero.y + hero.height + 20
    columns: 4
    columnSpacing: 16
    rowSpacing: 16

    Repeater {
      model: root.covers

      Column {
        required property var modelData
        spacing: 8

        Rectangle {
          width: (hero.width - 48) / 4
          height: Math.min(width, (player.y - hero.y - hero.height - 110) / 2)
          radius: 10
          gradient: Gradient {
            GradientStop { position: 0; color: Theme[modelData[1]] }
            GradientStop { position: 1; color: Theme[modelData[2]] }
          }
        }

        Label {
          text: modelData[0]
          font.pixelSize: 14
          font.weight: Font.DemiBold
        }
      }
    }
  }

  Rectangle {
    id: player
    y: parent.height - height
    width: parent.width
    height: 74
    color: Theme.group

    Rectangle {
      x: 16
      anchors.verticalCenter: parent.verticalCenter
      width: 46
      height: 46
      radius: 8
      gradient: Gradient {
        GradientStop { position: 0; color: Theme.magenta }
        GradientStop { position: 1; color: Theme.accent }
      }
    }

    Column {
      x: 76
      anchors.verticalCenter: parent.verticalCenter
      spacing: 4

      Label {
        text: "Glass Harbor"
        font.pixelSize: 15
        font.weight: Font.DemiBold
      }

      Label {
        text: "Night Tram"
        color: Theme.muted
        font.pixelSize: 13
      }
    }

    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      y: 12
      width: 34
      height: 34
      radius: 17
      color: Theme.text
    }

    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      y: parent.height - 16
      width: parent.width * 0.4
      height: 4
      radius: 2
      color: Theme.tint(0.15)

      Rectangle {
        width: parent.width * 0.42
        height: parent.height
        radius: 2
        color: Theme.text
      }
    }
  }
}
