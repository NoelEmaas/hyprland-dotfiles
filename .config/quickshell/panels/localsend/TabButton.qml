import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  property string count: ""
  property bool current: false

  signal clicked()

  height: Style.size.tab
  width: content.implicitWidth + 24

  RaisedTile {
    visible: root.current
    anchors.fill: parent
    radius: Style.radius.tab
    hot: mouse.containsMouse
  }

  Row {
    id: content
    anchors.centerIn: parent
    spacing: Style.space.sm

    Label {
      text: root.label
      font.weight: Style.weight.medium
      color: root.current || mouse.containsMouse ? Theme.text : Theme.muted
    }

    Label {
      visible: root.count !== ""
      text: root.count
      font.pixelSize: Style.font.body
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
