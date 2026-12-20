import QtQuick
import qs.core
import qs.ui
import "Icons.js" as Icons

Item {
  id: root

  property Controller controller: null
  property var block: null

  readonly property var item: block.item
  readonly property string style: block.style
  readonly property bool track: style === "track"
  readonly property bool song: style === "song" || track
  readonly property bool listed: style === "playlist" || style === "more"
  readonly property bool current: block.idx === controller.sel
  readonly property var playing: controller.store.now.item || null
  readonly property bool playingNow: !!playing && !!item.uri && playing.uri === item.uri
  readonly property string detail: style === "album" && item.year && controller.page !== "open" ? `${item.sub} · ${item.year}` : item.sub || ""

  width: parent ? parent.width : 0
  height: track ? 34 : listed ? 44 : 46
  opacity: item.locked ? 0.55 : 1

  RaisedTile {
    visible: root.current
    anchors.fill: parent
    radius: 10
  }

  Item {
    id: lead
    x: 8
    anchors.verticalCenter: parent.verticalCenter
    width: root.track ? 26 : root.listed ? 32 : 34
    height: root.track ? 20 : width

    Cover {
      visible: !root.track && root.style !== "more"
      anchors.fill: parent
      item: root.item
      round: root.style === "artist"
    }

    Icon {
      visible: root.style === "more"
      anchors.centerIn: parent
      path: Icons.down
      size: 16
      color: Theme.muted
    }

    Label {
      visible: root.track && !root.playingNow
      anchors.verticalCenter: parent.verticalCenter
      text: String(root.item.n || "")
      font.pixelSize: Style.font.body
      font.features: { "tnum": 1 }
      color: Theme.faint
    }

    PlayingBars {
      visible: root.track && root.playingNow
      anchors.verticalCenter: parent.verticalCenter
    }
  }

  Column {
    anchors.left: lead.right
    anchors.leftMargin: Style.space.lg
    anchors.right: trailing.left
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1

    Label {
      width: parent.width
      text: root.item.title || ""
      font.weight: Style.weight.medium
      color: root.playingNow ? Theme.accent : Theme.text
    }

    Label {
      visible: root.style === "song" || root.style === "album" || root.style === "artist"
      width: parent.width
      text: root.detail
      font.pixelSize: Style.font.small
      color: Theme.muted
    }
  }

  Row {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: Style.space.lg
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.md

    Row {
      visible: root.current && root.song
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space.xs

      KeyCap {
        label: "↵"
      }

      KeyCap {
        label: "⇧↵ Queue"
      }
    }

    Row {
      visible: !!root.item.locked
      anchors.verticalCenter: parent.verticalCenter
      spacing: 5

      Icon {
        anchors.verticalCenter: parent.verticalCenter
        path: Icons.lock
        size: 12
        color: Theme.muted
      }

      Label {
        anchors.verticalCenter: parent.verticalCenter
        text: "Can’t open"
        font.pixelSize: Style.font.small
        color: Theme.muted
      }
    }

    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: root.song ? root.item.time || "" : root.listed ? root.item.sub || "" : ""
      font.pixelSize: Style.font.body
      font.features: { "tnum": 1 }
      color: root.listed ? Theme.faint : Theme.muted
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onPositionChanged: root.controller.hover(root.block.idx)
    onClicked: mouse => {
      root.controller.focusField()
      if (mouse.button === Qt.RightButton)
        root.controller.store.queue(root.item)
      else
        root.controller.activate(root.block.idx, (mouse.modifiers & Qt.ControlModifier) !== 0)
    }
  }
}
