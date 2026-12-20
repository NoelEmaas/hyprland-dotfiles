import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property var mixer: null
  property Controller controller: null

  width: parent ? parent.width : 0
  implicitHeight: 32

  Rectangle {
    id: tile
    width: Style.size.tile
    height: Style.size.tile
    radius: Style.radius.tile
    color: root.mixer.anyAudible ? Theme.accent : Theme.raised

    Behavior on color {
      ColorAnimation { duration: Style.duration(Style.motion.fast) }
    }

    Icon {
      anchors.centerIn: parent
      size: 18
      strokeWidth: 1.75
      color: root.mixer.anyAudible ? Theme.onAccent : Theme.heroIcon
      path: root.mixer.hasOutput && !root.mixer.outputMuted ? Icons.speaker : Icons.speakerMute
    }
  }

  Column {
    anchors.left: tile.right
    anchors.leftMargin: Style.space.xl
    anchors.right: muteButton.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter

    Label {
      width: parent.width
      text: "Sound"
      font.pixelSize: Style.font.subheading
      font.weight: Style.weight.semibold
    }

    Label {
      width: parent.width
      text: root.mixer.subtitle
      color: Theme.muted
      font.pixelSize: Style.font.body
    }
  }

  Rectangle {
    id: muteButton
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    width: Style.size.tile
    height: Style.size.tile
    radius: Style.radius.tile
    color: !root.mixer.anyAudible ? Theme.soft : mouse.containsMouse ? Theme.hover : Theme.group
    border.width: 1
    border.color: root.controller.headerHasCursor ? Theme.accent : Theme.border

    Icon {
      anchors.centerIn: parent
      size: 16
      strokeWidth: 1.75
      color: root.mixer.anyAudible ? Theme.text : Theme.accent
      path: Icons.speakerMute
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onContainsMouseChanged: if (containsMouse) root.controller.point("header", -1)
      onClicked: root.mixer.toggleAllMuted()
    }
  }
}
