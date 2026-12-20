import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string title: ""
  property string note: ""

  width: parent ? parent.width : 0
  implicitHeight: label.implicitHeight

  SectionLabel {
    id: label
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    text: root.title
  }

  Label {
    anchors.right: parent.right
    anchors.rightMargin: 2
    anchors.verticalCenter: parent.verticalCenter
    text: root.note
    color: Theme.muted
    font.pixelSize: Style.font.body
    font.features: { "tnum": 1 }
  }
}
