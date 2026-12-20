import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property real devicePixelRatio: 1

  readonly property var picked: controller.actions[controller.index] || ({ hue: Theme.accent })

  signal faded()

  Connections {
    target: root.controller
    function onOpenedChanged() {
      if (root.controller.opened)
        keys.forceActiveFocus()
    }
  }

  MouseArea {
    anchors.fill: parent
    onClicked: root.controller.dismiss()
  }

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  BottomTab {
    id: tab
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    count: root.controller.actions.length
    picked: root.controller.index
    shown: root.controller.opened
    devicePixelRatio: root.devicePixelRatio
    restingOpacity: root.controller.armed ? 0.35 : 1
    highlightFill: Theme.alpha(root.picked.hue, root.controller.armed ? 1 : 0.15)
    highlightBorder: Theme.alpha(root.picked.hue, root.controller.armed ? 1 : 0.33)
    onFaded: root.faded()

    Repeater {
      model: root.controller.actions

      SessionButton {
        required property var modelData
        required property int index
        readonly property real centerX: tab.centerOf(index)
        x: centerX - width / 2
        y: tab.rowY - tab.liftAt(centerX)
        width: tab.slot
        height: tab.slot
        action: modelData
        picked: index === root.controller.index
        armed: root.controller.armed
        onHovered: root.controller.pick(index)
        onChosen: {
          root.controller.pick(index)
          root.controller.run()
        }
      }
    }
  }
}
