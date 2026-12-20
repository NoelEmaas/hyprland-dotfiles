import QtQuick
import qs.core
import "Layout.js" as Layout

Item {
  id: root

  required property ListModel model

  readonly property int cardWidth: 380
  readonly property int maxCardWidth: 560
  readonly property int cardHeight: 58
  readonly property int gap: 6
  readonly property int deckGap: 11
  readonly property real travel: 24
  readonly property int arriveDuration: 250
  readonly property int leaveDuration: 200

  property bool holdOpen: false
  property bool pointerIn: false
  property bool expanded: false
  property string openDeck: ""
  property string hoverKey: ""
  property real hoverX: -1
  property real hoverY: -1

  property var heights: ({})
  property var widths: ({})
  property int layoutRevision: 0
  property var fresh: ({})
  property string arriving: ""

  property int sceneDuration: arriveDuration
  property real t: 1
  property var was: ({})
  property real deckWas: 0
  property bool jumping: false

  property var leaving: ({})
  property var departures: ({})

  readonly property real deckHeight: t >= 1 ? layout.height : deckWas + (layout.height - deckWas) * t
  readonly property var layout: {
    layoutRevision
    return layoutWith(expanded, openDeck)
  }
  readonly property int onScreen: layout.decks.reduce((total, deck) => total + deck.rows.length, 0)
  readonly property var placements: {
    const out = Object.assign({}, layout.placements)
    for (const key in leaving) {
      if (departures[key])
        out[key] = departures[key]
    }
    return out
  }

  signal settled()
  signal collapsed()
  signal finished()
  signal departed(string key, string reason)
  signal resized(string key)

  onExpandedChanged: fresh = ({})

  function rows() {
    const out = []
    for (let index = 0; index < model.count; index++) {
      const row = model.get(index)
      if (!leaving[row.key])
        out.push(row)
    }
    return out
  }

  function layoutWith(isExpanded, deckKey) {
    return Layout.compute(rows(), {
      expanded: isExpanded,
      openDeck: deckKey,
      gap,
      deckGap,
      heightOf: key => heights[key] || cardHeight,
      widthOf: key => widths[key] || cardWidth
    })
  }

  function at(key, what) {
    const target = placements[key]
    if (!target)
      return 0
    const to = target[what]
    const from = was[key]
    if (t >= 1 || !from || from[what] === undefined)
      return to
    return from[what] + (to - from[what]) * t
  }

  function snapshot() {
    const snap = {}
    for (const key in placements)
      snap[key] = { y: at(key, "y"), scale: at(key, "scale"), opacity: at(key, "opacity"), height: at(key, "height"), width: at(key, "width") }
    return snap
  }

  function commit(change) {
    const snap = snapshot()
    const deckNow = deckHeight
    change()
    retarget(snap, deckNow, expanded ? arriveDuration : leaveDuration)
  }

  function retarget(snap, deckNow, duration) {
    deckWas = snap ? deckNow : deckHeight
    was = snap || snapshot()
    sceneDuration = duration || arriveDuration
    layoutRevision += 1
    t = 0
    clock.restart()
  }

  function land() {
    clock.stop()
    jumping = true
    layoutRevision += 1
    t = 1
    jumping = false
    Qt.callLater(() => {
      if (t >= 1)
        settled()
    })
  }

  function setSize(key, width, height) {
    widths[key] = width
    heights[key] = height
  }

  function noteSize(key, width, height) {
    const widthMoved = Math.abs((widths[key] || 0) - width) >= 0.5
    const heightMoved = Math.abs((heights[key] || 0) - height) >= 0.5
    if (!widthMoved && !heightMoved)
      return
    if (key === arriving) {
      setSize(key, width, height)
      return
    }
    if (fresh[key] && !expanded && !clock.running) {
      setSize(key, width, height)
      land()
    } else {
      commit(() => setSize(key, width, height))
    }
    if (heightMoved)
      resized(key)
  }

  function forget(key) {
    delete heights[key]
    delete widths[key]
    delete fresh[key]
    unmarkLeaving(key)
    layoutRevision += 1
  }

  function arrive(key, insert) {
    const snap = snapshot()
    const deckNow = deckHeight
    fresh[key] = true
    arriving = key
    insert()
    arriving = ""
    const landing = layout.placements[key]
    snap[key] = {
      y: (landing ? landing.y : 0) - travel,
      scale: landing ? landing.scale : 1,
      opacity: 0,
      height: landing ? landing.height : 0,
      width: landing ? landing.width : cardWidth
    }
    retarget(snap, deckNow, arriveDuration)
  }

  function update(change) {
    const snap = snapshot()
    const deckNow = deckHeight
    change()
    retarget(snap, deckNow)
  }

  function pointerEntered(deckKey) {
    collapseGrace.stop()
    if (expanded && (deckKey === undefined || openDeck === deckKey))
      return
    commit(() => {
      expanded = true
      if (deckKey !== undefined)
        openDeck = deckKey
    })
  }

  function pointerLeft() {
    collapseGrace.restart()
  }

  function collapse() {
    commit(() => {
      expanded = false
      openDeck = ""
      hoverKey = ""
    })
  }

  function markLeaving(keys, reason, instant) {
    const next = Object.assign({}, leaving)
    const marked = keys.filter(key => !next[key])
    if (!marked.length)
      return
    marked.forEach(key => next[key] = reason)
    if (instant) {
      jumping = true
      leaving = next
      jumping = false
      land()
      Qt.callLater(finishLeaving)
      return
    }
    const snap = snapshot()
    const deckNow = deckHeight
    const staying = rows().filter(row => !next[row.key]).length
    const gone = Object.assign({}, departures)
    for (const key of marked) {
      const from = snap[key]
      const place = placements[key]
      if (gone[key] || !from)
        continue
      gone[key] = {
        y: from.y - travel, scale: from.scale, opacity: 0, height: from.height, width: from.width,
        z: 0, front: staying === 0, hidden: place ? place.hidden === true : true,
        leaving: true, until: Date.now() + Style.duration(leaveDuration)
      }
    }
    departures = gone
    leaving = next
    retarget(snap, deckNow, leaveDuration)
    if (!departureDeadline.running)
      departureDeadline.start()
  }

  function unmarkLeaving(key) {
    if (!(key in leaving) && !(key in departures))
      return
    const rest = Object.assign({}, leaving)
    const stay = Object.assign({}, departures)
    delete rest[key]
    delete stay[key]
    leaving = rest
    departures = stay
  }

  function finishLeaving() {
    Object.keys(leaving).forEach(key => departed(key, leaving[key]))
  }

  function finishDeparted(now) {
    let waiting = false
    for (const key of Object.keys(departures)) {
      if (departures[key].until <= now)
        departed(key, leaving[key] || "dismissed")
      else
        waiting = true
    }
    if (waiting)
      departureDeadline.restart()
  }

  NumberAnimation {
    id: clock
    target: root
    property: "t"
    from: 0
    to: 1
    duration: Math.max(1, Style.duration(root.sceneDuration))
    easing.type: Easing.Bezier
    easing.bezierCurve: Style.easeOut
    onFinished: {
      root.finishLeaving()
      root.settled()
    }
  }

  Timer {
    id: departureDeadline
    interval: Math.max(1, Style.duration(root.leaveDuration))
    onTriggered: root.finishDeparted(Date.now())
  }

  Timer {
    id: collapseGrace
    interval: 120
    onTriggered: {
      if (root.holdOpen)
        return
      root.commit(() => {
        root.expanded = false
        root.openDeck = ""
      })
      root.collapsed()
    }
  }
}
