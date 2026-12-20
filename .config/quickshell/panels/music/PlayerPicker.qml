import QtQuick
import qs.core
import qs.ui
import "Music.js" as Music

Rectangle {
  id: root

  property Controller controller: null

  readonly property int count: Math.max(1, controller.players.length)

  height: 32
  radius: Style.radius.control
  color: Theme.sunken
  border.width: 1
  border.color: Theme.tint(0.05)

  Row {
    anchors.fill: parent
    anchors.margins: 3
    spacing: 3

    Repeater {
      model: root.controller.players

      Rectangle {
        id: chip

        required property var modelData

        readonly property bool selected: modelData === root.controller.current

        width: (parent.width - 3 * (root.count - 1)) / root.count
        height: parent.height
        radius: Style.radius.chip
        color: selected ? Theme.raised : mouse.containsMouse ? Theme.tint(0.04) : "transparent"

        Row {
          anchors.centerIn: parent
          spacing: Style.space.sm

          PlayingDot {
            anchors.verticalCenter: parent.verticalCenter
            playing: chip.modelData.isPlaying
          }

          Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Music.appName(chip.modelData)
            color: chip.selected || mouse.containsMouse ? Theme.text : Theme.muted
            font.pixelSize: Style.font.body
            font.weight: Style.weight.medium
          }
        }

        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.controller.choose(chip.modelData)
        }
      }
    }
  }
}
