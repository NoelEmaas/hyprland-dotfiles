import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Linear.js" as Linear

Column {
  id: root

  property Controller controller: null
  property var issue: null
  property var status: null

  readonly property var store: controller.store
  readonly property var detail: issue ? store.details[issue.id] || null : null
  readonly property var project: issue ? store.projectOf(issue) : null
  readonly property bool hasDescription: detail !== null && detail.blocks.length > 0
  readonly property bool started: status !== null && (status.type === "started" || status.type === "completed")
  readonly property real propertiesWidth: 224

  width: parent ? parent.width : 0

  Item {
    width: parent.width
    height: Math.max(story.implicitHeight, facts.implicitHeight) + 36

    Column {
      id: story
      x: 18
      y: 18
      width: parent.width - 18 - root.propertiesWidth - 20
      spacing: 18

      Paragraph {
        width: parent.width
        text: root.issue ? root.issue.title : ""
        font.pixelSize: Style.font.heading
        font.weight: Style.weight.semibold
        lineHeight: 1.25
      }

      Description {
        visible: root.detail === null || root.hasDescription
        width: parent.width
        controller: root.controller
        detail: root.detail
      }

      Label {
        visible: root.detail !== null && !root.hasDescription
        text: "No description"
        color: Theme.faint
      }

      SubIssues {
        visible: root.detail !== null && root.detail.kids.length > 0
        width: parent.width
        kids: root.detail ? root.detail.kids : []
        people: root.store.people
      }

      PullRequest {
        visible: root.controller.openPr !== null && root.issue !== null && root.controller.openId === root.issue.id
        width: parent.width
        request: root.controller.openPr
        onTriggered: root.controller.openUrl(root.controller.openPr.url)
      }

      LatestComment {
        visible: root.detail !== null && !!root.detail.last
        width: parent.width
        comment: root.detail ? root.detail.last : null
        store: root.store
        now: root.controller.now
      }
    }

    Rectangle {
      x: parent.width - root.propertiesWidth
      y: 18
      width: 1
      height: parent.height - 36
      color: Theme.edge
    }

    IssueFacts {
      id: facts
      x: parent.width - 206
      y: 18
      width: 190
      issue: root.issue
      status: root.status
      project: root.project
      now: root.controller.now
    }
  }

  Rectangle {
    x: 14
    width: parent.width - 28
    height: 1
    color: Theme.edge
  }

  Item {
    width: parent.width
    height: 46

    Row {
      x: 16
      anchors.verticalCenter: parent.verticalCenter
      spacing: 20

      ActionButton {
        label: "Copy branch"
        icon: Icons.branch
        key: "B"
        onTriggered: root.controller.copy(root.issue.branch, "branch " + root.issue.branch)
      }

      ActionButton {
        label: "Copy link"
        icon: Icons.link
        key: "Y"
        onTriggered: root.controller.copy(root.issue.url, "link to " + root.issue.key)
      }

      ActionButton {
        label: "Open in Linear"
        icon: Icons.external
        key: "O"
        onTriggered: root.controller.openUrl(root.issue.url)
      }

      ActionButton {
        visible: root.status !== null && !root.started
        label: "Start"
        icon: Icons.play
        key: "W"
        onTriggered: root.controller.startWork()
      }
    }
  }
}
