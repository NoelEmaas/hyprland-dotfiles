import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string title: ""
  property int count: 0

  height: 18

  Label {
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    text: root.title.toUpperCase()
    color: Theme.muted
    font.pixelSize: Style.font.small
    font.weight: Style.weight.semibold
    font.letterSpacing: 0.6
  }

  Label {
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    visible: root.count > 0
    text: String(root.count)
    color: Theme.faint
    font.family: Theme.mono
    font.pixelSize: Style.font.small
  }
}
