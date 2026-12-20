import QtQuick
import qs.core
import qs.ui
import "../../services/network/Network.js" as Net

Column {
  id: root

  property Controller controller: null

  readonly property var band: controller.band
  readonly property var cursor: controller.cursor

  width: parent ? parent.width : 0
  spacing: Style.space.md

  SectionLabel {
    text: "Connection"
  }

  Group {
    width: parent.width

    Item {
      width: parent.width
      height: 44 + pills.height

      Rectangle {
        width: parent.width
        height: Style.size.row
        visible: root.cursor.on("band")
        color: Theme.tint(0.04)
        topLeftRadius: Style.radius.group
        topRightRadius: Style.radius.group
        bottomLeftRadius: pills.height > 0 ? 0 : Style.radius.group
        bottomRightRadius: bottomLeftRadius
      }

      MouseArea {
        width: parent.width
        height: Style.size.row
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: if (containsMouse) root.cursor.point("band")
        onClicked: if (!root.band.busy) root.band.toggleAuto()
      }

      Icon {
        x: 12
        y: 14
        path: Net.glyphs.band
        size: 16
        strokeWidth: 1.75
      }

      Column {
        x: 40
        width: toggle.x - x - 12
        y: (44 - height) / 2

        Label {
          width: parent.width
          text: "Wi-Fi band"
          font.weight: Style.weight.medium
        }

        Label {
          width: parent.width
          text: root.band.summary
          color: Theme.muted
          font.pixelSize: Style.font.body
        }
      }

      Toggle {
        id: toggle
        x: parent.width - width - 12
        y: (44 - height) / 2
        checked: !root.band.pinned
        busy: root.band.busy
        onHovered: isHovered => { if (isHovered) root.cursor.point("band") }
        onToggled: root.band.toggleAuto()
      }

      Item {
        id: pills
        y: 44
        width: parent.width
        height: root.band.pinned ? 44 : 0
        opacity: root.band.pinned ? 1 : 0
        visible: height > 0
        clip: true

        Behavior on height {
          NumberAnimation { duration: Style.duration(root.band.pinned ? 140 : 100); easing.type: Easing.OutCubic }
        }

        Behavior on opacity {
          NumberAnimation { duration: Style.duration(root.band.pinned ? 140 : 100); easing.type: Easing.OutCubic }
        }

        Rectangle {
          id: tray
          x: 12
          width: parent.width - 24
          height: 32
          radius: Style.radius.control
          color: Theme.sunken
          border.width: 1
          border.color: Theme.tint(0.05)
        }

        Row {
          id: chips
          x: tray.x + 2
          y: 2
          width: tray.width - 4
          spacing: Style.space.xxs

          Repeater {
            model: root.band.available

            Chip {
              required property string modelData
              required property int index

              width: (chips.width - chips.spacing * (root.band.available.length - 1)) / Math.max(1, root.band.available.length)
              text: Net.bandName(modelData)
              selected: root.band.effective === modelData
              live: root.band.current === modelData
              hasCursor: root.cursor.on("bands", index)
              onHovered: root.cursor.point("bands", index)
              onClicked: root.band.choose(modelData)
            }
          }
        }
      }
    }
  }
}
