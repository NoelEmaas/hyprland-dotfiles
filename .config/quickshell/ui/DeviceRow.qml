import QtQuick
import qs.core
import "Icons.js" as Icons

Item {
  id: root

  property string iconPath: ""
  property string name: ""
  property string note: ""
  property bool active: false
  property bool hasCursor: false
  property bool divided: true
  property bool last: false

  readonly property alias containsMouse: mouse.containsMouse

  signal clicked()
  signal hovered()

  implicitHeight: Style.size.row

  Rectangle {
    anchors.fill: parent
    color: root.active ? Theme.soft : "transparent"
    bottomLeftRadius: root.last ? Style.radius.group : 0
    bottomRightRadius: bottomLeftRadius

    Rectangle {
      anchors.fill: parent
      bottomLeftRadius: parent.bottomLeftRadius
      bottomRightRadius: parent.bottomRightRadius
      color: Theme.tint(0.04)
      opacity: root.hasCursor || mouse.containsMouse ? 1 : 0

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
      }
    }
  }

  Rectangle {
    visible: root.divided
    width: parent.width
    height: 1
    color: Theme.divider
  }

  Row {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.leftMargin: Style.space.xl
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xl

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: root.iconPath
      size: 16
      strokeWidth: 1.75
      color: root.active ? Theme.accent : Theme.text
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width - 16 * 2 - noteLabel.implicitWidth - parent.spacing * 3
      text: root.name
      font.weight: Style.weight.medium
    }

    Label {
      id: noteLabel
      anchors.verticalCenter: parent.verticalCenter
      text: root.note
      color: Theme.muted
      font.pixelSize: Style.font.body
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.check
      size: 16
      strokeWidth: 2
      color: Theme.accent
      opacity: root.active ? 1 : 0
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onContainsMouseChanged: if (containsMouse) root.hovered()
    onClicked: root.clicked()
  }
}
