import QtQuick
import qs.core
import qs.ui
import "Linear.js" as Linear

Column {
  id: root

  property var issue: null
  property var status: null
  property var project: null
  property double now: Date.now()

  readonly property bool hasEstimate: issue !== null && issue.est !== null && issue.est !== undefined

  PropertyRow {
    name: "Status"
    value: root.status ? root.status.name : ""
    key: "S"

    StateMark {
      type: root.status ? root.status.type : ""
      name: root.status ? root.status.name : ""
      tint: root.status ? root.status.color : Theme.muted
      size: 13
    }
  }

  PropertyRow {
    name: "Priority"
    value: root.issue ? Linear.priorityNames[root.issue.p] : ""
    key: "P"

    PriorityMark {
      priority: root.issue ? root.issue.p : 0
    }
  }

  PropertyRow {
    visible: root.project !== null
    name: "Project"
    value: root.project ? root.project.name : ""
  }

  PropertyRow {
    visible: root.issue !== null && !!root.issue.cyc
    name: "Cycle"
    value: root.issue && root.issue.cycN ? "Cycle " + root.issue.cycN : ""
  }

  PropertyRow {
    visible: root.hasEstimate
    name: "Estimate"
    value: root.hasEstimate ? root.issue.est + (root.issue.est === 1 ? " point" : " points") : ""
  }

  PropertyRow {
    visible: root.issue !== null && !!root.issue.due
    name: "Due"
    value: root.issue ? Linear.dueText(root.issue.due, root.now, Qt.locale()) : ""
  }

  PropertyRow {
    visible: root.issue !== null && !!root.issue.parent
    name: "Parent"
    value: root.issue ? root.issue.parent || "" : ""
  }

  Item {
    visible: root.issue !== null && root.issue.labels.length > 0
    width: root.width
    height: visible ? labels.implicitHeight + 12 : 0

    Label {
      y: 7
      width: 66
      text: "Labels"
      font.pixelSize: Style.font.body
      color: Theme.faint
    }

    Flow {
      id: labels
      x: 70
      y: 6
      width: root.width - 70
      spacing: Style.space.sm

      Repeater {
        model: root.issue ? root.issue.labels : []

        Row {
          required property var modelData

          height: 20
          spacing: Style.space.sm

          Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 7
            height: 7
            radius: 3.5
            color: parent.modelData.color
          }

          Label {
            anchors.verticalCenter: parent.verticalCenter
            text: parent.modelData.name
          }
        }
      }
    }
  }
}
