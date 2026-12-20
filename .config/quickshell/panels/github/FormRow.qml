import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string label: ""
  default property alias content: field.data

  width: parent ? parent.width : 0
  height: 42

  Label {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    text: root.label
    font.pixelSize: Style.font.body
    color: Theme.faint
  }

  Item {
    id: field
    x: 120
    width: parent.width - 120 - 14
    height: parent.height
  }
}
