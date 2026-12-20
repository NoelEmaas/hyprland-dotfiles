import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  property string key: ""
  property string icon: ""

  readonly property color ink: mouse.containsMouse ? Theme.text : Theme.muted

  signal triggered()

  height: Style.size.control
  width: content.implicitWidth + 4

  Row {
    id: content
    anchors.verticalCenter: parent.verticalCenter
    spacing: 7

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: root.icon
      size: 14
      strokeWidth: 1.9
      color: root.ink
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      color: root.ink
    }

    KeyCap {
      anchors.verticalCenter: parent.verticalCenter
      label: root.key
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
