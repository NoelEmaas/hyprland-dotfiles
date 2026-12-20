import QtQuick
import qs.core
import qs.ui
import "../../services/network/Network.js" as Net

GroupRow {
  id: root

  property Controller controller: null
  property var row: ({})

  readonly property var actions: controller.actions
  readonly property string stop: controller.rowStop(row)
  readonly property bool locked: Net.requiresCredentials(row.security)
  readonly property bool forgettable: Net.canForget(row)
  readonly property bool working: actions.busy && actions.ssid === row.ssid
  readonly property bool failed: actions.failure !== "" && actions.failedSsid === row.ssid
  readonly property bool prompting: controller.promptSsid === row.ssid
  readonly property bool portalWarning: row.connected && controller.store.kind === "wifi" && controller.store.hasPortal
  readonly property string status: {
    if (prompting)
      return ""
    if (working)
      return actions.kind === "connect" ? "Connecting…" : actions.kind === "disconnect" ? "Disconnecting…" : "Forgetting…"
    if (failed)
      return actions.failure
    if (portalWarning)
      return "Sign-in required"
    if (row.connected)
      return "Connected"
    return locked ? "" : "Open"
  }
  readonly property color statusColor: failed ? Theme.red : portalWarning ? Theme.yellow : working ? Theme.text : Theme.muted
  readonly property color barColor: failed ? Theme.red : portalWarning ? Theme.yellow : row.connected ? Theme.accent : Theme.text

  implicitHeight: 44 + (prompting ? prompt.implicitHeight + 12 : 0)
  clip: true
  active: row.connected
  hasCursor: controller.cursor.on(stop, 0)

  Behavior on implicitHeight {
    NumberAnimation { duration: Style.duration(root.prompting ? Style.motion.medium : Style.motion.fast); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
  }

  MouseArea {
    id: mouse
    width: parent.width
    height: Style.size.row
    hoverEnabled: true
    enabled: !root.actions.busy
    cursorShape: root.prompting ? Qt.ArrowCursor : Qt.PointingHandCursor
    onContainsMouseChanged: if (containsMouse) root.controller.cursor.point(root.stop, 0)
    onClicked: if (!root.prompting) root.controller.activateRow(root.row)
  }

  Item {
    x: 12
    width: parent.width - 24
    height: Style.size.row

    SignalBars {
      id: bars
      anchors.verticalCenter: parent.verticalCenter
      bars: Net.signalBars(root.row.signal)
      color: root.barColor
    }

    Label {
      anchors.left: bars.right
      anchors.leftMargin: Style.space.xl
      anchors.right: note.visible ? note.left : action.visible ? action.left : parent.right
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      text: root.row.ssid || "Hidden"
      font.weight: Style.weight.medium
    }

    Label {
      id: note
      visible: text !== ""
      anchors.right: action.visible ? action.left : parent.right
      anchors.rightMargin: action.visible ? 8 : 0
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, 150)
      text: root.status
      color: root.statusColor
      font.pixelSize: Style.font.body
    }

    ForgetAction {
      id: action
      anchors.right: parent.right
      anchors.rightMargin: -4
      anchors.verticalCenter: parent.verticalCenter
      locked: root.locked
      forgettable: root.forgettable
      focused: root.controller.cursor.on(root.stop, 1)
      enabledNow: !root.actions.busy
      onHovered: root.controller.cursor.point(root.stop, 1)
      onForgot: root.controller.forgetRow(root.row)
    }
  }

  PassphrasePrompt {
    id: prompt
    x: 42
    y: 44
    width: parent.width - 54
    controller: root.controller
    open: root.prompting
    enterprise: Net.isEnterprise(root.row.security)
    busy: root.working
    failed: root.failed
  }
}
