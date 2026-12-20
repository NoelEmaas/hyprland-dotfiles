import QtQuick
import qs.core
import qs.ui
import "Bell.js" as Bell
import "../../core/Format.js" as Format

Column {
  id: root

  property Controller controller: null
  property string title: ""
  property var rows: []
  property bool clock: false

  visible: rows.length > 0
  spacing: Style.space.md

  SectionHead {
    width: parent.width
    title: root.title
    count: root.rows.length
  }

  Group {
    width: parent.width
    radius: Style.radius.card
    border.width: 1
    border.color: Theme.tint(0.05)

    Repeater {
      model: root.rows

      NoteRow {
        required property var modelData
        required property int index

        width: root.width
        entry: modelData
        divided: index > 0
        time: root.clock ? Format.clock(modelData.ts * 1000) : Bell.ago(modelData.ts, root.controller.nowTs)
        onActivated: root.controller.activate(modelData.key)
        onDismissed: root.controller.dismiss(modelData.key)
      }
    }
  }
}
