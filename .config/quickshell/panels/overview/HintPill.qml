import QtQuick
import QtQuick.Effects
import qs.core
import qs.ui

Rectangle {
  id: root

  readonly property var hints: [
    { key: "← →", label: "Workspace" },
    { key: "1–9", label: "Jump" },
    { key: "↵", label: "Open window" },
    { key: "N", label: "New workspace" },
    { key: "Drag", label: "Move to a workspace" },
    { key: "Esc", label: "Close" }
  ]

  width: row.implicitWidth + 40
  height: 44
  radius: 22
  color: Theme.background
  border.width: 1
  border.color: Theme.light ? Theme.border : Theme.tint(0.1)

  RectangularShadow {
    z: -1
    anchors.fill: parent
    radius: parent.radius
    blur: 30
    offset.y: 10
    color: Theme.shade(0.6)
  }

  MouseArea {
    anchors.fill: parent
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 22

    Repeater {
      model: root.hints

      KeyHint {
        required property var modelData
        key: modelData.key
        label: modelData.label
      }
    }
  }
}
