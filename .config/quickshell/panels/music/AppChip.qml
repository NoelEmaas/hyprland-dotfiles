import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string name: ""
  property bool playing: false

  height: 20
  width: row.implicitWidth + 16
  radius: Style.radius.chip
  color: Theme.tint(0.08)
  border.width: 1
  border.color: Theme.tint(0.08)

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 5

    PlayingDot {
      anchors.verticalCenter: parent.verticalCenter
      playing: root.playing
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.name
      color: Theme.muted
      font.pixelSize: Style.font.caption
      font.weight: Style.weight.medium
    }
  }
}
