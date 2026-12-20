import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Github.js" as Github

Item {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null
  property int count: 0

  readonly property var repo: modelData
  readonly property bool viewing: repo.repo === controller.store.repo
  readonly property bool selected: index === controller.pickSel

  width: parent ? parent.width : 0
  height: 50

  Rectangle {
    visible: root.index > 0
    width: parent.width
    height: 1
    color: Theme.edge
  }

  RowFill {
    visible: root.selected
    first: root.index === 0
    last: root.index === root.count - 1
  }

  Icon {
    id: icon
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    path: root.repo.private ? Icons.lock : Icons.repo
    size: 16
    color: Theme.muted
  }

  Column {
    anchors.left: icon.right
    anchors.leftMargin: Style.space.xl
    anchors.right: trailing.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: 3

    MatchName {
      text: root.repo.repo.replace("/", " / ")
      query: root.controller.query
    }

    Label {
      width: parent.width
      font.pixelSize: Style.font.body
      color: Theme.faint
      text: Github.repoNote(root.repo, root.viewing, root.controller.now)
    }
  }

  Row {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xl

    Row {
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.sm

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        path: Icons.pr
        size: 13
        strokeWidth: 2
        color: root.repo.open > 0 ? Theme.green : Theme.faint
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: root.repo.open + " open"
        font.pixelSize: Style.font.body
        color: Theme.faint
      }
    }

    Icon {
      visible: root.viewing
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.check
      size: 14
      strokeWidth: 2.4
      color: Theme.accent
    }

    KeyCap {
      visible: root.selected
      anchors.verticalCenter: parent.verticalCenter
      label: "↵"
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onPositionChanged: root.controller.hoverPick(root.index)
    onClicked: root.controller.chooseRepo(root.index)
  }
}
