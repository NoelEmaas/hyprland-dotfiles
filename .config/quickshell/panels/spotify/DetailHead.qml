import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Spotify.js" as Spotify

Item {
  id: root

  property Controller controller: null
  property var head: ({})
  property string context: ""

  width: parent ? parent.width : 0
  height: 104

  Cover {
    id: cover
    anchors.verticalCenter: parent.verticalCenter
    width: 96
    height: 96
    corner: 10
    round: root.head.kind === "artist"
    item: root.head
  }

  Column {
    anchors.left: cover.right
    anchors.leftMargin: 16
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xs

    SectionLabel {
      visible: text !== ""
      text: root.head.label || ""
      color: Theme.faint
    }

    Label {
      width: parent.width
      text: root.head.title || ""
      font.pixelSize: 22
      font.weight: Style.weight.bold
      font.letterSpacing: -0.3
    }

    Label {
      width: parent.width
      text: root.head.meta || ""
      color: Theme.muted
    }

    Item {
      width: 1
      height: 2
    }

    Row {
      spacing: Style.space.sm

      PlayPill {
        onClicked: root.controller.store.play(Spotify.contextArgs(root.context))
      }

      RoundButton {
        width: 30
        height: 30
        icon: Icons.shuffle
        filled: false
        iconSize: 13
        fill: Theme.group
        ring: true
        ink: root.controller.store.now.shuffle ? Theme.accent : Theme.text
        onClicked: root.controller.store.toggleShuffle()
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        leftPadding: Style.space.sm
        text: "Ctrl ↵ plays it all"
        font.pixelSize: Style.font.small
        color: Theme.faint
      }
    }
  }
}
