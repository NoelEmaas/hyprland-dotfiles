.pragma library

function edgeAt(x, tab) {
  const distance = Math.abs(x - tab.pickX)
  if (distance >= tab.reach)
    return tab.topY
  if (distance <= tab.touch)
    return tab.arcY - Math.sqrt(Math.max(0, tab.arcRadius ** 2 - distance ** 2))
  const past = distance - tab.reach
  return tab.topY - tab.fillet + Math.sqrt(Math.max(0, tab.fillet ** 2 - past ** 2))
}

function quarter(points, centerX, centerY, radius, from, steps) {
  for (let step = 0; step <= steps; step++) {
    const angle = from + Math.PI / 2 * step / steps
    points.push(Qt.point(centerX + radius * Math.cos(angle), centerY + radius * Math.sin(angle)))
  }
}

function outline(tab) {
  const points = []
  const steps = 10
  const corner = tab.arcRadius
  const shoulder = tab.shoulder
  const bottom = tab.height
  for (let step = 0; step <= steps; step++) {
    const angle = Math.PI / 2 * step / steps
    points.push(Qt.point(tab.tabLeft - shoulder + shoulder * Math.sin(angle), bottom - shoulder + shoulder * Math.cos(angle)))
  }
  quarter(points, tab.tabLeft + corner, edgeAt(tab.tabLeft + corner, tab) + corner, corner, Math.PI, steps)
  for (let x = tab.tabLeft + corner + 1; x < tab.tabRight - corner; x += 1)
    points.push(Qt.point(x, edgeAt(x, tab)))
  quarter(points, tab.tabRight - corner, edgeAt(tab.tabRight - corner, tab) + corner, corner, Math.PI * 1.5, steps)
  for (let step = 0; step <= steps; step++) {
    const angle = Math.PI - Math.PI / 2 * step / steps
    points.push(Qt.point(tab.tabRight + shoulder + shoulder * Math.cos(angle), bottom - shoulder + shoulder * Math.sin(angle)))
  }
  points.push(Qt.point(tab.tabLeft - shoulder, bottom))
  return points
}
