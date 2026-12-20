import QtQuick

Item {
  id: root

  required property var deck

  property bool active: false
  property string selectedKey: ""
  property var rejected: ({})

  readonly property var scene: deck.scene

  function order() {
    return scene.layout.decks.reduce((keys, each) => keys.concat(each.rows.map(row => String(row.key))), [])
  }

  function select(key) {
    const row = deck.rowFor(key)
    if (!row)
      return false
    selectedKey = key
    scene.hoverKey = key
    scene.pointerEntered(String(row.groupKey))
    return true
  }

  function start(key) {
    const keys = order()
    if (!keys.length)
      return false
    active = true
    rejected = ({})
    select(keys.includes(key) ? key : keys[0])
    idle.restart()
    return true
  }

  function stop() {
    if (!active)
      return
    idle.stop()
    active = false
    selectedKey = ""
    if (!scene.pointerIn) {
      scene.hoverKey = ""
      scene.pointerLeft()
    }
  }

  function reachable(key) {
    const row = deck.rowFor(key)
    if (!row)
      return false
    const place = scene.layoutWith(true, String(row.groupKey)).placements[key]
    if (!place || place.hidden)
      return false
    const screen = deck.compositor.screenFor(deck.targetScreen)
    if (!screen)
      return true
    const room = screen.height - deck.compositor.topInset(deck.targetScreen) - scene.gap
    return place.y + (place.height || scene.cardHeight) <= room
  }

  function firstUsable(keys) {
    return keys.find(key => !rejected[key] && reachable(key)) || ""
  }

  function keepSelection(fromIndex) {
    if (!active || (deck.rowIndexFor(selectedKey) >= 0 && !scene.leaving[selectedKey]))
      return
    const keys = order()
    const from = Math.min(Math.max(0, fromIndex), keys.length - 1)
    const found = firstUsable(keys.slice(0, from + 1).reverse())
    if (found)
      select(found)
    else
      stop()
  }

  function move(step) {
    const keys = order()
    const at = keys.indexOf(selectedKey)
    const ahead = step > 0 ? keys.slice(at + 1) : keys.slice(0, Math.max(0, at)).reverse()
    const found = firstUsable(ahead)
    if (found)
      select(found)
  }

  function keepInReach(key) {
    if (!active || key !== selectedKey || reachable(selectedKey))
      return
    rejected[selectedKey] = true
    const keys = order()
    const found = firstUsable(keys.slice(0, Math.max(0, keys.indexOf(selectedKey))).reverse())
    if (found)
      select(found)
  }

  function pressed(key, text) {
    if (!active)
      return false
    idle.restart()
    const selected = selectedKey
    if (key === Qt.Key_Escape) {
      stop()
    } else if (key === Qt.Key_Down || key === Qt.Key_J || key === Qt.Key_Tab) {
      move(1)
    } else if (key === Qt.Key_Up || key === Qt.Key_K || key === Qt.Key_Backtab) {
      move(-1)
    } else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
      stop()
      deck.actions.activate(selected)
    } else if (key === Qt.Key_Delete || key === Qt.Key_Backspace) {
      const at = order().indexOf(selected)
      deck.closeToast(selected, "dismissed")
      keepSelection(at)
    } else if (/^[1-9]$/.test(text)) {
      if (Number(text) <= deck.actions.deedsFor(selected).length) {
        stop()
        deck.actions.runDeed(selected, Number(text) - 1)
      }
    } else {
      return false
    }
    return true
  }

  Timer {
    id: idle
    interval: 10000
    onTriggered: root.stop()
  }
}
