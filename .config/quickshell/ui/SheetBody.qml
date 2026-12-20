import QtQuick
import qs.core

Item {
  id: root

  property real contentWidth: 680
  property real contentHeight: 0
  property real enter: 1
  property bool exiting: false
  property real devicePixelRatio: 1
  default property alias content: card.data

  readonly property alias card: card

  signal outsideClicked()

  Rectangle {
    anchors.fill: parent
    anchors.topMargin: Style.size.bar + 2
    color: Theme.shade(0.3)
    opacity: root.enter
  }

  MouseArea {
    anchors.fill: parent
    onClicked: root.outsideClicked()
  }

  Item {
    id: drop
    anchors.fill: parent
    anchors.topMargin: Style.size.bar
    clip: true
    opacity: root.exiting ? root.enter : Math.min(1, root.enter * 1.6)
    layer.enabled: root.enter < 0.999

    Item {
      id: card
      width: Math.min(root.contentWidth, root.width - 40)
      height: root.contentHeight + 1
      anchors.horizontalCenter: parent.horizontalCenter
      y: 1 - (root.exiting ? 12 : 16) * (1 - root.enter)

      Behavior on height {
        enabled: root.enter > 0.99
        NumberAnimation { duration: Style.duration(Style.motion.base); easing.type: Easing.OutCubic }
      }

      SheetShape {
        z: -1
        bodyWidth: card.width
        bodyHeight: card.height
        devicePixelRatio: root.devicePixelRatio
      }

      MouseArea {
        z: -1
        anchors.fill: parent
      }
    }
  }
}
