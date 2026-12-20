import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Column {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null

  readonly property var group: modelData
  readonly property bool inCard: group.kind === "project"
  readonly property bool fromSearch: group.kind === "search" || group.kind === "far"

  function navIndexOf(i) {
    return controller.nav.findIndex(stop => stop.g === root.index && stop.i === i)
  }

  function itemFor(navIndex) {
    if (fold.visible && fold.navIndex === navIndex)
      return fold
    for (let r = 0; r < rows.count; r++) {
      const row = rows.itemAt(r)
      if (row && row.navIndex === navIndex)
        return row
    }
    return null
  }

  width: parent.width

  Item {
    width: 1
    height: root.index === 0 ? 0 : root.group.kind === "far" ? 8 : 14
  }

  Item {
    visible: (root.group.kind === "search" && root.controller.farHere) || root.group.kind === "far"
    width: parent.width
    height: visible ? 30 : 0

    SectionTitle {
      x: 4
      anchors.verticalCenter: parent.verticalCenter
      title: root.group.title
    }

    Label {
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xs
      anchors.verticalCenter: parent.verticalCenter
      font.pixelSize: Style.font.body
      color: Theme.faint
      text: root.group.kind !== "far" ? String(root.group.issues.length)
        : root.group.busy ? "asking Linear" : "other statuses · " + root.group.issues.length
    }
  }

  Box {
    visible: root.fromSearch && root.group.issues.length === 0
    height: visible ? (root.group.busy ? searching.height : 52) : 0

    Column {
      id: searching
      visible: root.group.busy === true
      width: parent.width

      Repeater {
        model: root.group.busy ? [0.5, 0.36, 0.44] : []

        IssueGhost {
          required property var modelData
          titleWidth: modelData
        }
      }
    }

    Label {
      visible: !root.group.busy
      anchors.centerIn: parent
      color: root.group.failed ? Theme.red : Theme.faint
      text: root.group.failed ? "Couldn’t search Linear · ↵ tries again"
        : root.group.kind === "far" ? "Nothing else in Linear matches"
        : "Nothing in this list matches"
    }
  }

  Item {
    visible: !root.inCard && !root.group.folded && !root.fromSearch
    width: parent.width
    height: visible ? 34 : 0

    GroupTitle {
      x: 4
      anchors.verticalCenter: parent.verticalCenter
      anchors.verticalCenterOffset: -2
      group: root.group
    }
  }

  Rectangle {
    id: fold

    readonly property int navIndex: root.group.folded ? root.navIndexOf(-1) : -1

    visible: root.group.folded
    width: parent.width
    height: visible ? 44 : 0
    radius: Style.radius.card
    color: navIndex === root.controller.sel ? Theme.selected : Theme.box
    border.width: 1
    border.color: Theme.edge

    GroupTitle {
      x: 14
      anchors.verticalCenter: parent.verticalCenter
      group: root.group
      spacing: Style.space.lg
    }

    Icon {
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xxl
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.right
      size: 14
      strokeWidth: 2
      color: Theme.faint
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.select(fold.navIndex)
    }
  }

  Rectangle {
    visible: !root.group.folded && root.group.issues.length > 0
    width: parent.width
    height: visible ? card.implicitHeight : 0
    radius: Style.radius.card
    color: root.inCard ? (Theme.light ? Theme.tint(0.02) : Theme.shade(0.25)) : Theme.box
    border.width: 1
    border.color: root.inCard ? Theme.solidEdge : Theme.edge

    Column {
      id: card
      width: parent.width

      ProjectHeader {
        visible: root.inCard
        project: root.group.project || ({})
        title: root.group.title
        now: root.controller.now
      }

      Repeater {
        id: rows
        model: root.group.folded ? [] : root.group.issues

        IssueRow {
          controller: root.controller
          groupIndex: root.index
          count: root.group.issues.length
          inCard: root.inCard
        }
      }
    }
  }
}
