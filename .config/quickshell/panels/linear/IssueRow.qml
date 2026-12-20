import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null
  property int groupIndex: 0
  property int count: 0
  property bool inCard: false

  readonly property var issue: modelData
  readonly property int navIndex: controller.nav.findIndex(stop => stop.g === groupIndex && stop.i === index)
  readonly property bool selected: navIndex === controller.sel
  readonly property bool expanded: controller.openId === issue.id
  readonly property bool first: index === 0 && !inCard
  readonly property bool last: index === count - 1
  readonly property real headRoom: first ? 34 : 0
  readonly property var status: controller.store.stateOf(issue)
  readonly property bool canceled: status.type === "canceled"

  width: parent ? parent.width : 0
  height: controller.rowHeight + details.height

  Rectangle {
    visible: root.index > 0
    z: 2
    width: parent.width
    height: 1
    color: root.inCard ? Theme.solidEdge : Theme.edge
  }

  Item {
    width: parent.width
    height: root.controller.rowHeight

    Rectangle {
      visible: root.selected || root.expanded
      anchors.fill: parent
      anchors.margins: 1
      anchors.bottomMargin: root.last && !root.expanded ? 1 : 0
      topLeftRadius: root.first ? Style.radius.card - 1 : 0
      topRightRadius: topLeftRadius
      bottomLeftRadius: root.last && !root.expanded ? Style.radius.card - 1 : 0
      bottomRightRadius: bottomLeftRadius
      color: Theme.selected
    }

    PriorityMark {
      id: priority
      x: 15
      anchors.verticalCenter: parent.verticalCenter
      priority: root.issue.p
    }

    MatchMark {
      label: key
      query: root.controller.searching ? root.controller.query : ""
    }

    MatchMark {
      label: title
      query: root.controller.searching ? root.controller.query : ""
    }

    Label {
      id: key
      anchors.left: priority.right
      anchors.leftMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      width: Math.max(64, implicitWidth)
      elide: Text.ElideNone
      text: root.issue.key
      font.family: Theme.mono
      font.pixelSize: Style.font.body
      color: Theme.faint
    }

    Label {
      id: title
      anchors.left: key.right
      anchors.leftMargin: Style.space.xl
      anchors.right: trailing.left
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      text: root.issue.title
      font.pixelSize: Style.font.title
      font.weight: Style.weight.semibold
      font.strikeout: root.canceled
      color: root.canceled ? Theme.faint : Theme.text
    }

    Row {
      id: trailing
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xxl
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xl

      Repeater {
        model: root.issue.labels.slice(0, 2)

        Tag {
          required property var modelData
          anchors.verticalCenter: parent.verticalCenter
          name: modelData.name
          dot: modelData.color
        }
      }

      StateMark {
        visible: root.controller.groupBy !== "status" || root.controller.searching
        anchors.verticalCenter: parent.verticalCenter
        type: root.status.type
        name: root.status.name
        tint: root.status.color
      }

      Avatar {
        anchors.verticalCenter: parent.verticalCenter
        person: root.controller.store.people[root.issue.who] || null
        assigned: !!root.issue.who
      }

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        path: root.expanded ? Icons.down : Icons.right
        size: 14
        strokeWidth: 2
        color: Theme.faint
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: root.controller.select(root.navIndex)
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

    Rectangle {
      width: parent.width
      height: 1
      color: Theme.edge
    }

    Loader {
      id: loader
      y: 1
      width: parent.width
      active: root.expanded || details.height > 0.5
      opacity: root.expanded ? 1 : 0

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(root.expanded ? 220 : 100); easing.type: Easing.OutCubic }
      }

      sourceComponent: IssueCard {
        controller: root.controller
        issue: root.issue
        status: root.status
      }
    }
  }
}
