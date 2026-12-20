import QtQuick
import qs.core
import qs.ui

Card {
  height: 168

  Column {
    anchors.centerIn: parent
    spacing: Style.space.lg

    CoverArt {
      anchors.horizontalCenter: parent.horizontalCenter
      width: 48
      height: 48
      radius: 14
      iconSize: 22
      iconStroke: 2
      placeholder: true
    }

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "Nothing playing"
      font.pixelSize: Style.font.title
      font.weight: Style.weight.semibold
    }

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "Play something in any app and it shows up here"
      color: Theme.faint
      font.pixelSize: Style.font.body
    }
  }
}
