import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
  id: surface

  required property var modelData
  required property var deck

  readonly property string screenName: String(modelData.name)
  readonly property bool showing: deck.targetScreen === screenName
  readonly property bool takesKeyboard: deck.keyboard.active && showing

  screen: modelData
  visible: showing && deck.toasts.count > 0
  color: "transparent"
  anchors { top: true; bottom: true; right: true }
  implicitWidth: view.width + 10
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "notifications"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: takesKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  mask: Region {
    item: surface.showing ? view.cards : null

    Region {
      item: surface.showing && view.stack.visible ? view.stack : null
    }
  }

  Item {
    focus: surface.takesKeyboard
    Keys.onPressed: event => event.accepted = surface.deck.keyboard.pressed(event.key, event.text)
  }

  ToastDeckView {
    id: view
    anchors.right: parent.right
    deck: surface.deck
    showing: surface.showing
    topInset: surface.deck.compositor.topInset(surface.screenName)
    maxCardWidth: Math.min(surface.deck.scene.maxCardWidth, Math.max(surface.deck.scene.cardWidth, Math.round(surface.modelData.width * 0.6)))
  }
}
