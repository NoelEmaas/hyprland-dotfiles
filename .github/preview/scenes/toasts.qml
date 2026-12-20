import QtQuick
import qs.core
import qs.preview
import qs.services.notifications

Shot {
  id: shot

  settle: 1600
  ready: Notifications.onScreen >= 6

  Loader {
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    active: Notifications.deck !== null

    sourceComponent: Item {
      width: view.width + 10

      ToastDeckView {
        id: view
        anchors.right: parent.right
        deck: Notifications.deck
        topInset: Style.size.bar + Style.space.edge * 2
        maxCardWidth: Math.min(deck.scene.maxCardWidth, Math.max(deck.scene.cardWidth, Math.round(shot.width * 0.6)))
      }
    }
  }
}
