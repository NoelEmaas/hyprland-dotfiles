import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  property bool primary: true
  property bool busy: false

  signal clicked()

  implicitWidth: caption.implicitWidth + 32
  width: implicitWidth
  height: 34

  Rectangle {
    anchors.fill: parent
    radius: 10
    color: root.primary ? (mouse.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent) : mouse.containsMouse ? Theme.hover : Theme.group
    border.width: root.primary ? 0 : 1
    border.color: Theme.tint(0.09)
    opacity: root.busy ? 0.6 : 1
  }

  Label {
    id: caption
    anchors.centerIn: parent
    text: root.label
    font.weight: Style.weight.semibold
    color: root.primary ? Theme.onColor : Theme.text
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: if (!root.busy) root.clicked()
  }
}
