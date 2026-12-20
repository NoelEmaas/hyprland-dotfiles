import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property var row: null
  property bool current: false

  height: 40

  RaisedTile {
    anchors.fill: parent
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.lg
    visible: root.current
    radius: Style.radius.row
    inset: 2
  }

  Label {
    x: 24
    anchors.verticalCenter: parent.verticalCenter
    width: root.width - x - chord.width - 60
    text: root.row ? root.row.label : ""
  }

  Row {
    id: chord
    anchors.right: parent.right
    anchors.rightMargin: 24
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xs

    Repeater {
      model: root.row ? root.row.chord : []

      KeyCap {
        required property string modelData
        label: modelData
      }
    }
  }
}
