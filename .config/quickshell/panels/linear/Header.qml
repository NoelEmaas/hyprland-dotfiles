import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "Linear.js" as Linear

Item {
  id: root

  property Controller controller: null

  readonly property var store: controller.store
  readonly property bool connected: store.hasKey === true
  readonly property bool showCycle: store.cycle !== null && !controller.reading && connected
  readonly property string title: controller.reading && controller.openIssue ? controller.openIssue.title
    : store.hasKey === false ? "Linear"
    : store.allTeams ? "All teams"
    : store.team ? store.team.name : "Linear"
  readonly property string subtitle: controller.reading && controller.openIssue
    ? controller.openIssue.key + " · description" + (controller.openDetail && controller.openDetail.summary ? " · " + controller.openDetail.summary : "")
    : controller.subtitle

  width: parent.width
  height: 74

  Rectangle {
    x: root.controller.side
    y: 14
    width: parent.width - root.controller.side * 2
    height: 60
    radius: Style.radius.card
    color: Theme.tint(0.035)
    border.width: 1
    border.color: Theme.tint(0.07)

    Item {
      id: tile
      x: 12
      anchors.verticalCenter: parent.verticalCenter
      width: Style.size.tileLarge
      height: Style.size.tileLarge

      RaisedTile {
        anchors.fill: parent
        radius: Style.radius.tileLarge
        hot: mouse.containsMouse
      }

      Icon {
        anchors.centerIn: parent
        size: 16
        strokeWidth: 2
        path: root.controller.reading ? Icons.description : Icons.team
        color: root.store.team && !root.controller.reading ? root.store.team.color : Theme.text
      }
    }

    Column {
      anchors.left: tile.right
      anchors.leftMargin: Style.space.xl
      anchors.right: trailing.left
      anchors.rightMargin: 16
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xxs

      Row {
        width: parent.width

        Label {
          visible: !root.controller.reading
          text: root.store.me && root.store.me.org ? root.store.me.org + " / " : ""
          font.pixelSize: Style.font.title
          font.weight: Style.weight.medium
          color: Theme.faint
        }

        Label {
          width: Math.min(implicitWidth, parent.width - 10)
          text: root.title
          font.pixelSize: Style.font.title
          font.weight: Style.weight.semibold
        }
      }

      Skeleton {
        visible: !root.controller.reading && root.subtitle === "" && root.store.hasKey !== false
        y: 4
        width: 150
        height: 8
        radius: Style.radius.line
      }

      Label {
        visible: text !== ""
        width: parent.width
        font.pixelSize: Style.font.body
        color: root.store.error && root.store.issues.length === 0 ? Theme.red : Theme.muted
        text: root.subtitle
      }
    }

    Row {
      id: trailing
      anchors.right: parent.right
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xl

      Chip {
        visible: root.showCycle
        anchors.verticalCenter: parent.verticalCenter
        text: Linear.cycleText(root.store.cycle, root.controller.now)
        progress: root.store.cycle ? root.store.cycle.progress : 0
      }

      Rectangle {
        visible: root.showCycle
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 20
        color: Theme.tint(0.1)
      }

      KeyHint {
        visible: root.connected
        anchors.verticalCenter: parent.verticalCenter
        key: root.controller.reading ? "Esc" : "T"
        label: root.controller.reading ? "Back to the issue" : "Switch team"
      }
    }

    MouseArea {
      id: mouse
      anchors.fill: parent
      enabled: root.connected
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: {
        if (root.controller.reading)
          root.controller.stopReading()
        else if (root.controller.picking)
          root.controller.closePicker()
        else
          root.controller.openPicker()
      }
    }
  }
}
