import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property string label: ""
  property string value: "--"
  property color valueColor: Theme.text
  property bool copyable: false

  signal copied()

  spacing: Style.space.xxs

  Label {
    width: parent.width
    text: root.label
    color: Theme.muted
    font.pixelSize: Style.font.small
  }

  Label {
    width: parent.width
    text: root.value
    color: root.valueColor
    font.weight: Style.weight.medium
    font.features: { "tnum": 1 }

    MouseArea {
      anchors.fill: parent
      enabled: root.copyable
      cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
      onClicked: root.copied()
    }
  }
}
