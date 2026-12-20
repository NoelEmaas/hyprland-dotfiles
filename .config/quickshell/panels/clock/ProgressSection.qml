import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property Controller controller: null

  spacing: Style.space.md

  SectionLabel {
    text: "Progress"
  }

  Group {
    width: parent.width

    ProgressRow {
      label: root.controller.today.getFullYear()
      progress: root.controller.yearDone
      onDoubleTapped: if (!root.controller.editingLife) root.controller.startEditingLife()
    }

    Rectangle {
      visible: root.controller.birthYear > 0
      x: 14
      width: parent.width - 28
      height: 1
      color: Theme.divider
    }

    ProgressRow {
      visible: root.controller.birthYear > 0
      label: "Life"
      tipText: "Memento Mori"
      progress: root.controller.lifeDone
      onDoubleTapped: root.controller.clearLife()
    }
  }
}
