import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Github.js" as Github

Item {
  id: root

  property Controller controller: null
  property var check: null
  property int navIndex: -1
  property int pullIndex: 0
  property bool first: false
  property bool selected: false

  readonly property var note: selected && check.state === "fail" ? controller.store.notes[check.id] : undefined
  readonly property bool hasNote: Array.isArray(note) && note.length > 0
  readonly property bool hasEvent: !!check.event
  readonly property bool quiet: ["skip", "queued", "cancel"].includes(check.state)

  width: parent ? parent.width : 0
  height: 34 + (hasNote ? noteBox.height + 8 : 0)

  Item {
    x: 8
    width: parent.width - 16
    height: 34

    Rectangle {
      visible: !root.first && !root.selected
      x: 6
      width: parent.width - 12
      height: 1
      color: Theme.tint(0.05)
    }

    Rectangle {
      visible: root.selected
      anchors.fill: parent
      radius: 7
      color: Theme.selected
    }

    Glyph {
      id: glyph
      x: 8
      anchors.verticalCenter: parent.verticalCenter
      kind: root.check.state
    }

    Rectangle {
      id: workflow
      anchors.left: glyph.right
      anchors.leftMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      width: 18
      height: 18
      radius: 5
      color: Theme.raised

      Icon {
        anchors.centerIn: parent
        path: Icons.workflow
        size: 11
        strokeWidth: 2.2
        color: Theme.muted
      }
    }

    Label {
      id: name
      anchors.left: workflow.right
      anchors.leftMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, parent.width - 260)
      color: root.quiet ? Theme.muted : Theme.text
      text: Github.checkName(root.check)
    }

    Label {
      id: event
      anchors.left: name.right
      anchors.leftMargin: 5
      anchors.baseline: name.baseline
      visible: root.hasEvent
      width: root.hasEvent ? Math.min(implicitWidth, 120) : 0
      color: Theme.faint
      text: "(" + root.check.event + ")"
    }

    Label {
      anchors.left: event.right
      anchors.leftMargin: Style.space.md
      anchors.right: logHint.left
      anchors.rightMargin: Style.space.lg
      anchors.baseline: name.baseline
      font.pixelSize: Style.font.body
      color: Theme.faint
      text: Github.checkStatus(root.check, root.controller.now)
    }

    KeyHint {
      id: logHint
      visible: root.selected
      anchors.right: parent.right
      anchors.rightMargin: Style.space.md
      anchors.verticalCenter: parent.verticalCenter
      width: root.selected ? implicitWidth : 0
      key: "L"
      label: "Log"
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.selectCheck(root.pullIndex, root.navIndex)
      onDoubleClicked: root.controller.openUrl(root.check.url)
    }
  }

  FailureNote {
    id: noteBox
    visible: root.hasNote
    x: 52
    y: 36
    width: parent.width - 52 - 16
    lines: root.hasNote ? root.note : []
  }
}
