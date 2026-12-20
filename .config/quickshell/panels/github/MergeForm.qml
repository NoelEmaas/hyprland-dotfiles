import QtQuick
import qs.core
import qs.ui
import "Github.js" as Github

Column {
  id: root

  property Controller controller: null
  property var pr: null

  readonly property bool sameRepo: controller.sameRepo(pr)
  readonly property bool githubDeletes: controller.repo !== null && controller.repo.deleteOnMerge

  width: parent ? parent.width : 0

  Divider {}

  Column {
    width: parent.width
    topPadding: Style.space.md
    bottomPadding: Style.space.md

    FormRow {
      label: "Method"

      MethodPicker {
        anchors.verticalCenter: parent.verticalCenter
        controller: root.controller
      }
    }

    FormRow {
      visible: root.controller.method !== "rebase"
      height: visible ? 42 : 0
      label: "Commit title"

      TitleField {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        controller: root.controller
      }
    }

    FormRow {
      label: "Branch"

      Label {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 56
        color: root.controller.formFocus === "branch" ? Theme.text : Theme.muted
        text: !root.sameRepo ? root.pr.head + " is on a fork; it stays"
          : root.githubDeletes ? "GitHub deletes " + root.pr.head + " afterwards"
          : "Delete " + root.pr.head + " afterwards"
      }

      Switch {
        visible: root.sameRepo
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        on: root.controller.deleteBranch
        opacity: root.githubDeletes ? 0.5 : 1
        onToggled: root.controller.focusBranch(!root.githubDeletes)
      }
    }
  }

  Divider {}

  ConfirmBar {
    title: root.controller.mergeAuto ? `Merge #${root.pr.n} once the checks pass?` : `Merge #${root.pr.n} into ${root.pr.base}?`
    note: Github.mergeNote(root.pr, root.controller.method, root.controller.mergeAuto)

    KeyHint {
      anchors.verticalCenter: parent.verticalCenter
      key: "Esc"
      label: "Cancel"
    }

    Button {
      anchors.verticalCenter: parent.verticalCenter
      primary: true
      label: root.controller.mergeAuto ? "Merge when ready" : "Merge"
      key: "↵"
      onTriggered: root.controller.confirmMerge()
    }
  }
}
