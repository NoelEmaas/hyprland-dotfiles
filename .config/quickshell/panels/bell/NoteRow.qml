import QtQuick
import qs.core
import qs.ui
import "Bell.js" as Bell

Item {
  id: root

  property var entry: ({})
  property string time: ""
  property bool divided: false

  readonly property bool hot: hover.hovered

  signal activated()
  signal dismissed()

  height: 52

  HoverHandler {
    id: hover
  }

  Rectangle {
    visible: root.divided
    x: 44
    width: parent.width - 56
    height: 1
    color: Theme.divider
  }

  Rectangle {
    anchors.fill: parent
    anchors.margins: 3
    radius: 9
    color: root.hot ? Theme.tint(0.04) : "transparent"
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.activated()
  }

  AppIcon {
    x: 16
    anchors.verticalCenter: parent.verticalCenter
    appId: root.entry.app || ""
    name: Bell.appName(root.entry)
    iconName: root.entry.appIcon || ""
    size: 15
    color: Theme.muted
  }

  Column {
    anchors.left: parent.left
    anchors.leftMargin: 44
    anchors.right: meta.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1

    Label {
      width: parent.width
      text: Bell.summaryOf(root.entry)
    }

    Label {
      width: parent.width
      text: Bell.appName(root.entry)
      color: Theme.faint
      font.pixelSize: Style.font.small
    }
  }

  TimeOrDismiss {
    id: meta
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    time: root.time
    hot: root.hot
    onDismissed: root.dismissed()
  }
}
