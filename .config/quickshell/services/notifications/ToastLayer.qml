import QtQuick
import Quickshell

Scope {
  id: root

  readonly property alias deck: deck

  Deck {
    id: deck
  }

  Variants {
    model: Quickshell.screens

    ToastSurface {
      deck: root.deck
    }
  }
}
