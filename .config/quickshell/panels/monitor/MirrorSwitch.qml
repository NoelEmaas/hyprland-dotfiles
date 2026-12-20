import QtQuick
import qs.core

Rectangle {
  id: root

  property var displays: null
  property Controller controller: null

  width: row.implicitWidth + 6
  height: Style.size.control
  radius: Style.radius.control
  color: Theme.group

  Row {
    id: row
    x: 3
    y: 3
    spacing: Style.space.xxs

    Repeater {
      model: [{ mode: "mirror", label: "Mirror" }, { mode: "extend", label: "Extend" }]

      Pill {
        id: pill

        required property var modelData
        required property int index

        width: implicitWidth
        height: 22
        radius: Style.radius.chip
        brightWhenHot: true
        label: modelData.label
        active: root.displays.mirrorEnabled === (modelData.mode === "mirror")
        hasCursor: root.controller.has("mirror", index)
        onHasCursorChanged: if (hasCursor) root.controller.reveal(pill)
        onClicked: root.displays.setMirror(modelData.mode === "mirror")
        onHovered: root.controller.point("mirror", index)
      }
    }
  }
}
