import QtQuick
import qs.core
import qs.ui
import "Launcher.js" as Launcher

Item {
  id: root

  property var row: null
  property bool current: false
  property string query: ""

  signal chosen()

  height: Style.size.row

  RaisedTile {
    anchors.fill: parent
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.lg
    visible: root.current
    radius: Style.radius.row
    inset: 2
  }

  Hover {
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.lg
    radius: Style.radius.row
    hot: mouse.containsMouse && !root.current
  }

  RowGlyph {
    id: glyph
    x: 22
    anchors.verticalCenter: parent.verticalCenter
    row: root.row
  }

  MatchMark {
    label: title
    query: root.query
  }

  Label {
    id: title
    anchors.left: glyph.right
    anchors.leftMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    width: Math.min(implicitWidth, root.width - x - detail.implicitWidth - 90)
    text: root.row ? root.row.label : ""
    font.weight: Style.weight.medium
  }

  Label {
    id: detail
    anchors.left: title.right
    anchors.leftMargin: Style.space.lg
    anchors.right: trailing.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    text: root.row ? root.row.description : ""
    color: Theme.muted
    font.pixelSize: Style.font.body
  }

  Icon {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: 26
    anchors.verticalCenter: parent.verticalCenter
    path: root.row && root.row.checked ? Launcher.icons.check : Launcher.kindIcon(root.row || {})
    size: 13
    color: root.row && root.row.checked ? Theme.accent : Theme.faint
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.chosen()
  }
}
