import QtQuick
import qs.core
import qs.ui
import "Bell.js" as Bell

Rectangle {
  id: root

  property var card: ({})
  property real nowTs: 0

  readonly property var entry: card.entry
  readonly property bool hot: hover.hovered

  signal activated()
  signal dismissed()

  height: content.implicitHeight + 24
  radius: Style.radius.card
  color: hot ? Qt.tint(Theme.group, Theme.tint(0.045)) : Theme.group
  border.width: 1
  border.color: card.unread ? Theme.alpha(Theme.accent, 0.35) : Theme.tint(0.05)

  Behavior on color {
    ColorAnimation { duration: Style.duration(Style.motion.fast) }
  }

  HoverHandler {
    id: hover
  }

  UnreadEdge {
    visible: root.card.unread
    y: 12
    height: parent.height - 24
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.activated()
  }

  Row {
    id: content
    x: 14
    y: 12
    width: parent.width - 28
    spacing: Style.space.xl

    AppBadge {
      id: badge
      entry: root.entry
      ink: root.card.unread ? Theme.accent : Theme.text
    }

    Column {
      width: parent.width - badge.width - parent.spacing
      spacing: 3

      Item {
        width: parent.width
        height: 16

        Label {
          anchors.left: parent.left
          anchors.right: meta.left
          anchors.rightMargin: Style.space.md
          anchors.verticalCenter: parent.verticalCenter
          text: Bell.appName(root.entry) + (root.card.count > 1 ? ` · ${root.card.count} messages` : "")
          color: root.entry.failure ? Theme.red : Theme.muted
          font.pixelSize: Style.font.body
        }

        TimeOrDismiss {
          id: meta
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          time: Bell.ago(root.entry.ts, root.nowTs)
          hot: root.hot
          onDismissed: root.dismissed()
        }
      }

      Label {
        width: parent.width
        text: Bell.summaryOf(root.entry)
        font.weight: Style.weight.semibold
      }

      Paragraph {
        visible: text !== ""
        width: parent.width
        text: Bell.bodyOf(root.entry)
        color: Theme.muted
        font.pixelSize: Style.font.body
        maximumLineCount: 2
        elide: Text.ElideRight
        lineHeight: 1.15
      }
    }
  }
}
