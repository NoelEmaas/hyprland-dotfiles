import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string title: ""
  property string note: ""
  default property alias controls: controls.data

  width: parent ? parent.width : 0
  height: 62

  Column {
    anchors.left: parent.left
    anchors.leftMargin: Style.space.xxl
    anchors.right: controls.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxs

    Label {
      width: parent.width
      font.weight: Style.weight.semibold
      text: root.title
    }

    Label {
      width: parent.width
      font.pixelSize: Style.font.body
      color: Theme.faint
      text: root.note
    }
  }

  Row {
    id: controls
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xl
  }
}
