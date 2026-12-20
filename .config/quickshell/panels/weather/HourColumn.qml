import QtQuick
import qs.core
import qs.ui
import "../../services/weather/Weather.js" as Weather

Column {
  id: root

  property var hour: ({})
  property bool now: false
  property real level: 0.5
  property color rainColor: Theme.accent

  spacing: Style.space.md

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    text: root.now ? "Now" : root.hour.time
    color: root.now ? Theme.text : Theme.faint
    font.family: Theme.mono
    font.pixelSize: Style.font.small
    font.weight: root.now ? Style.weight.semibold : Style.weight.regular
  }

  Icon {
    anchors.horizontalCenter: parent.horizontalCenter
    size: 15
    strokeWidth: 1.75
    color: root.hour.code >= 51 ? root.rainColor : Theme.text
    path: Weather.tileFor(Weather.kindFor(root.hour.code, root.hour.isDay)).icon
  }

  Item {
    anchors.horizontalCenter: parent.horizontalCenter
    width: 8
    height: 48

    Rectangle {
      anchors.fill: parent
      radius: 4
      color: Theme.tint(0.04)
    }

    Item {
      anchors.bottom: parent.bottom
      width: parent.width
      height: Math.round(16 + 32 * Math.max(0, Math.min(1, root.level)))

      Rectangle {
        visible: !root.now
        anchors.fill: parent
        radius: 4
        gradient: Gradient {
          GradientStop { position: 0; color: Theme.accent }
          GradientStop { position: 1; color: Theme.alpha(Theme.accent, 0.45) }
        }
      }

      Rectangle {
        visible: root.now
        anchors.centerIn: parent
        width: parent.width + 8
        height: parent.height + 8
        radius: width / 2
        color: Theme.accent
        opacity: 0.2
      }

      Stripes {
        visible: root.now
        anchors.centerIn: parent
        width: parent.height
        height: parent.width
        rotation: -90
        radius: 4
        progress: 1
        showCap: false
        animate: false
      }
    }
  }

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    text: Weather.degrees(root.hour.temp)
    font.pixelSize: Style.font.body
    font.weight: Style.weight.medium
    font.features: { "tnum": 1 }
  }

  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    text: isFinite(root.hour.rain) && root.hour.rain >= 20 ? `${Math.round(root.hour.rain)}%` : " "
    color: root.rainColor
    font.family: Theme.mono
    font.pixelSize: Style.font.caption
  }
}
