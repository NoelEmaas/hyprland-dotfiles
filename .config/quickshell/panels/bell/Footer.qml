import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  readonly property var hints: [
    { key: "S", label: "Source" },
    { key: "Q", label: "Quiet" },
    { key: "C", label: "Clear" },
    { key: "D", label: "Silence" },
    { key: "Esc", label: "Close" }
  ]

  height: 37

  Rectangle {
    width: parent.width
    height: 1
    color: Theme.divider
  }

  Row {
    anchors.bottom: parent.bottom
    height: 30
    spacing: 16

    Repeater {
      model: root.hints

      KeyHint {
        required property var modelData

        anchors.verticalCenter: parent.verticalCenter
        key: modelData.key
        label: modelData.label
      }
    }
  }
}
