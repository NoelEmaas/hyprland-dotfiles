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

  readonly property var pr: modelData
  readonly property bool merged: pr.state === "merged"
  readonly property bool closed: pr.state === "closed"
  readonly property bool live: pr.state === "open" && !merged
  readonly property bool expanded: controller.openN === pr.n && pr.state === "open" && !controller.justMerged[pr.n]
  readonly property bool selected: index === controller.sel
  readonly property bool last: index === count - 1
  readonly property var tally: Github.counts(pr)
  readonly property string summary: Github.summaryKind(tally)

  function checkY(navIndex) {
    if (!loader.item)
      return -1
    const y = loader.item.checkY(navIndex)
    return y < 0 ? -1 : controller.rowHeight + y
  }

  width: parent ? parent.width : 0
  height: controller.rowHeight + details.height

  Rectangle {
    visible: root.index > 0
    z: 2
    width: parent.width
    height: 1
    color: Theme.edge
  }

  Item {
    width: parent.width
    height: root.controller.rowHeight

    RowFill {
      visible: root.selected && root.controller.checkSel < 0 && root.controller.mode === "checks"
      first: root.index === 0
      last: root.last && !root.expanded
    }

    Icon {
      id: stateIcon
      x: 15
      anchors.verticalCenter: parent.verticalCenter
      size: 16
      strokeWidth: 2
      path: root.merged ? Icons.merged : root.closed ? Icons.closed : root.pr.draft ? Icons.draft : Icons.pr
      color: root.merged ? Theme.magenta : root.closed ? Theme.faint : root.pr.draft ? Theme.muted : Theme.green
    }

    Column {
      anchors.left: stateIcon.right
      anchors.leftMargin: Style.space.xl
      anchors.right: trailing.left
      anchors.rightMargin: Style.space.xxl
      anchors.verticalCenter: parent.verticalCenter
      spacing: 3

      Label {
        width: parent.width
        text: root.pr.title
        font.pixelSize: Style.font.title
        font.weight: Style.weight.semibold
      }

      Label {
        width: parent.width
        font.pixelSize: Style.font.body
        color: Theme.faint
        text: Github.subline(root.pr, root.controller.viewer, root.expanded, !!root.controller.justMerged[root.pr.n], root.controller.now)
      }
    }

    Row {
      id: trailing
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xxl
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xxl

      Icon {
        visible: root.live && root.controller.store.isWatched(root.pr)
        anchors.verticalCenter: parent.verticalCenter
        path: Icons.eye
        size: 14
        strokeWidth: 1.9
        color: Theme.accent
      }

      Rectangle {
        visible: root.merged
        anchors.verticalCenter: parent.verticalCenter
        height: 22
        radius: 11
        width: mergedLabel.implicitWidth + 20
        color: Theme.alpha(Theme.magenta, 0.14)

        Label {
          id: mergedLabel
          anchors.centerIn: parent
          text: "Merged"
          font.pixelSize: Style.font.body
          font.weight: Style.weight.semibold
          color: Theme.magenta
        }
      }

      Row {
        visible: root.live
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space.sm

        Glyph {
          anchors.verticalCenter: parent.verticalCenter
          kind: root.summary
          size: 13
        }

        Label {
          anchors.verticalCenter: parent.verticalCenter
          font.pixelSize: Style.font.body
          color: Theme[Github.stateTone(root.summary)]
          text: !root.tally.total ? "no checks" : root.tally.pass + "/" + (root.tally.total - root.tally.skip - root.tally.cancel)
        }
      }

      Row {
        visible: root.pr.comments > 0
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Icon {
          anchors.verticalCenter: parent.verticalCenter
          path: Icons.comment
          size: 13
          strokeWidth: 1.9
          color: Theme.faint
        }

        Label {
          anchors.verticalCenter: parent.verticalCenter
          text: String(root.pr.comments)
          font.pixelSize: Style.font.body
          color: Theme.faint
        }
      }

      Icon {
        visible: root.live
        anchors.verticalCenter: parent.verticalCenter
        path: root.expanded ? Icons.up : Icons.down
        size: 14
        strokeWidth: 2
        color: Theme.faint
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.select(root.index)
    }
  }

  Item {
    id: details
    y: root.controller.rowHeight
    width: parent.width
    height: root.expanded && loader.item ? loader.item.implicitHeight : 0
    clip: true
    visible: height > 0.5

    Behavior on height {
      NumberAnimation { duration: Style.duration(root.expanded ? 200 : 150); easing.type: Easing.OutCubic }
    }

    Rectangle {
      anchors.fill: parent
      anchors.leftMargin: 1
      anchors.rightMargin: 1
      anchors.bottomMargin: root.last ? 1 : 0
      bottomLeftRadius: root.last ? Style.radius.card - 1 : 0
      bottomRightRadius: bottomLeftRadius
      color: Theme.well
    }

    Divider {}

    Loader {
      id: loader
      y: 1
      width: parent.width
      active: root.expanded || details.height > 0.5
      opacity: root.expanded ? 1 : 0

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(root.expanded ? 220 : 100); easing.type: Easing.OutCubic }
      }

      sourceComponent: PullCard {
        controller: root.controller
        pr: root.pr
        index: root.index
        here: root.expanded
      }
    }
  }
}
