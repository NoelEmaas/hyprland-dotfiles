.pragma library

function rowsOf(count, rows) {
  const perRow = Math.ceil(count / rows)
  const groups = []
  for (let start = 0; start < count; start += perRow)
    groups.push(Array.from({ length: Math.min(count, start + perRow) - start }, (_, offset) => start + offset))
  return groups
}

function stage(sizes, areaWidth, areaHeight, gap, labelHeight, maxScale) {
  const count = sizes.length
  if (!count || areaWidth <= 0 || areaHeight <= 0)
    return []

  let best = null
  for (let rows = 1; rows <= count; rows++) {
    const groups = rowsOf(count, rows)
    let widthScale = Infinity
    let tallest = 0
    for (const group of groups) {
      const rowWidth = group.reduce((sum, index) => sum + sizes[index].w, 0)
      widthScale = Math.min(widthScale, (areaWidth - gap * (group.length - 1)) / rowWidth)
      tallest += Math.max(...group.map(index => sizes[index].h))
    }
    const heightScale = (areaHeight - groups.length * labelHeight - (groups.length - 1) * gap) / tallest
    const scale = Math.min(widthScale, heightScale, maxScale)
    if (!best || scale > best.scale + 0.0001)
      best = { scale, groups }
  }

  const scale = Math.max(0.01, best.scale)
  const heights = best.groups.map(group => Math.max(...group.map(index => sizes[index].h * scale)))
  const total = heights.reduce((sum, height) => sum + height + labelHeight, 0) + gap * (heights.length - 1)
  const places = new Array(count)
  let y = Math.max(0, (areaHeight - total) / 2)
  best.groups.forEach((group, row) => {
    const rowWidth = group.reduce((sum, index) => sum + sizes[index].w * scale, gap * (group.length - 1))
    let x = (areaWidth - rowWidth) / 2
    for (const index of group) {
      const width = sizes[index].w * scale
      const height = sizes[index].h * scale
      places[index] = { x: Math.round(x), y: Math.round(y + (heights[row] - height) / 2), w: Math.round(width), h: Math.round(height) }
      x += width + gap
    }
    y += heights[row] + labelHeight + gap
  })
  return places
}

function overlaps(windows, tolerance) {
  return windows.some((a, i) => windows.slice(i + 1).some(b => {
    const across = Math.min(a.x + a.w, b.x + b.w) - Math.max(a.x, b.x)
    const down = Math.min(a.y + a.h, b.y + b.h) - Math.max(a.y, b.y)
    return across > tolerance && down > tolerance
  }))
}

function levels(edges, tolerance) {
  return [...edges].sort((a, b) => a - b).reduce((kept, edge) => {
    if (kept.length === 0 || edge - kept[kept.length - 1] > tolerance)
      kept.push(edge)
    return kept
  }, [])
}

function arranged(windows, areaWidth, areaHeight, gap, labelHeight, maxScale) {
  const tolerance = 4
  if (!windows.length || areaWidth <= 0 || areaHeight <= 0 || overlaps(windows, tolerance))
    return null

  const rights = levels(windows.map(each => each.x + each.w), tolerance)
  const bottoms = levels(windows.map(each => each.y + each.h), tolerance)
  const before = (edges, at) => edges.filter(edge => edge <= at + tolerance).length
  const steps = windows.map(each => ({ across: before(rights, each.x), down: before(bottoms, each.y) }))
  const minX = Math.min(...windows.map(each => each.x))
  const minY = Math.min(...windows.map(each => each.y))
  const spanWidth = Math.max(...windows.map(each => each.x + each.w)) - minX
  const spanHeight = Math.max(...windows.map(each => each.y + each.h)) - minY
  const gapsAcross = Math.max(...steps.map(each => each.across))
  const gapsDown = Math.max(...steps.map(each => each.down))
  const scale = Math.min((areaWidth - gap * gapsAcross) / spanWidth, (areaHeight - (labelHeight + gap) * gapsDown - labelHeight) / spanHeight, maxScale)
  if (!(scale > 0.02))
    return null

  const originX = (areaWidth - spanWidth * scale - gap * gapsAcross) / 2
  const originY = Math.max(0, (areaHeight - spanHeight * scale - (labelHeight + gap) * gapsDown - labelHeight) / 2)
  return windows.map((each, index) => ({
    x: Math.round(originX + (each.x - minX) * scale + gap * steps[index].across),
    y: Math.round(originY + (each.y - minY) * scale + (labelHeight + gap) * steps[index].down),
    w: Math.round(each.w * scale),
    h: Math.round(each.h * scale)
  }))
}

function framePath(width, flare) {
  return `M0 -2 H${width} V${flare} A${flare} ${flare} 0 0 0 ${width - flare} 0 H${flare} A${flare} ${flare} 0 0 0 0 ${flare} Z`
}

function address(value) {
  let text = String(value || "").trim()
  if (text && !text.startsWith("0x"))
    text = "0x" + text
  return /^0x[0-9a-f]+$/i.test(text) ? text : ""
}

function appsOn(windows) {
  return windows.length === 0 ? "Empty" : [...new Set(windows.map(each => each.app))].join(" · ")
}

function firstEmpty(byWorkspace, fallback) {
  for (let id = 1; id < 100; id++) {
    if (!(byWorkspace[id] && byWorkspace[id].length))
      return id
  }
  return fallback
}
