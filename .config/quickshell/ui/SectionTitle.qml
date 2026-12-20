import QtQuick
import qs.core

Row {
  property string title: ""
  property string note: ""

  spacing: Style.space.md

  Label {
    text: parent.title.toUpperCase()
    font.pixelSize: Style.font.small
    font.weight: Style.weight.semibold
    font.letterSpacing: 0.6
    color: Theme.faint
  }

  Label {
    visible: text !== ""
    text: parent.note
    font.pixelSize: Style.font.small
    color: Theme.faint
  }
}
