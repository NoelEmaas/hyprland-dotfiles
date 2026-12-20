import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import qs.core
import qs.ui
import "Music.js" as Music
import "../../core/Format.js" as Format

ClippingRectangle {
  id: root

  property Controller controller: null

  readonly property var player: controller.current
  readonly property string art: Music.artUrl(player)
  readonly property string artist: player ? Format.cleanText(player.trackArtist) : ""
  readonly property string album: player ? Format.cleanText(player.trackAlbum) : ""

  function veil(amount) {
    return Theme.light ? Theme.alpha(Theme.group, amount) : Theme.alpha(Theme.black, amount)
  }

  height: 128
  radius: Style.radius.hero
  color: Theme.group
  border.width: 1
  border.color: Theme.tint(0.06)

  Image {
    id: ambient
    anchors.fill: parent
    source: root.art
    sourceSize: Qt.size(96, 96)
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    visible: false
  }

  MultiEffect {
    anchors.fill: parent
    source: ambient
    visible: ambient.status === Image.Ready
    blurEnabled: true
    blur: 1.0
    blurMax: 64
    saturation: 0.25
    opacity: 0.55
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: root.veil(0.15) }
      GradientStop { position: 1; color: root.veil(0.7) }
    }
  }

  Row {
    x: 14
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space.xxl

    Item {
      width: 100
      height: 100

      RectangularShadow {
        anchors.fill: parent
        radius: Style.radius.cover
        offset: Qt.vector2d(0, 6)
        blur: 18
        color: Theme.shade(0.6)
      }

      CoverArt {
        anchors.fill: parent
        radius: Style.radius.cover
        source: root.art
        iconSize: 36
        iconStroke: 1.8
        iconArtMargin: 10
      }

      Rectangle {
        anchors.fill: parent
        radius: Style.radius.cover
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(Theme.white, 0.10)
      }
    }

    Column {
      anchors.verticalCenter: parent.verticalCenter
      width: root.width - 142
      spacing: 3

      AppChip {
        name: Music.appName(root.player)
        playing: root.controller.playing
      }

      Item {
        width: 1
        height: 4
      }

      Paragraph {
        width: parent.width
        text: root.player ? Format.cleanText(root.player.trackTitle) : ""
        elide: Text.ElideRight
        maximumLineCount: 2
        lineHeight: 1
        font.pixelSize: Style.font.subheading
        font.weight: Style.weight.semibold
      }

      Label {
        width: parent.width
        visible: text !== ""
        text: root.artist !== "" ? root.artist : root.album === "" ? Music.appName(root.player) : ""
        color: Theme.muted
        font.pixelSize: Style.font.body
      }

      Label {
        width: parent.width
        visible: text !== ""
        text: root.album
        color: Theme.faint
        font.pixelSize: Style.font.small
      }
    }
  }
}
