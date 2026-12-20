import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons
import "../../services/bluetooth/Bluetooth.js" as Bt

GroupRow {
  id: root

  property Controller controller: null
  property var row: ({})

  readonly property var cursor: controller.cursor
  readonly property string stop: controller.rowStop(row)
  readonly property bool isGroup: !!row.groupKey
  readonly property bool nearby: !row.connected && !row.paired
  readonly property string pending: isGroup ? "" : controller.actions.pendingFor(row.address)
  readonly property var kind: Bt.deviceKind(row.icon, Icons)
  readonly property bool lead: row.connected === true
  readonly property bool pointed: mouse.containsMouse || forget.containsMouse
  readonly property bool forgettable: row.paired === true && !isGroup && pending === ""
  readonly property string subline: pending !== "" && lead ? Bt.pendingLabel(pending)
    : lead ? kind.label
    : row.showAddress ? row.address
    : ""
  readonly property string trailing: pending !== "" && !lead ? Bt.pendingLabel(pending)
    : !lead && !nearby && cursor.on(stop, 0) ? "Connect"
    : ""

  implicitHeight: subline !== "" ? 52 : 44
  dividerInset: lead ? 52 : isGroup ? 0 : 40
  hasCursor: cursor.on(stop, 0)

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onContainsMouseChanged: if (containsMouse) root.cursor.point(root.stop, 0)
    onClicked: root.controller.activateRow(root.row)
  }

  Rectangle {
    id: tile
    visible: root.lead
    x: 12
    width: Style.size.tileSmall
    height: Style.size.tileSmall
    radius: Style.radius.tileSmall
    anchors.verticalCenter: parent.verticalCenter
    color: Theme.soft

    Icon {
      anchors.centerIn: parent
      path: root.kind.icon
      size: 16
      strokeWidth: 1.75
      color: Theme.accent
    }
  }

  Icon {
    visible: !root.lead
    x: 12
    anchors.verticalCenter: parent.verticalCenter
    path: root.isGroup ? Icons.bluetooth : root.kind.icon
    size: 16
    strokeWidth: 1.75
    color: root.nearby ? Theme.muted : Theme.text
  }

  Column {
    anchors.left: parent.left
    anchors.leftMargin: root.lead ? 52 : 40
    anchors.right: trail.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter

    Label {
      width: parent.width
      text: root.row.name
      font.weight: Style.weight.medium
    }

    Label {
      visible: root.subline !== ""
      width: parent.width
      text: root.subline
      color: root.pending !== "" ? Theme.accent : Theme.muted
      font.pixelSize: Style.font.body
    }
  }

  Row {
    id: trail
    anchors.right: parent.right
    anchors.rightMargin: Style.space.md
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.md

    Label {
      visible: root.trailing !== ""
      anchors.verticalCenter: parent.verticalCenter
      text: root.trailing
      color: root.pending !== "" ? Theme.accent : Theme.muted
      font.pixelSize: Style.font.body
    }

    BatteryMark {
      visible: root.lead && root.row.batteryAvailable && !forget.visible
      anchors.verticalCenter: parent.verticalCenter
      level: root.row.battery || 0
    }

    Label {
      visible: root.isGroup
      anchors.verticalCenter: parent.verticalCenter
      text: `${root.row.groupCount}`
      color: Theme.muted
      font.pixelSize: Style.font.body
    }

    Icon {
      visible: root.isGroup
      anchors.verticalCenter: parent.verticalCenter
      path: Bt.glyphs.chevronDown
      size: 14
      strokeWidth: 2
      color: Theme.muted
      rotation: root.row.expanded ? 180 : 0

      Behavior on rotation {
        NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.OutCubic }
      }
    }

    PairButton {
      visible: root.nearby && !root.isGroup && root.pending === ""
      anchors.verticalCenter: parent.verticalCenter
      text: "Pair"
      onHovered: root.cursor.point(root.stop, 0)
      onClicked: root.controller.actions.connect(root.row)
    }

    GlyphButton {
      id: forget
      visible: root.forgettable && (root.pointed || root.cursor.on(root.stop, 0) || root.cursor.on(root.stop, 1))
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: Style.size.control
      implicitHeight: Style.size.control
      iconSize: 14
      iconPath: Icons.close
      iconColor: Theme.red
      hasCursor: root.cursor.on(root.stop, 1)
      onHovered: root.cursor.point(root.stop, 1)
      onClicked: root.controller.actions.forget(root.row)
    }
  }
}
