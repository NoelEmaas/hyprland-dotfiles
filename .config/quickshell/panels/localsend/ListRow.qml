import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  required property var modelData
  required property int index
  property Controller controller: null

  readonly property var row: modelData
  readonly property bool current: index === controller.sel
  readonly property bool picked: !!row.path && controller.picked[row.path] === true
  readonly property real rowTop: heading.height
  readonly property bool chosen: row.kind === "device" && controller.device !== null && row.fingerprint === controller.device.fingerprint
  readonly property string headingNote: row.headerRight
    || (controller.tab === "received" && !controller.devicesOpen && index === 0 ? "Saves to " + controller.store.destination + " · O opens it" : "")

  width: parent ? parent.width : 0
  height: heading.height + controller.rowHeight
  opacity: controller.picking && !controller.ready && controller.store.alive ? 0.5 : 1

  Item {
    id: heading
    visible: !!root.row.header
    width: parent.width
    height: visible ? 34 : 0

    SectionLabel {
      anchors.left: parent.left
      anchors.leftMargin: Style.space.lg
      anchors.bottom: parent.bottom
      anchors.bottomMargin: Style.space.sm
      text: root.row.header || ""
    }

    Label {
      anchors.right: parent.right
      anchors.rightMargin: Style.space.lg
      anchors.bottom: parent.bottom
      anchors.bottomMargin: Style.space.sm
      font.pixelSize: Style.font.small
      color: Theme.faint
      text: root.headingNote
    }
  }

  Item {
    y: heading.height
    width: parent.width
    height: root.controller.rowHeight

    RaisedTile {
      visible: root.current
      anchors.fill: parent
      radius: Style.radius.row
    }

    PickBox {
      id: pickBox
      visible: root.controller.pickedCount > 0 && root.controller.picking
      x: 10
      anchors.verticalCenter: parent.verticalCenter
      checked: root.picked
      opacity: root.row.pickable ? 1 : 0.25
    }

    KindTile {
      id: tile
      anchors.left: pickBox.visible ? pickBox.right : parent.left
      anchors.leftMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      icon: root.row.icon
      iconColor: root.row.kind === "device" && root.row.online ? Theme.green : Theme.text
    }

    Item {
      anchors.left: tile.right
      anchors.leftMargin: Style.space.xl
      anchors.right: trail.left
      anchors.rightMargin: Style.space.xl
      anchors.verticalCenter: parent.verticalCenter
      height: 20

      Label {
        id: title
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, parent.width * 0.62)
        text: root.row.title
        font.weight: Style.weight.medium
      }

      Label {
        anchors.left: title.right
        anchors.leftMargin: Style.space.md
        anchors.right: parent.right
        anchors.baseline: title.baseline
        text: root.row.sub || ""
        font.pixelSize: Style.font.body
        color: Theme.muted
      }
    }

    Item {
      id: trail
      anchors.right: parent.right
      anchors.rightMargin: Style.space.lg
      anchors.verticalCenter: parent.verticalCenter
      width: root.row.thumb ? 34 : root.row.key ? keyCap.width : root.chosen ? 14 : 0
      height: 24

      Rectangle {
        visible: !!root.row.thumb
        anchors.fill: parent
        radius: Style.radius.chip
        color: Theme.group
        clip: true

        Image {
          anchors.fill: parent
          source: root.row.thumb || ""
          sourceSize.width: 68
          sourceSize.height: 48
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
        }
      }

      KeyCap {
        id: keyCap
        visible: !root.row.thumb && !!root.row.key
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        label: root.row.key || ""
      }

      Icon {
        visible: root.chosen
        anchors.centerIn: parent
        path: Icons.check
        size: 14
        strokeWidth: 2
        color: Theme.accent
      }
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      onPositionChanged: root.controller.hover(root.index)
      onClicked: mouse => root.controller.click(root.index, mouse)
    }
  }
}
