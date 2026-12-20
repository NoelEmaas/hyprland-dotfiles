import QtQuick
import qs.core
import qs.ui
import "Linear.js" as Linear

Item {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null
  property int count: 0

  readonly property var note: modelData
  readonly property var store: controller.store
  readonly property bool last: index === count - 1

  width: parent ? parent.width : 0
  height: 60

  Rectangle {
    visible: root.index > 0
    width: parent.width
    height: 1
    color: Theme.edge
  }

  Rectangle {
    visible: root.index === root.controller.sel
    anchors.fill: parent
    anchors.margins: 1
    topLeftRadius: root.index === 0 ? Style.radius.card - 1 : 0
    topRightRadius: topLeftRadius
    bottomLeftRadius: root.last ? Style.radius.card - 1 : 0
    bottomRightRadius: bottomLeftRadius
    color: Theme.selected
  }

  Avatar {
    id: avatar
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    person: root.store.people[root.note.who] || null
    assigned: !!root.note.who
    size: 26
  }

  Column {
    anchors.left: avatar.right
    anchors.leftMargin: Style.space.xl
    anchors.right: time.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: 3

    Row {
      width: parent.width

      Label {
        id: who
        text: (root.store.nameOf(root.note.who) || "Linear") + " "
        font.weight: Style.weight.semibold
      }

      Label {
        id: words
        text: root.note.words + " "
        color: Theme.muted
      }

      Label {
        id: key
        visible: !!root.note.key
        text: (root.note.key || "") + " "
        font.family: Theme.mono
        font.pixelSize: Style.font.body
        color: Theme.faint
      }

      Label {
        width: Math.max(0, parent.width - who.width - words.width - (key.visible ? key.width : 0))
        text: root.note.title
        font.weight: Style.weight.semibold
      }
    }

    Label {
      visible: !!root.note.note
      width: parent.width
      text: root.note.note || ""
      font.pixelSize: Style.font.body
      color: Theme.faint
    }
  }

  Label {
    id: time
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    text: Linear.ago(root.note.at, root.controller.now, Qt.locale())
    font.pixelSize: Style.font.body
    color: Theme.faint
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.controller.select(root.index)
  }
}
