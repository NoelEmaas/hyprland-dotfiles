import QtQuick
import qs.core

Item {
  id: root

  property var hints: []
  property string message: ""
  property bool alarming: false

  height: 50

  Rectangle {
    x: 20
    width: parent.width - 40
    height: 1
    color: Theme.divider
  }

  Row {
    id: keys
    visible: root.message === ""
    x: 28
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: -1
    spacing: 18

    Repeater {
      model: root.hints

      KeyHint {
        required property var modelData
        key: modelData.key
        label: modelData.label
      }
    }
  }

  Label {
    anchors.right: parent.right
    anchors.rightMargin: 28
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: -1
    width: Math.min(implicitWidth, parent.width - (root.message !== "" ? 56 : keys.width + 70))
    horizontalAlignment: Text.AlignRight
    visible: width > 50
    font.pixelSize: Style.font.body
    color: root.alarming ? Theme.red : Theme.text
    text: root.message
  }
}
