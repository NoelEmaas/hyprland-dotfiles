import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property string label: ""
  property string key: ""
  property bool primary: false
  property bool off: false

  readonly property bool solid: primary && !off

  signal triggered()

  height: Style.size.control
  width: content.implicitWidth + 16
  radius: 7
  color: off ? "transparent" : primary ? Theme.magenta : Theme.raised
  border.width: solid ? 0 : 1
  border.color: Theme.tint(off ? 0.07 : 0.09)
  opacity: off ? 0.7 : 1

  Row {
    id: content
    x: 11
    anchors.verticalCenter: parent.verticalCenter
    spacing: 9

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      font.weight: Style.weight.semibold
      color: root.off ? Theme.faint : root.primary ? Theme.onColor : Theme.text
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      height: 18
      width: Math.max(18, caption.implicitWidth + 10)
      radius: 4
      color: root.solid ? Theme.shade(0.14) : Theme.tint(0.06)

      Text {
        id: caption
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: root.key
        color: root.solid ? Theme.onColor : Theme.muted
        font.family: Theme.mono
        font.pixelSize: Style.font.caption
      }
    }
  }

  MouseArea {
    anchors.fill: parent
    enabled: !root.off
    cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
