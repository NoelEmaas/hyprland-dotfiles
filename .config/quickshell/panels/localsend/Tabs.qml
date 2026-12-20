import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null

  readonly property int receivedCount: controller.store.received.length

  width: parent.width
  height: 48

  Row {
    x: root.controller.side
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: 2
    spacing: Style.space.xs

    TabButton {
      label: "Send"
      current: root.controller.tab === "send" && !root.controller.devicesOpen
      onClicked: root.controller.showTab("send")
    }

    TabButton {
      label: "Received"
      count: root.receivedCount > 0 ? String(root.receivedCount) : ""
      current: root.controller.tab === "received" && !root.controller.devicesOpen
      onClicked: root.controller.showTab("received")
    }
  }

  Row {
    anchors.right: parent.right
    anchors.rightMargin: root.controller.side + 10
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: 2
    spacing: Style.space.lg

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: "Allow receiving"
      font.pixelSize: Style.font.body
      color: Theme.muted
    }

    ReceiveSwitch {
      anchors.verticalCenter: parent.verticalCenter
      checked: root.controller.store.receivingOn
      onToggled: root.controller.store.run(["receive", root.controller.store.receivingOn ? "off" : "on"])
    }
  }
}
