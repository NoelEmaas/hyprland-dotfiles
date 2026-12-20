import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property Controller controller: null
  property string title: ""
  property var rows: []

  width: parent ? parent.width : 0
  spacing: Style.space.md

  SectionLabel {
    text: root.title
  }

  Column {
    width: parent.width

    Repeater {
      model: root.rows

      DeviceItem {
        required property var modelData
        required property int index

        width: parent.width
        controller: root.controller
        row: modelData
        first: index === 0
        last: index === root.rows.length - 1
      }
    }
  }
}
