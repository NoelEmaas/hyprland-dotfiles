import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Column {
  id: root

  property var battery: null
  property bool playing: false

  width: parent ? parent.width : 0
  spacing: Style.space.xl

  Item {
    width: parent.width
    implicitHeight: 32

    Rectangle {
      id: tile
      width: Style.size.tile
      height: Style.size.tile
      radius: Style.radius.tile
      color: Theme.accent

      Icon {
        anchors.centerIn: parent
        size: 18
        strokeWidth: 1.75
        color: Theme.onAccent
        path: root.battery.discharging ? Icons.battery : Icons.bolt
      }
    }

    Column {
      anchors.left: tile.right
      anchors.leftMargin: Style.space.xl
      anchors.right: percent.left
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter

      Label {
        width: parent.width
        text: "Battery"
        font.pixelSize: Style.font.subheading
        font.weight: Style.weight.semibold
      }

      Label {
        width: parent.width
        text: root.battery.subtitle
        color: Theme.muted
        font.pixelSize: Style.font.body
        font.features: { "tnum": 1 }
      }
    }

    Row {
      id: percent
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter

      Label {
        id: number
        text: `${root.battery.percent}`
        color: root.battery.low ? Theme.red : Theme.text
        font.pixelSize: 30
        font.weight: Style.weight.semibold
        font.letterSpacing: -0.9
        font.features: { "tnum": 1 }

        Behavior on color {
          ColorAnimation { duration: Style.duration(Style.motion.slow) }
        }
      }

      Label {
        anchors.baseline: number.baseline
        text: "%"
        color: Theme.muted
        font.pixelSize: Style.font.heading
        font.weight: Style.weight.medium
      }
    }
  }

  Item {
    width: parent.width
    implicitHeight: 14

    Stripes {
      id: track
      anchors.fill: parent
      progress: root.battery.level
      color: root.battery.low ? Theme.red : root.battery.charging ? Theme.accent : Theme.green

      SequentialAnimation on opacity {
        running: root.battery.charging && root.playing
        loops: Animation.Infinite
        alwaysRunToEnd: true

        NumberAnimation { from: 1; to: 0.6; duration: 950; easing.type: Easing.InOutSine }
        NumberAnimation { from: 0.6; to: 1; duration: 950; easing.type: Easing.InOutSine }
      }
    }

    Rectangle {
      visible: root.battery.held && root.battery.threshold > 0
      width: 2
      height: track.height + 8
      radius: 1
      x: Math.round(track.width * root.battery.threshold / 100) - width / 2
      anchors.verticalCenter: track.verticalCenter
      color: Theme.accent
    }
  }
}
