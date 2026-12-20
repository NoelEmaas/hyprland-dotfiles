import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string icon: ""
  property string label: ""
  property bool scoped: false
  property bool expanded: false

  signal clicked()

  width: row.implicitWidth + 22
  height: 36

  RaisedTile {
    anchors.fill: parent
    radius: 11
    inset: 2
    hot: mouse.containsMouse || root.expanded
  }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 7

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: root.icon
      size: 14
      color: root.scoped ? Theme.accent : Theme.muted
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      font.weight: Style.weight.medium
      color: root.scoped ? Theme.accent : Theme.text
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: root.expanded ? "M18 15l-6-6-6 6" : "M7 15l5 5 5-5M7 9l5-5 5 5"
      size: 12
      color: Theme.faint
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
