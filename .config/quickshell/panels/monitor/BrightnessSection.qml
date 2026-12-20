import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Column {
  id: root

  property var displays: null
  property Controller controller: null

  readonly property var current: controller.current
  readonly property int level: controller.currentBrightness

  width: parent ? parent.width : 0
  spacing: Style.space.md

  SectionLabel {
    text: "Brightness"
  }

  Group {
    width: parent.width

    Item {
      id: row

      readonly property bool hasCursor: root.controller.has("brightness", -1)

      width: parent.width
      height: 48
      onHasCursorChanged: if (hasCursor) root.controller.reveal(row)

      Rectangle {
        anchors.fill: parent
        radius: Style.radius.group
        color: Theme.tint(0.04)
        visible: row.hasCursor
      }

      Icon {
        id: sun
        x: 12
        anchors.verticalCenter: parent.verticalCenter
        size: 16
        strokeWidth: 1.75
        color: Theme.muted
        path: Icons.sun
      }

      Slider {
        id: slider
        anchors.left: sun.right
        anchors.leftMargin: 12 - knobSize / 2
        anchors.right: percent.left
        anchors.rightMargin: 12 - knobSize / 2
        anchors.verticalCenter: parent.verticalCenter
        fillColor: Theme.yellow
        minimum: 1
        maximum: 100
        step: 1
        integer: true
        value: Math.max(1, root.level)
        onMoved: next => {
          if (root.current)
            root.displays.previewBrightness(root.current.name, next)
        }
        onReleased: next => {
          if (root.current)
            root.displays.commitBrightness(root.current.name, next)
        }
      }

      Label {
        id: percent
        anchors.right: parent.right
        anchors.rightMargin: Style.space.xl
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        horizontalAlignment: Text.AlignRight
        text: `${Math.round(slider.dragging ? slider.liveValue : root.level)}%`
        font.weight: Style.weight.medium
        font.features: { "tnum": 1 }
      }

      HoverHandler {
        onHoveredChanged: if (hovered) root.controller.point("brightness", -1)
      }
    }
  }
}
