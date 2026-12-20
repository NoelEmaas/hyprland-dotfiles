.pragma library

const PEEK = 10
const SHRINK = 0.035
const VISIBLE = 3
const FADE = 0.55

function groupKeyFor(row) {
  return String(row.groupKey || row.source || row.app || "?")
}

function decksOf(rows) {
  const byKey = new Map()
  for (const row of rows) {
    const key = groupKeyFor(row)
    if (!byKey.has(key))
      byKey.set(key, { key, rows: [] })
    byKey.get(key).rows.push(row)
  }
  return [...byKey.values()]
}

function collapsedPlacement(index, top, height, width) {
  const drawn = index < VISIBLE
  return {
    height, width,
    y: top + index * PEEK,
    scale: Math.max(0.7, 1 - index * SHRINK),
    opacity: index === 0 ? 1 : drawn ? (index === VISIBLE - 1 ? FADE : 0.85) : 0,
    z: 1000 - index,
    front: index === 0,
    hidden: !drawn
  }
}

function compute(rows, options) {
  const gap = options.gap || 6
  const deckGap = options.deckGap || 12
  const heightOf = options.heightOf || (() => 76)
  const widthOf = options.widthOf || (() => 380)
  const decks = decksOf(rows)
  const placements = {}
  let y = 0
  let maxWidth = 0

  decks.forEach((deck, deckIndex) => {
    const open = !!options.expanded && (options.openDeck === undefined || options.openDeck === deck.key)
    const deckTop = y
    const frontHeight = heightOf(deck.rows[0].key)
    const frontWidth = widthOf(deck.rows[0].key)

    deck.rows.forEach((item, index) => {
      if (open) {
        const height = heightOf(item.key)
        const width = widthOf(item.key)
        placements[item.key] = { y, scale: 1, opacity: 1, z: 1000 - index, front: index === 0, hidden: false, height, width }
        maxWidth = Math.max(maxWidth, width)
        y += height + gap
      } else {
        placements[item.key] = collapsedPlacement(index, deckTop, frontHeight, frontWidth)
        if (index < VISIBLE)
          maxWidth = Math.max(maxWidth, frontWidth)
      }
    })

    y = open ? y - gap : deckTop + frontHeight + Math.min(deck.rows.length - 1, VISIBLE - 1) * PEEK
    if (deckIndex < decks.length - 1)
      y += deckGap
  })

  return { decks, placements, height: Math.max(0, y), width: maxWidth }
}
