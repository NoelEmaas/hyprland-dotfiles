import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property real devicePixelRatio: 1

  readonly property alias hitArea: tab.hitArea
  readonly property var picked: controller.items[controller.index] || null

  signal faded()

  Connections {
    target: root.controller
    function onOpenedChanged() {
      if (root.controller.opened)
        keys.forceActiveFocus()
    }
  }

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
    Keys.onReleased: event => {
      if (root.controller.handleKeyRelease(event))
        event.accepted = true
    }
  }

  BottomTab {
    id: tab
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    count: root.controller.items.length
    slot: root.controller.tileSize
    gap: root.controller.gap
    bottomPad: 32
    picked: root.controller.index
    shown: root.controller.shown
    devicePixelRatio: root.devicePixelRatio
    onFaded: root.faded()

    Repeater {
      model: root.controller.items

      Item {
        id: tile

        required property var modelData
        required property int index
        readonly property real centerX: tab.centerOf(index)

        x: centerX - width / 2
        y: tab.rowY - tab.liftAt(centerX)
        width: tab.slot
        height: tab.slot

        AppIcon {
          anchors.centerIn: parent
          size: Math.round(tab.slot * 0.6)
          appId: tile.modelData.appId
        }

        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onEntered: root.controller.pick(tile.index)
          onClicked: {
            root.controller.pick(tile.index)
            root.controller.commit()
          }
        }
      }
    }

    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      y: tab.rowY + tab.slot + 9
      width: Math.min(implicitWidth, tab.tabRight - tab.tabLeft - 12)
      horizontalAlignment: Text.AlignHCenter
      text: root.picked ? root.picked.app : ""
      color: Theme.muted
      font.pixelSize: Style.font.body
      font.weight: Style.weight.medium
    }
  }
}
