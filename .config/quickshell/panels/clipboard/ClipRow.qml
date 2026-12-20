import QtQuick
import qs.core
import qs.ui
import "Clipboard.js" as Clip

Item {
  id: root

  property var row: null
  property bool current: false
  property string query: ""
  property int revision: 0
  property var ready: ({})

  signal hovered()
  signal chosen()

  height: Style.size.row

  RaisedTile {
    anchors.fill: parent
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.sm
    visible: root.current
    radius: Style.radius.row
    inset: 2
  }

  Hover {
    anchors.leftMargin: Style.space.lg
    anchors.rightMargin: Style.space.sm
    radius: Style.radius.row
    hot: mouse.containsMouse && !root.current
  }

  KindTile {
    id: tile
    x: 20
    anchors.verticalCenter: parent.verticalCenter
    row: root.row
    revision: root.revision
    ready: root.ready
  }

  Column {
    anchors.left: tile.right
    anchors.leftMargin: 11
    anchors.right: trailing.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1

    Item {
      width: parent.width
      height: title.implicitHeight

      MatchMark {
        label: title
        query: root.query
      }

      Label {
        id: title
        width: parent.width
        text: root.row ? root.row.title : ""
        font.family: root.row && root.row.kind === "code" ? Theme.mono : Theme.font
        font.pixelSize: root.row && root.row.kind === "code" ? Style.font.body : Style.font.text
        font.weight: Style.weight.medium
      }
    }

    Label {
      width: parent.width
      text: root.row ? [root.row.app, Clip.kindNames[root.row.kind]].filter(Boolean).join(" · ") : ""
      color: Theme.faint
      font.pixelSize: Style.font.small
    }
  }

  Item {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: 18
    anchors.verticalCenter: parent.verticalCenter
    width: Math.max(cap.width, ago.implicitWidth, 14)
    height: 22

    KeyCap {
      id: cap
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      visible: root.current
      label: "↵"
    }

    Icon {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      visible: !root.current && root.row !== null && root.row.pinned
      path: Clip.icons.pin
      size: 13
      color: Theme.accent
    }

    Label {
      id: ago
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      visible: !root.current && root.row !== null && !root.row.pinned
      text: root.row ? root.row.ago : ""
      color: Theme.faint
      font.pixelSize: Style.font.small
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.current ? root.chosen() : root.hovered()
    onDoubleClicked: root.chosen()
  }
}
