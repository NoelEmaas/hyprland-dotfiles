import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property string title: ""
  property string note: ""
  property bool searching: false

  width: parent ? parent.width : 0
  implicitHeight: Math.max(label.implicitHeight, 16)

  SectionLabel {
    id: label
    anchors.verticalCenter: parent.verticalCenter
    text: root.title
  }

  Row {
    visible: root.searching
    anchors.right: parent.right
    anchors.rightMargin: 2
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.sm

    ScanSpinner {
      anchors.verticalCenter: parent.verticalCenter
      spinning: root.searching
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.note
      color: Theme.muted
      font.pixelSize: Style.font.body
    }
  }
}
