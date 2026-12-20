import QtQuick

Column {
  id: root

  property var widths: []
  property real rowHeight: 54

  width: parent ? parent.width : 0

  Repeater {
    model: root.widths

    Ghost {
      required property var modelData
      height: root.rowHeight
      titleWidth: modelData
    }
  }
}
