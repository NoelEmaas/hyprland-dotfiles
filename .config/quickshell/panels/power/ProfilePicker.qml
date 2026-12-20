import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property var battery: null
  property Controller controller: null

  readonly property var profiles: battery.profiles

  width: parent ? parent.width : 0
  spacing: Style.space.md

  SectionLabel {
    text: "Power profile"
  }

  Rectangle {
    width: parent.width
    height: 38
    radius: Style.radius.group
    color: Theme.group

    Row {
      id: row

      readonly property real cellWidth: root.profiles.length > 0 ? (width - spacing * (root.profiles.length - 1)) / root.profiles.length : 0

      x: 3
      y: 3
      width: parent.width - 6
      height: 32
      spacing: Style.space.xxs

      Repeater {
        model: root.profiles

        ProfileButton {
          required property var modelData
          required property int index

          width: row.cellWidth
          height: 32
          label: modelData.label
          iconPath: modelData.icon
          active: root.battery.profile === modelData.name
          hasCursor: root.controller.has(index)
          onClicked: root.battery.setProfile(modelData.name)
          onHovered: root.controller.point(index)
        }
      }
    }
  }
}
