import QtQuick
import qs.core

Rectangle {
  property string label: ""

  width: Math.max(height, caption.implicitWidth + 12)
  height: caption.implicitHeight + 7
  radius: Style.radius.chip
  color: Theme.group
  border.width: 1
  border.color: Theme.tint(0.06)

  Text {
    id: caption
    anchors.centerIn: parent
    textFormat: Text.PlainText
    text: parent.label
    color: Theme.muted
    font.family: Theme.mono
    font.pixelSize: Style.font.caption
  }
}
