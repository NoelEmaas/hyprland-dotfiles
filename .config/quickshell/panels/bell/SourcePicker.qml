import QtQuick
import QtQuick.Effects
import qs.core

Rectangle {
  id: root

  property Controller controller: null

  width: 300
  height: rows.implicitHeight + 12
  radius: Style.radius.menu
  color: Theme.raised
  border.width: 1
  border.color: Theme.tint(0.09)

  RectangularShadow {
    anchors.fill: parent
    z: -1
    radius: parent.radius
    offset: Qt.vector2d(0, 12)
    blur: 30
    color: Theme.shade(0.6)
  }

  Column {
    id: rows
    x: 6
    y: 6
    width: parent.width - 12

    Repeater {
      model: root.controller.pickerRows

      SourceRow {
        required property var modelData
        required property int index

        width: rows.width
        source: modelData
        chosen: modelData.key === root.controller.filterKey
        lit: root.controller.pickerIndex === index
        quietUntil: root.controller.quietUntil(modelData.key)
        onHovered: root.controller.hoverPicker(index)
        onPicked: root.controller.pickSource(index)
        onQuietToggled: root.controller.toggleQuiet(modelData.key)
      }
    }
  }
}
