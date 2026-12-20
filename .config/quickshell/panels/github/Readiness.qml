import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Github.js" as Github

Item {
  id: root

  property Controller controller: null
  property var pr: null
  property int index: 0

  readonly property var info: Github.readiness(pr, controller.now)
  readonly property var plan: Github.mergePlan(pr, controller.repo)
  readonly property var tally: Github.counts(pr)

  width: parent ? parent.width : 0
  height: 62

  Ring {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    visible: root.info.ring
    parts: Github.ringParts(root.pr)
  }

  Rectangle {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    visible: !root.info.ring
    width: 28
    height: 28
    radius: 14
    color: root.info.ring ? "transparent" : Theme[root.info.tone]

    Icon {
      anchors.centerIn: parent
      path: root.info.ring ? "" : Icons[root.info.disc]
      size: 15
      strokeWidth: 2.8
      color: Theme.onColor
    }
  }

  Column {
    anchors.left: parent.left
    anchors.leftMargin: 54
    anchors.right: actions.left
    anchors.rightMargin: Style.space.xl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxs

    Label {
      width: parent.width
      text: root.info.title
      font.pixelSize: Style.font.title
      font.weight: Style.weight.semibold
    }

    Label {
      width: parent.width
      text: root.info.sub
      font.pixelSize: Style.font.body
      color: Theme.faint
    }
  }

  Row {
    id: actions
    visible: root.controller.mode === "checks"
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.md

    Button {
      visible: root.pr.canUpdate === true
      label: root.pr.draft ? "Ready for review" : "Convert to draft"
      key: "D"
      onTriggered: root.controller.toggleDraftAt(root.index)
    }

    Button {
      visible: root.tally.fail > 0 && root.controller.store.canWrite
      label: "Rerun failed"
      key: "⇧R"
      onTriggered: root.controller.rerunFailed()
    }

    Button {
      label: root.plan.auto ? "Merge when ready" : "Merge"
      key: "M"
      off: !root.plan.ok
      onTriggered: root.controller.startMergeAt(root.index)
    }
  }
}
