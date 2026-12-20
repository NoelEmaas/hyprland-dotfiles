import QtQuick
import QtQuick.Effects
import qs.core

Item {
  id: glass

  required property Item backdrop
  property alias text: letters.text

  width: letters.implicitWidth + 80
  height: letters.implicitHeight + 40

  Item {
    id: mask
    anchors.fill: parent
    visible: false
    layer.enabled: true

    Text {
      id: letters
      anchors.centerIn: parent
      textFormat: Text.PlainText
      color: "white"
      font.family: Theme.display
      font.pixelSize: 252
      font.weight: Style.weight.extrabold
      font.letterSpacing: -10
    }
  }

  MultiEffect {
    anchors.fill: parent
    anchors.topMargin: 18
    anchors.bottomMargin: -18
    source: mask
    blurEnabled: true
    blur: 1.0
    blurMax: 64
    colorization: 1.0
    colorizationColor: "black"
    brightness: -1.0
    opacity: Theme.light ? 0.06 : 0.16
  }

  ShaderEffectSource {
    id: behind
    visible: false
    sourceItem: glass.backdrop
    sourceRect: {
      const origin = glass.mapToItem(glass.backdrop, 0, 0)
      return Qt.rect(origin.x, origin.y, glass.width, glass.height)
    }
    width: glass.width
    height: glass.height
    live: true
  }

  MultiEffect {
    id: frost
    anchors.fill: parent
    source: behind
    visible: false
    layer.enabled: true
    blurEnabled: true
    blur: 0.8
    blurMax: 48
    brightness: 0.1
    saturation: -0.2
  }

  MaskedFill {
    source: frost
    mask: mask
    opacity: 0.55
  }

  Rectangle {
    id: sheen
    anchors.fill: parent
    visible: false
    layer.enabled: true
    gradient: Gradient {
      GradientStop { position: 0.12; color: Theme.alpha(Theme.sheen, 0.80) }
      GradientStop { position: 0.52; color: Theme.alpha(Theme.sheen, 0.24) }
      GradientStop { position: 0.70; color: Theme.alpha(Theme.sheen, 0.12) }
      GradientStop { position: 0.90; color: Theme.alpha(Theme.sheen, 0.42) }
    }
  }

  MaskedFill {
    source: sheen
    mask: mask
  }
}
