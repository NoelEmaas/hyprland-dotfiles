import QtQuick
import qs.core

Item {
  id: root

  required property var deck
  property bool showing: true
  property real topInset: Style.size.bar + Style.space.edge * 2
  property real rightInset: Style.space.edge * 2
  property int maxCardWidth: 560

  readonly property var scene: deck.scene
  readonly property alias cards: cards
  readonly property alias stack: stack
  readonly property int shadowRoom: 24
  readonly property int motionInset: 40

  function report(card) {
    if (showing)
      scene.noteSize(card.row.key, card.targetWidth, card.targetHeight)
  }

  visible: showing
  y: topInset - shadowRoom
  width: maxCardWidth + motionInset + rightInset
  height: cards.y + cards.height + (stack.visible ? stack.height + stack.gapAbove : 0) + motionInset
  clip: true

  Item {
    id: cards
    y: root.shadowRoom
    anchors.right: parent.right
    anchors.rightMargin: root.rightInset
    width: root.scene.layout.width
    height: root.scene.deckHeight

    DeckHover {
      anchors.fill: parent
      anchors.margins: -inset
      deck: root.deck
    }

    Repeater {
      model: root.deck.toasts

      Toast {
        id: card

        required property var model

        row: model
        scene: root.scene
        x: cards.width - width
        baseWidth: root.scene.cardWidth
        maxWidth: root.maxCardWidth
        place: root.scene.placements[model.key] || ({ y: 0, scale: 1, opacity: 0, z: 1, front: false, hidden: true })
        hovered: root.deck.keyboard.active ? root.deck.keyboard.selectedKey === model.key : root.scene.hoverKey === model.key
        selected: root.deck.keyboard.active && root.deck.keyboard.selectedKey === model.key
        actions: root.deck.actions.actionsOf(model.key, root.deck.refsRevision)
        hoverX: root.scene.hoverX
        hoverY: root.scene.hoverY
        now: root.deck.now
        expanded: root.scene.expanded && root.scene.openDeck === String(model.groupKey)
        sole: root.deck.toasts.count === 1
        paused: root.scene.expanded
        drawnWidth: root.scene.at(model.key, "width") || targetWidth
        drawnHeight: root.scene.at(model.key, "height")
        onTargetWidthChanged: root.report(card)
        onTargetHeightChanged: root.report(card)
        Component.onCompleted: root.report(card)
        onExpired: root.deck.closeToast(model.key, "expired")
        onActivated: {
          root.deck.keyboard.stop()
          root.deck.actions.activate(model.key)
        }
        onDismissed: {
          root.deck.keyboard.stop()
          root.deck.closeToast(model.key, "dismissed")
        }
        onActionInvoked: identifier => {
          root.deck.keyboard.stop()
          root.deck.actions.invokeAction(model.key, identifier)
        }
        onCodeCopied: code => {
          root.deck.keyboard.stop()
          root.deck.actions.copyCode(code, model.key)
        }
        onLinkOpened: root.deck.keyboard.stop()

        Connections {
          target: root

          function onShowingChanged() {
            root.report(card)
          }
        }
      }
    }
  }

  StackBar {
    id: stack

    readonly property int gapAbove: 10

    visible: root.scene.onScreen >= 2
    anchors.right: parent.right
    anchors.rightMargin: root.rightInset
    y: cards.y + cards.height + gapAbove
    width: root.scene.cardWidth
    count: root.scene.onScreen
    onClearClicked: {
      root.deck.keyboard.stop()
      root.deck.clearAll("dismissed")
    }

    Behavior on y {
      NumberAnimation { duration: Style.duration(Style.motion.slow); easing.type: Easing.OutCubic }
    }
  }
}
