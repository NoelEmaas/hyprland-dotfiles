import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null
  property string title: ""
  property string more: ""
  property string act: ""

  readonly property bool link: act !== ""

  width: parent ? parent.width : 0
  height: 26

  SectionLabel {
    x: 4
    height: 22
    verticalAlignment: Text.AlignVCenter
    text: root.title
    color: Theme.faint
  }

  Item {
    visible: root.more !== ""
    anchors.right: parent.right
    width: row.implicitWidth + 16
    height: 22

    Rectangle {
      anchors.fill: parent
      radius: 11
      color: root.link && mouse.containsMouse ? Theme.hover : "transparent"
    }

    Row {
      id: row
      anchors.centerIn: parent
      spacing: Style.space.xxs

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: root.more
        font.pixelSize: Style.font.body
        font.weight: Style.weight.medium
        color: Theme.muted
      }

      Icon {
        visible: root.link
        anchors.verticalCenter: parent.verticalCenter
        path: Icons.chevron
        size: 12
        color: Theme.muted
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      enabled: root.link
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.follow(root.act)
    }
  }
}
