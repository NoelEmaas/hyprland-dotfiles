import QtQuick
import QtQuick.Effects
import Quickshell
import qs.core

Column {
  id: root

  required property Item backdrop

  readonly property LockGlass glass: LockGlass {}

  spacing: -34

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    textFormat: Text.PlainText
    text: Qt.locale().toString(clock.date, "dddd d MMMM")
    color: root.glass.inkAt(0.86)
    font.family: Theme.font
    font.pixelSize: 26
    font.weight: Style.weight.medium
  }

  Item {
    id: pane
    anchors.horizontalCenter: parent.horizontalCenter
    width: numerals.implicitWidth + 80
    height: numerals.implicitHeight + 40

    Text {
      id: numerals
      anchors.centerIn: parent
      visible: false
      textFormat: Text.PlainText
      text: Qt.locale().toString(clock.date, "H:mm")
      color: Theme.white
      font.family: Theme.font
      font.pixelSize: 252
      font.weight: Style.weight.extrabold
      font.letterSpacing: -10
      renderType: Text.QtRendering
    }

    Item {
      id: mask
      anchors.fill: parent
      visible: false
      layer.enabled: true

      Text {
        x: numerals.x
        y: numerals.y
        textFormat: Text.PlainText
        text: numerals.text
        color: Theme.white
        font: numerals.font
        renderType: Text.QtRendering
      }
    }

    MultiEffect {
      anchors.fill: parent
      anchors.topMargin: 18
      anchors.bottomMargin: -18
      source: mask
      blurEnabled: true
      blur: 1
      blurMax: 64
      colorization: 1
      colorizationColor: Theme.black
      brightness: -1
      opacity: 0.16
    }

    ShaderEffectSource {
      id: behind
      visible: false
      sourceItem: root.backdrop
      sourceRect: {
        const origin = pane.mapToItem(root.backdrop, 0, 0)
        return Qt.rect(origin.x, origin.y, pane.width, pane.height)
      }
      width: pane.width
      height: pane.height
      live: true
      recursive: false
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

    MultiEffect {
      anchors.fill: parent
      source: frost
      maskEnabled: true
      maskSource: mask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 0.08
      opacity: 0.55
    }

    Rectangle {
      id: sheen
      anchors.fill: parent
      visible: false
      layer.enabled: true
      gradient: Gradient {
        GradientStop { position: 0.12; color: Theme.alpha(Theme.white, 0.8) }
        GradientStop { position: 0.52; color: Theme.alpha(Theme.white, 0.24) }
        GradientStop { position: 0.70; color: Theme.alpha(Theme.white, 0.12) }
        GradientStop { position: 0.90; color: Theme.alpha(Theme.white, 0.42) }
      }
    }

    MultiEffect {
      anchors.fill: parent
      source: sheen
      maskEnabled: true
      maskSource: mask
      maskThresholdMin: 0.5
      maskSpreadAtMin: 0.08
    }
  }
}
