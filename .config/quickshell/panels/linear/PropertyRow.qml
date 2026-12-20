import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string name: ""
  property string value: ""
  property string key: ""
  default property alias mark: slot.data

  width: parent ? parent.width : 190
  height: visible ? 30 : 0

  Label {
    anchors.verticalCenter: parent.verticalCenter
    width: 66
    text: root.name
    font.pixelSize: Style.font.body
    color: Theme.faint
  }

  Row {
    id: slot
    x: 70
    anchors.verticalCenter: parent.verticalCenter
    spacing: 7
  }

  Label {
    anchors.verticalCenter: parent.verticalCenter
    x: 70 + (slot.children.length > 0 ? slot.implicitWidth + 7 : 0)
    width: parent.width - x - (shortcut.visible ? shortcut.width + 4 : 0)
    text: root.value
  }

  KeyCap {
    id: shortcut
    visible: root.key !== ""
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    label: root.key
  }
}
