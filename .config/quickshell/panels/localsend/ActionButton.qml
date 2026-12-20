import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  property string key: ""
  property bool primary: false

  signal clicked()

  implicitHeight: 36

  Rectangle {
    anchors.fill: parent
    visible: root.primary
    radius: 11
    color: mouse.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent
  }

  RaisedTile {
    visible: !root.primary
    anchors.fill: parent
    radius: 11
    hot: mouse.containsMouse
  }

  Row {
    anchors.centerIn: parent
    spacing: Style.space.md

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      font.weight: Style.weight.medium
      color: root.primary ? Theme.onColor : Theme.text
    }

    KeyCap {
      visible: !root.primary && root.key !== ""
      anchors.verticalCenter: parent.verticalCenter
      label: root.key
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
