import QtQuick
import qs.core
import qs.ui

Rectangle {
  id: root

  property Controller controller: null

  readonly property var summary: controller.summary

  width: parent ? parent.width : 0
  implicitHeight: content.implicitHeight + 28
  radius: Style.radius.group
  color: Theme.group

  Column {
    id: content
    x: 14
    y: 14
    width: parent.width - 28
    spacing: Style.space.xl

    Item {
      width: parent.width
      implicitHeight: 30

      Rectangle {
        id: tile
        width: Style.size.tileSmall
        height: Style.size.tileSmall
        radius: Style.radius.tileSmall
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.soft

        Icon {
          anchors.centerIn: parent
          path: root.summary.cardIcon
          size: 16
          strokeWidth: 1.75
          color: Theme.accent
        }
      }

      Column {
        anchors.left: tile.right
        anchors.leftMargin: Style.space.xl
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        Label {
          width: parent.width
          text: root.summary.cardTitle
          font.weight: Style.weight.semibold
        }

        Row {
          width: parent.width
          spacing: Style.space.sm

          Rectangle {
            width: 6
            height: 6
            radius: 3
            anchors.verticalCenter: parent.verticalCenter
            color: root.summary.cardDot
          }

          Label {
            id: status
            width: Math.min(implicitWidth, parent.width - 12)
            text: root.summary.cardStatus
            color: root.controller.store.restricted ? Theme.yellow : Theme.muted
            font.pixelSize: Style.font.body
          }

          FadeLabel {
            visible: root.summary.phraseShown
            width: Math.max(0, Math.min(implicitWidth, parent.width - 18 - status.width))
            value: root.summary.phraseShown ? `· ${root.controller.phrases.current}` : ""
            color: Theme.faint
          }
        }
      }
    }

    Rectangle {
      width: parent.width
      height: 1
      color: Theme.divider
    }

    StatsGrid {
      width: parent.width
      controller: root.controller
    }

    DetailsToggle {
      width: parent.width
      controller: root.controller
    }
  }
}
