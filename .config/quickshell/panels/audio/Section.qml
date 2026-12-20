import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property string title: ""
  default property alias rows: group.rows

  width: parent ? parent.width : 0
  spacing: Style.space.md

  SectionLabel {
    text: root.title
  }

  Group {
    id: group
    width: parent.width
  }
}
