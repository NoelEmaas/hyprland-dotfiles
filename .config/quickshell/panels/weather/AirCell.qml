import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string iconPath: ""
  property string value: "--"
  property string caption: ""
  property bool divided: false

  Rectangle {
    visible: root.divided
    anchors.verticalCenter: parent.verticalCenter
    width: 1
    height: 26
    color: Theme.divider
  }

  Row {
    anchors.centerIn: parent
    spacing: 9

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      size: 16
      strokeWidth: 1.75
      color: Theme.muted
      path: root.iconPath
    }

    Column {
      anchors.verticalCenter: parent.verticalCenter
      spacing: 1

      Label {
        text: root.value
        font.family: Theme.mono
        font.weight: Style.weight.semibold
      }

      Label {
        text: root.caption
        color: Theme.faint
        font.pixelSize: Style.font.small
      }
    }
  }
}
