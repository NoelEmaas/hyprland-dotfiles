import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property var row: null
  property bool current: false

  signal chosen()

  height: 60

  RaisedTile {
    anchors.fill: parent
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.lg
    visible: root.current
    radius: 13
    inset: 2
  }

  Hover {
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.lg
    radius: 13
    hot: mouse.containsMouse && !root.current
  }

  RowGlyph {
    id: glyph
    x: 22
    anchors.verticalCenter: parent.verticalCenter
    tile: 40
    row: root.row
    color: Theme.raised
  }

  Column {
    anchors.left: glyph.right
    anchors.leftMargin: Style.space.xxl
    anchors.right: action.left
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxs

    Label {
      width: parent.width
      text: root.row ? root.row.label : ""
      font.pixelSize: Style.font.subheading
      font.weight: Style.weight.semibold
    }

    Label {
      width: parent.width
      visible: text !== ""
      text: root.row ? root.row.description : ""
      color: Theme.muted
      font.pixelSize: Style.font.body
    }
  }

  KeyHint {
    id: action
    anchors.right: parent.right
    anchors.rightMargin: 26
    anchors.verticalCenter: parent.verticalCenter
    key: "↵"
    label: "Open"
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.chosen()
  }
}
