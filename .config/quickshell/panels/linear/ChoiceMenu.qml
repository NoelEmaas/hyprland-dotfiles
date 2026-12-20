import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

PopupBox {
  id: root

  property Controller controller: null
  property var list: null
  property real sheetHeight: 0

  readonly property bool priority: controller.menu === "priority"
  readonly property real anchorY: {
    const row = visible && list ? list.itemFor(controller.sel) : null
    if (!row)
      return 200
    void list.contentY
    return row.mapToItem(parent, 0, 0).y + controller.rowHeight
  }

  visible: controller.menu !== ""
  z: 20
  x: controller.side + (priority ? 250 : 40)
  y: Math.min(anchorY + 4, sheetHeight - height - 56)
  width: priority ? 196 : 210
  height: column.implicitHeight + 8

  Column {
    id: column
    x: 4
    y: 4
    width: parent.width - 8

    Item {
      width: parent.width
      height: 34

      Row {
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space.md

        Icon {
          anchors.verticalCenter: parent.verticalCenter
          path: Icons.search
          size: 13
          strokeWidth: 2
          color: Theme.faint
        }

        Label {
          anchors.verticalCenter: parent.verticalCenter
          text: root.priority ? "Change priority…" : "Change status…"
          color: Theme.faint
        }
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Theme.edge
    }

    Item {
      width: 1
      height: 4
    }

    Repeater {
      model: root.controller.menuItems

      Rectangle {
        id: choice

        required property var modelData
        required property int index

        readonly property var target: root.controller.target
        readonly property bool current: target !== null && (root.priority ? target.p : target.st) === modelData.value

        width: column.width
        height: Style.size.menuRow
        radius: 8
        color: index === root.controller.menuSel ? Theme.selected : "transparent"

        Row {
          x: 10
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space.lg

          StateMark {
            visible: !!choice.modelData.state
            anchors.verticalCenter: parent.verticalCenter
            type: choice.modelData.state ? choice.modelData.state.type : ""
            name: choice.modelData.label
            tint: choice.modelData.state ? choice.modelData.state.color : Theme.muted
          }

          PriorityMark {
            visible: choice.modelData.prio !== undefined
            anchors.verticalCenter: parent.verticalCenter
            priority: choice.modelData.prio || 0
          }

          Label {
            anchors.verticalCenter: parent.verticalCenter
            text: choice.modelData.label
          }
        }

        Row {
          anchors.right: parent.right
          anchors.rightMargin: Style.space.md
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space.lg

          Icon {
            visible: choice.current
            anchors.verticalCenter: parent.verticalCenter
            path: Icons.check
            size: 13
            strokeWidth: 2.4
          }

          KeyCap {
            anchors.verticalCenter: parent.verticalCenter
            label: root.priority ? String(choice.modelData.value) : String(choice.index + 1)
          }
        }

        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onEntered: root.controller.hoverMenu(choice.index)
          onClicked: {
            root.controller.pick(choice.index)
            root.controller.focusKeys()
          }
        }
      }
    }
  }
}
