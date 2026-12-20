import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons
import "LocalSend.js" as LocalSend

Item {
  id: root

  property Controller controller: null
  property var transfer: null
  property bool good: false
  property bool live: false

  readonly property bool outgoing: LocalSend.isOutgoing(transfer)
  readonly property bool cancellable: outgoing && live

  visible: opacity > 0.01

  Behavior on opacity {
    NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
  }

  Row {
    x: 14
    y: 12
    spacing: Style.space.md

    Icon {
      anchors.verticalCenter: parent.verticalCenter
      size: 15
      strokeWidth: 1.9
      path: root.outgoing ? Icons.upload : Icons.download
      color: Theme.accent
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, root.width - 300)
      font.weight: Style.weight.medium
      text: LocalSend.liveTitle(root.transfer)
    }
  }

  Label {
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    y: 13
    font.pixelSize: Style.font.body
    color: Theme.muted
    text: LocalSend.progressText(root.transfer, root.controller.now)
  }

  Stripes {
    x: 14
    y: 38
    width: parent.width - 28
    height: 12
    radius: 4
    color: root.good ? Theme.green : Theme.accent
    progress: !root.transfer ? 0 : root.good ? 1 : root.transfer.total ? root.transfer.bytes / root.transfer.total : 0
  }

  Label {
    x: 14
    y: 58
    width: parent.width - 28 - cancel.width - 12
    font.pixelSize: Style.font.body
    color: Theme.muted
    text: LocalSend.liveDetail(root.transfer, root.controller.store.destination)
  }

  KeyHint {
    id: cancel
    visible: root.cancellable
    anchors.right: parent.right
    anchors.rightMargin: Style.space.xxl
    y: 55
    key: "Esc"
    label: "Cancel"
  }

  MouseArea {
    visible: root.cancellable
    anchors.fill: cancel
    cursorShape: Qt.PointingHandCursor
    onClicked: root.controller.store.run(["cancel"])
  }
}
