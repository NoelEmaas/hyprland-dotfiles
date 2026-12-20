import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  property string iconPath: ""
  property bool active: false
  property bool hasCursor: false

  signal clicked()
  signal hovered()

  Rectangle {
    visible: root.active
    y: 1
    width: parent.width
    height: parent.height
    radius: 7
    color: Theme.shade(0.35)
  }

  Rectangle {
    anchors.fill: parent
    radius: 7
    color: root.active ? Theme.raised : "transparent"

    Behavior on color {
      ColorAnimation { duration: Style.duration(Style.motion.fast) }
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: 7
    color: Theme.tint(0.04)
    visible: root.hasCursor
  }

  Row {
    anchors.centerIn: parent
    spacing: 5

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      size: 13
      strokeWidth: 1.75
      color: root.active ? Theme.text : Theme.muted
      path: root.iconPath
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      color: root.active ? Theme.text : Theme.muted
      font.pixelSize: Style.font.body
      font.weight: Style.weight.medium
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onContainsMouseChanged: if (containsMouse) root.hovered()
    onClicked: root.clicked()
  }
}
