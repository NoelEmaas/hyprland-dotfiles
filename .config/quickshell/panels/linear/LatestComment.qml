import QtQuick
import qs.core
import qs.ui
import "Linear.js" as Linear

Column {
  id: root

  property var comment: null
  property var store: null
  property double now: Date.now()

  spacing: Style.space.md

  SectionTitle {
    title: "Latest comment"
  }

  Rectangle {
    width: parent.width
    height: body.y + body.implicitHeight + 14
    radius: 10
    color: "transparent"
    border.width: 1
    border.color: Theme.tint(0.09)

    Avatar {
      id: avatar
      x: 14
      y: 14
      person: root.comment ? root.store.people[root.comment.who] || null : null
      assigned: root.comment !== null && !!root.comment.who
      size: 20
    }

    Row {
      anchors.left: avatar.right
      anchors.leftMargin: Style.space.lg
      anchors.verticalCenter: avatar.verticalCenter
      spacing: Style.space.md

      Label {
        text: root.comment ? root.store.nameOf(root.comment.who) : ""
        font.weight: Style.weight.semibold
      }

      Label {
        text: root.comment ? Linear.ago(root.comment.at, root.now, Qt.locale()) : ""
        font.pixelSize: Style.font.body
        color: Theme.faint
      }
    }

    Paragraph {
      id: body
      x: 44
      y: 42
      width: parent.width - 44 - 14
      maximumLineCount: 4
      elide: Text.ElideRight
      text: root.comment ? root.comment.text : ""
    }
  }
}
