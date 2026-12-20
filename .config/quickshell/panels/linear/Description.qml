import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Column {
  id: root

  property Controller controller: null
  property var detail: null

  readonly property real clamp: 196
  readonly property bool overflowing: detail !== null && blocks.implicitHeight > clamp

  spacing: Style.space.md

  Item {
    width: parent.width
    height: root.detail === null ? 54 : Math.min(blocks.implicitHeight, root.clamp)
    clip: true

    Blocks {
      id: blocks
      width: parent.width
      blocks: root.detail ? root.detail.blocks : []
      images: root.controller.store.images
      onImageWanted: url => root.controller.store.requestImage(url)
    }

    Rectangle {
      visible: root.overflowing
      anchors.bottom: parent.bottom
      width: parent.width
      height: 48
      gradient: Gradient {
        GradientStop { position: 0; color: "transparent" }
        GradientStop { position: 1; color: Qt.tint(Theme.background, Theme.well) }
      }
    }

    Column {
      visible: root.detail === null
      width: parent.width
      spacing: Style.space.md

      Repeater {
        model: [0.9, 0.75, 0.5]

        Skeleton {
          required property var modelData
          width: parent.width * modelData
          height: 10
        }
      }
    }
  }

  Item {
    visible: root.overflowing
    width: parent.width
    height: visible ? 26 : 0

    Row {
      anchors.verticalCenter: parent.verticalCenter
      spacing: 7

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        path: Icons.description
        size: 13
        strokeWidth: 1.9
        color: Theme.faint
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: root.detail ? root.detail.summary : ""
        font.pixelSize: Style.font.body
        color: Theme.faint
      }
    }

    KeyHint {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      key: "Space"
      label: "Read all"
      layoutDirection: Qt.RightToLeft
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.startReading()
    }
  }
}
