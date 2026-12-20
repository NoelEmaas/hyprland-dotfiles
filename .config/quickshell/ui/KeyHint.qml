import QtQuick
import qs.core

Row {
  property string key: ""
  property string label: ""

  spacing: Style.space.md

  KeyCap {
    anchors.verticalCenter: parent.verticalCenter
    label: parent.key
  }

  Label {
    anchors.verticalCenter: parent.verticalCenter
    text: parent.label
    font.pixelSize: Style.font.body
    color: Theme.muted
  }
}
