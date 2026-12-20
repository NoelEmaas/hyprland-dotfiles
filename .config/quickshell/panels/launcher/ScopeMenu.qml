import QtQuick
import QtQuick.Effects
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property real reveal: controller.menuOpen ? 1 : 0

  readonly property var counts: ({
    "": "",
    apps: root.controller.bySection.apps.length,
    theme: root.controller.bySection.theme.length,
    capture: root.controller.bySection.capture.length,
    toggle: root.controller.bySection.toggle.length,
    keybindings: root.controller.bySection.keybindings.length,
    system: root.controller.bySection.system.length
  })

  width: 280
  height: column.implicitHeight + 12
  visible: reveal > 0.01
  opacity: reveal
  transform: Translate { y: -6 * (1 - root.reveal) }

  Behavior on reveal {
    NumberAnimation {
      duration: Style.duration(root.controller.menuOpen ? 190 : 130)
      easing.type: Easing.Bezier
      easing.bezierCurve: Style.easeOut
    }
  }

  RectangularShadow {
    anchors.fill: card
    radius: card.radius
    blur: 24
    offset.y: 8
    color: Theme.shade(0.4)
  }

  Rectangle {
    id: card
    anchors.fill: parent
    radius: 14
    color: Theme.light ? Theme.popup : Theme.raised
    border.width: 1
    border.color: Theme.tint(0.1)
  }

  Column {
    id: column
    x: 6
    y: 6
    width: parent.width - 12

    Repeater {
      model: root.controller.scopes

      Column {
        id: entry

        required property var modelData
        required property int index

        width: column.width

        Item {
          width: parent.width
          height: Style.size.menuRow

          RaisedTile {
            anchors.fill: parent
            visible: root.controller.menuCursor === entry.index
            radius: Style.radius.menuRow
            inset: 2
          }

          Icon {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            path: entry.modelData.icon
            size: 15
            color: root.controller.scope === entry.modelData.id ? Theme.accent : Theme.muted
          }

          Label {
            x: 34
            anchors.verticalCenter: parent.verticalCenter
            text: entry.modelData.label
            color: root.controller.scope === entry.modelData.id ? Theme.accent : Theme.text
          }

          Icon {
            anchors.right: parent.right
            anchors.rightMargin: Style.space.lg
            anchors.verticalCenter: parent.verticalCenter
            visible: root.controller.scope === entry.modelData.id
            path: "M5 12l5 5L20 7"
            size: 13
            color: Theme.accent
          }

          Label {
            anchors.right: parent.right
            anchors.rightMargin: Style.space.lg
            anchors.verticalCenter: parent.verticalCenter
            visible: root.controller.scope !== entry.modelData.id
            text: String(root.counts[entry.modelData.id] || "")
            color: Theme.faint
            font.pixelSize: Style.font.body
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: root.controller.hoverMenu(entry.index)
            onClicked: root.controller.setScope(entry.modelData.id)
          }
        }

        Rectangle {
          visible: entry.index === 0
          x: 8
          width: parent.width - 16
          height: visible ? 9 : 0
          color: "transparent"

          Rectangle {
            anchors.centerIn: parent
            width: parent.width
            height: 1
            color: Theme.divider
          }
        }
      }
    }
  }
}
