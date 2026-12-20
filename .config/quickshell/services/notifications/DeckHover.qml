import QtQuick

MouseArea {
  id: root

  required property var deck
  property real inset: 4

  readonly property var scene: deck.scene
  readonly property real deckWidth: width - inset * 2

  function cardAt(pointX, pointY) {
    const places = scene.placements
    return Object.keys(places).find(key => {
      const place = places[key]
      if (place.hidden || place.leaving)
        return false
      const left = deckWidth - (place.width || scene.cardWidth)
      return pointX >= left && pointX <= deckWidth && pointY >= place.y && pointY <= place.y + (place.height || scene.cardHeight)
    }) || ""
  }

  function deckAt(pointX, pointY) {
    return scene.layout.decks.find(each => {
      const first = each.rows[0]
      const place = scene.layout.placements[first.key]
      if (!place)
        return false
      const bottom = place.y + (scene.heights[first.key] || scene.cardHeight)
      const left = deckWidth - (place.width || scene.cardWidth)
      return pointX >= left - 6 && pointY >= place.y - 6 && pointY <= bottom + 6
    }) || null
  }

  function hoverAt(areaX, areaY) {
    scene.hoverX = areaX - inset
    scene.hoverY = areaY - inset
    scene.hoverKey = cardAt(scene.hoverX, scene.hoverY)
  }

  z: 5000
  hoverEnabled: true
  acceptedButtons: Qt.NoButton
  propagateComposedEvents: true
  cursorShape: containsMouse && !deck.keyboard.active && scene.hoverKey !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor

  onContainsMouseChanged: {
    scene.pointerIn = containsMouse
    if (containsMouse) {
      scene.pointerEntered(undefined)
      hoverAt(mouseX, mouseY)
    } else {
      scene.hoverKey = ""
      scene.pointerLeft()
    }
  }

  onPositionChanged: mouse => {
    hoverAt(mouse.x, mouse.y)
    const under = deckAt(scene.hoverX, scene.hoverY)
    if (!under)
      return
    if (deck.keyboard.active && under.key !== scene.openDeck)
      deck.keyboard.stop()
    scene.pointerEntered(under.key)
  }

  Connections {
    target: root.scene

    function onSettled() {
      Qt.callLater(() => {
        if (root.containsMouse)
          root.hoverAt(root.mouseX, root.mouseY)
      })
    }
  }
}
