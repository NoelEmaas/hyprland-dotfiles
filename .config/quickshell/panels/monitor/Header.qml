import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var current: controller.current

  width: parent ? parent.width : 0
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
      path: root.current && root.current.builtIn ? Icons.laptop : Icons.monitor
    }
  }

  Column {
    anchors.left: tile.right
    anchors.leftMargin: Style.space.xl
    anchors.right: picker.visible ? picker.left : parent.right
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter

    Label {
      width: parent.width
      text: root.current ? root.current.title : "Display"
      font.pixelSize: Style.font.subheading
      font.weight: Style.weight.semibold
    }

    Label {
      width: parent.width
      visible: text !== ""
      text: root.current ? root.current.specs : ""
      color: Theme.muted
      font.pixelSize: Style.font.body
      font.features: { "tnum": 1 }
    }
  }

  Row {
    id: picker
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    visible: root.controller.segments.length > 1
    spacing: Style.space.xs

    Repeater {
      model: root.controller.segments

      PickTile {
        required property var modelData
        required property int index

        controller: root.controller
        segment: modelData
        position: index
      }
    }
  }
}
