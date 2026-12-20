import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property var now: store.now
  readonly property bool playing: now.active && !!now.item
  readonly property var toast: controller.toast
  readonly property color toastColor: toast.tone === "bad" ? Theme.red : toast.tone === "good" ? Theme.green : Theme.text

  visible: store.ready
  x: controller.side
  width: parent.width - controller.side * 2
  height: visible ? 96 : 0

  RaisedTile {
    anchors.fill: parent
    radius: Style.radius.hero
  }

  Item {
    x: 10
    y: 10
    width: parent.width - 22
    height: 56

    Cover {
      id: cover
      anchors.verticalCenter: parent.verticalCenter
      width: 44
      height: 44
      corner: 8
      item: root.now.item || null
    }

    Column {
      anchors.left: cover.right
      anchors.leftMargin: Style.space.xl
      anchors.right: controls.left
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      spacing: 3

      Label {
        width: parent.width
        text: root.playing ? root.now.item.title : "Nothing playing"
        font.pixelSize: Style.font.title
        font.weight: Style.weight.semibold
      }

      Label {
        width: parent.width
        text: root.toast.message !== "" ? root.toast.message
          : root.playing ? root.now.item.sub
          : "Pick something, or Ctrl Space to carry on"
        font.pixelSize: Style.font.body
        color: root.toast.message === "" ? Theme.muted : root.toastColor
      }
    }

    Row {
      id: controls
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.sm

      RoundButton {
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 28
        raised: true
        icon: Icons.previous
        onClicked: root.store.control("prev")
      }

      RoundButton {
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        icon: root.now.playing ? Icons.pause : Icons.play
        fill: Theme.text
        ink: Theme.background
        onClicked: root.store.control("toggle")
      }

      RoundButton {
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 28
        raised: true
        icon: Icons.next
        onClicked: root.store.control("next")
      }

      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 20
        color: Theme.divider
      }

      DeviceButton {
        anchors.verticalCenter: parent.verticalCenter
        controller: root.controller
      }
    }
  }

  SeekBar {
    x: 10
    y: 72
    width: parent.width - 22
    store: root.store
  }
}
