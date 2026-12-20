import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Scope {
  ToastLayer {
    id: layer
  }

  NotificationServer {
    keepOnReload: false
    imageSupported: true
    actionsSupported: true
    bodyMarkupSupported: true
    bodyHyperlinksSupported: true
    persistenceSupported: true
    onNotification: notification => layer.deck.receive(notification)
  }
}
