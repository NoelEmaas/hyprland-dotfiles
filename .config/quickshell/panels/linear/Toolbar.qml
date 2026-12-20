import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property bool searchShown: controller.searchOn && controller.tab === "issues"
  readonly property string groupLabel: ({ status: "Status", project: "Project", priority: "Priority" })[controller.groupBy]

  function focusSearch() {
    search.focusField()
  }

  function clearSearch() {
    search.clear()
  }

  visible: store.hasKey !== false && !controller.reading
  width: parent.width
  height: visible ? 52 : 0

  Row {
    id: tabs
    x: root.controller.side
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: 2
    spacing: Style.space.xs

    Repeater {
      model: root.controller.tabs

      Item {
        id: tab

        required property var modelData

        readonly property bool active: root.controller.tab === modelData.id
        readonly property int count: modelData.id === "inbox" ? root.store.inbox.length : root.store.openIssues.length

        height: Style.size.tab
        width: label.implicitWidth + 24

        RaisedTile {
          visible: tab.active
          anchors.fill: parent
          radius: Style.radius.tab
          hot: mouse.containsMouse
        }

        Row {
          id: label
          anchors.centerIn: parent
          spacing: Style.space.sm

          Label {
            text: tab.modelData.label
            font.weight: Style.weight.medium
            color: tab.active || mouse.containsMouse ? Theme.text : Theme.muted
          }

          Label {
            text: String(tab.count)
            font.pixelSize: Style.font.body
            color: Theme.faint
          }

          Rectangle {
            visible: tab.modelData.id === "inbox" && tab.count > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 6
            height: 6
            radius: 3
            color: Theme.accent
          }
        }

        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.controller.showTab(tab.modelData.id)
        }
      }
    }
  }

  SearchField {
    id: search
    visible: root.searchShown
    controller: root.controller
    anchors.left: tabs.right
    anchors.leftMargin: Style.space.xl
    anchors.right: parent.right
    anchors.rightMargin: root.controller.side
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: 2
  }

  Row {
    visible: root.controller.tab !== "inbox" && !root.controller.searchOn
    anchors.right: parent.right
    anchors.rightMargin: root.controller.side
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: 2
    spacing: Style.space.md

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      height: Style.size.control
      radius: Style.radius.control
      width: grouping.implicitWidth + 20
      color: "transparent"
      border.width: 1
      border.color: Theme.tint(0.09)

      Row {
        id: grouping
        anchors.centerIn: parent
        spacing: 7

        Icon {
          anchors.verticalCenter: parent.verticalCenter
          path: Icons.group
          size: 13
          strokeWidth: 2
          color: Theme.faint
        }

        Label {
          anchors.verticalCenter: parent.verticalCenter
          text: "Group by"
          font.pixelSize: Style.font.body
          color: Theme.faint
        }

        Label {
          anchors.verticalCenter: parent.verticalCenter
          text: root.groupLabel
          font.pixelSize: Style.font.body
          font.weight: Style.weight.semibold
        }
      }

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          root.controller.nextGroup()
          root.controller.focusKeys()
        }
      }
    }

    KeyCap {
      anchors.verticalCenter: parent.verticalCenter
      label: "G"
    }
  }
}
