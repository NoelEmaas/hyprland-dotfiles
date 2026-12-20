import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property int total: 0
  property bool keepsPinned: false

  height: 50

  Rectangle {
    x: 20
    width: parent.width - 40
    height: 1
    color: Theme.divider
  }

  Row {
    x: 28
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.lg

    Label {
      id: question
      text: `Clear ${root.total} ${root.total === 1 ? "item" : "items"}?`
      color: Theme.red
      font.weight: Style.weight.semibold
    }

    Label {
      text: root.keepsPinned ? "The pinned ones stay." : "This can’t be undone."
      color: Theme.muted
      font.pixelSize: Style.font.body
      anchors.baseline: question.baseline
    }
  }

  Row {
    anchors.right: parent.right
    anchors.rightMargin: 28
    anchors.verticalCenter: parent.verticalCenter
    spacing: 18

    KeyHint {
      key: "Shift Del"
      label: "Clear"
    }

    KeyHint {
      key: "Esc"
      label: "Keep"
    }
  }
}
