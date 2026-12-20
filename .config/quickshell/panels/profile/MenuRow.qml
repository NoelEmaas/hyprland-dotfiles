import QtQuick
import qs.core
import qs.ui
import "../../ui/Icons.js" as Icons

Item {
  id: root

  property var item: ({})
  property Controller controller: null
  property bool lit: false

  readonly property bool isSep: item.kind === "sep"
  readonly property bool isOpt: item.kind === "opt"
  readonly property bool danger: item.kind === "shutdown"
  readonly property bool chosen: isOpt && controller.shownMode === item.key
  readonly property bool opens: item.kind === "nav" || item.kind === "mode"

  signal hovered()
  signal triggered()

  height: isSep ? 13 : isOpt ? controller.optRow : 36
  visible: !isOpt || controller.optRow > 0
  opacity: isOpt ? controller.modeProgress : 1
  clip: isOpt

  Rectangle {
    visible: root.isSep
    anchors.verticalCenter: parent.verticalCenter
    x: 4
    width: parent.width - 8
    height: 1
    color: Theme.divider
  }

  RaisedTile {
    visible: !root.isSep && opacity > 0
    anchors.fill: parent
    radius: 10
    opacity: root.lit ? 1 : 0

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.instant); easing.type: Easing.OutCubic }
    }
  }

  Row {
    visible: !root.isSep
    anchors.verticalCenter: parent.verticalCenter
    x: root.isOpt ? 37 : 10
    spacing: root.isOpt ? 9 : 12

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: root.item.icon || ""
      size: root.isOpt ? 13 : 15
      strokeWidth: 1.8
      color: root.danger ? Theme.red : root.chosen ? Theme.text : Theme.muted
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.danger && root.controller.confirmShutdown ? "Click again to shut down" : (root.item.label || "")
      color: root.danger ? Theme.red : Theme.text
      font.weight: Style.weight.medium
    }
  }

  Row {
    visible: root.opens
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right
    anchors.rightMargin: Style.space.md
    spacing: Style.space.sm

    Label {
      anchors.verticalCenter: parent.verticalCenter
      visible: text !== ""
      text: root.item.kind === "mode" ? root.controller.modeLabel : ""
      color: Theme.muted
      font.pixelSize: Style.font.body
    }

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      path: Icons.chevron
      size: 14
      strokeWidth: 1.8
      color: Theme.muted
      rotation: root.item.kind === "mode" && root.controller.modeOpen ? 90 : 0

      Behavior on rotation {
        NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
      }
    }
  }

  Icon {
    visible: root.chosen
    anchors.verticalCenter: parent.verticalCenter
    anchors.right: parent.right
    anchors.rightMargin: Style.space.lg
    path: Icons.check
    size: 14
    strokeWidth: 2
    color: Theme.accent
  }

  MouseArea {
    visible: !root.isSep
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: root.hovered()
    onClicked: root.triggered()
  }
}
