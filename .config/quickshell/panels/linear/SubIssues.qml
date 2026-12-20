import QtQuick
import qs.core
import qs.ui

Column {
  id: root

  property var kids: []
  property var people: ({})

  readonly property int done: kids.filter(kid => kid.stType === "completed").length

  spacing: Style.space.sm

  SectionTitle {
    title: "Sub-issues"
    note: root.done + " of " + root.kids.length + " done"
  }

  Repeater {
    model: root.kids.slice(0, 8)

    Item {
      id: kid

      required property var modelData

      readonly property bool finished: modelData.stType === "completed"

      width: root.width
      height: 26

      StateMark {
        id: mark
        anchors.verticalCenter: parent.verticalCenter
        type: kid.modelData.stType
        name: kid.modelData.stName
        tint: kid.finished ? Theme.accent : kid.modelData.stType === "started" ? Theme.yellow : Theme.muted
        size: 13
      }

      Label {
        id: key
        anchors.left: mark.right
        anchors.leftMargin: Style.space.lg
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(58, implicitWidth)
        elide: Text.ElideNone
        text: kid.modelData.key
        font.family: Theme.mono
        font.pixelSize: Style.font.body
        color: Theme.faint
      }

      Label {
        anchors.left: key.right
        anchors.leftMargin: Style.space.md
        anchors.right: avatar.left
        anchors.rightMargin: Style.space.lg
        anchors.verticalCenter: parent.verticalCenter
        text: kid.modelData.title
        color: kid.finished ? Theme.muted : Theme.text
      }

      Avatar {
        id: avatar
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        person: root.people[kid.modelData.who] || null
        assigned: !!kid.modelData.who
        size: 16
      }
    }
  }
}
