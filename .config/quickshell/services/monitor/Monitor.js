.pragma library

const scalePresets = ["1", "1.25", "1.6", "2", "3", "4"]
const resolutionLimit = 5
const resolutionMinHeight = 1080
const refreshMin = 59.5

function isInternal(name) {
  return /^(eDP|LVDS|DSI)-/.test(String(name || ""))
}

function clampBrightness(value) {
  const number = Number(value)
  return isFinite(number) ? Math.max(1, Math.min(100, Math.round(number))) : 1
}

function normalizeScale(scale) {
  const number = parseFloat(String(scale || ""))
  return isFinite(number) ? String(Math.round(number * 100) / 100) : ""
}

function gcd(a, b) {
  return b ? gcd(b, a % b) : a
}

function cleanScale(scale, width, height) {
  const requested = Number(scale)
  if (!(requested > 0 && Number(width) > 0 && Number(height) > 0))
    return ""
  const divisor = gcd(Math.round(width * 120), Math.round(height * 120))
  let units = Math.min(Math.round(requested * 120), divisor)
  while (divisor % units !== 0)
    units++
  return normalizeScale(units / 120)
}

function availableScales(width, height) {
  if (!(width > 0 && height > 0))
    return scalePresets
  const best = {}
  scalePresets.forEach((preset, index) => {
    const effective = cleanScale(preset, width, height)
    const distance = Math.abs(Number(preset) - Number(effective))
    if (effective !== "" && (!best[effective] || distance < best[effective].distance))
      best[effective] = { value: preset, index, distance }
  })
  return Object.values(best).sort((a, b) => a.index - b.index).map(entry => entry.value)
}

function matchingScaleIndex(scales, current, width, height) {
  const wanted = normalizeScale(current)
  let found = -1
  let nearest = Infinity
  scales.forEach((scale, index) => {
    const distance = Math.abs(Number(scale) - Number(current))
    if (cleanScale(scale, width, height) === wanted && distance < nearest) {
      found = index
      nearest = distance
    }
  })
  return found
}

function modeSizes(modes) {
  const sizes = {}
  Array.from(modes || []).forEach(mode => {
    const match = /^(\d+)x(\d+)@/.exec(String(mode))
    if (match && Number(match[1]) > 0 && Number(match[2]) > 0)
      sizes[`${match[1]}x${match[2]}`] = { w: Number(match[1]), h: Number(match[2]) }
  })
  return sizes
}

function resolutionOptions(modes, width, height) {
  const sizes = modeSizes(modes)
  const all = Object.values(sizes).sort((a, b) => b.w * b.h - a.w * a.h || b.w - a.w)
  if (all.length === 0)
    return []
  const aspect = all[0].w / all[0].h
  const options = all.filter(size => size.h >= resolutionMinHeight && Math.abs(size.w / size.h - aspect) < 0.01)
    .slice(0, resolutionLimit).map(size => `${size.w}x${size.h}`)
  const current = `${width}x${height}`
  if (sizes[current] && !options.includes(current)) {
    options.push(current)
    options.sort((a, b) => sizes[b].w * sizes[b].h - sizes[a].w * sizes[a].h)
  }
  return options.reverse()
}

function resolutionLabel(resolution) {
  const match = /^(\d+)x(\d+)$/.exec(String(resolution))
  if (!match)
    return String(resolution)
  const w = Number(match[1])
  const h = Number(match[2])
  return h >= 4320 ? "8K"
    : w >= 6000 ? "6K"
    : w >= 5120 && h >= 2880 ? "5K"
    : w >= 5120 && h >= 2160 ? "5K2K"
    : w >= 3840 && h >= 2160 ? "4K"
    : `${h}p`
}

function ratesAt(modes, size) {
  const prefix = `${size}@`
  return Array.from(modes || []).map(String).filter(mode => mode.startsWith(prefix))
    .map(mode => parseFloat(mode.slice(prefix.length))).filter(rate => rate > 0)
}

function refreshOptions(modes, width, height) {
  const best = {}
  ratesAt(modes, `${width}x${height}`).filter(rate => rate >= refreshMin).forEach(rate => {
    const whole = Math.round(rate)
    if (!best[whole] || rate > best[whole])
      best[whole] = rate
  })
  const wholes = Object.keys(best).map(Number).sort((a, b) => a - b)
  if (wholes.length < 2 || wholes[wholes.length - 1] <= 60)
    return []
  return wholes.map(whole => ({ label: String(whole), rate: String(Number(best[whole].toFixed(2))) }))
}

function displayTitle(display) {
  const name = String((display && display.name) || "")
  if (isInternal(name))
    return "Built-in Display"
  const model = String(display.model || "").trim()
  if (model && !/^(0x)?[0-9a-f]+$/i.test(model))
    return model
  return String(display.make || "").trim() || name
}

function pixelDensity(width, height, physicalWidth, physicalHeight) {
  if (!(width > 0 && height > 0 && physicalWidth > 0 && physicalHeight > 0))
    return 0
  const across = width / (physicalWidth / 25.4)
  const down = height / (physicalHeight / 25.4)
  if (Math.abs(across - down) / Math.max(across, down) > 0.1)
    return 0
  const ppi = Math.round((across + down) / 2)
  return ppi >= 50 && ppi <= 600 ? ppi : 0
}

function displaySpecs(display) {
  if (!display)
    return ""
  const parts = []
  if (display.width > 0 && display.height > 0)
    parts.push(`${display.width}×${display.height}`)
  const refresh = Math.round(Number(display.refreshRate))
  if (refresh > 0)
    parts.push(`${refresh} Hz`)
  const ppi = pixelDensity(display.width, display.height, display.physicalWidth, display.physicalHeight)
  if (ppi > 0)
    parts.push(`${ppi} ppi`)
  return parts.join(" · ")
}

function parseDisplays(raw) {
  try {
    const parsed = JSON.parse(String(raw || "[]"))
    return Array.isArray(parsed) ? parsed : []
  } catch (error) {
    return []
  }
}

function brightnessLevels(displays) {
  const levels = {}
  displays.filter(display => display && display.enabled && typeof display.brightness === "number")
    .forEach(display => levels[display.name] = display.brightness)
  return levels
}

function shapeOf(displays) {
  return JSON.stringify(displays, (key, value) => key === "brightness" ? undefined : value)
}

function segments(displays) {
  return displays.filter(display => display && display.name && display.enabled && display.width > 0).map(display => {
    const scales = availableScales(display.width, display.height)
    const resolutions = resolutionOptions(display.availableModes, display.width, display.height)
    const scale = Number(display.scale) || 1
    return {
      name: display.name,
      title: displayTitle(display),
      builtIn: isInternal(display.name),
      focused: !!display.focused,
      width: display.width,
      height: display.height,
      current: `${display.width}x${display.height}`,
      scales,
      scaleIndex: matchingScaleIndex(scales, display.scale, display.width, display.height),
      resolutions: resolutions.length > 1 ? resolutions : [],
      refreshes: refreshOptions(display.availableModes, display.width, display.height),
      refreshRate: Number(display.refreshRate) || 0,
      specs: displaySpecs(display),
      logicalWidth: Math.round(display.width / scale),
      logicalHeight: Math.round(display.height / scale)
    }
  })
}

function isMirror(display) {
  return !!display.mirrorOf && display.mirrorOf !== "none"
}

function withPendingMirror(displays, pending) {
  const internal = displays.find(display => display && display.enabled && isInternal(display.name))
  if (pending !== "on" || !internal)
    return displays
  return displays.map(display => display && display.enabled && !isInternal(display.name)
    ? Object.assign({}, display, { mirrorOf: internal.name })
    : display)
}

function mirroredBy(displays) {
  const map = {}
  displays.filter(display => display && display.enabled && isMirror(display)).forEach(display => {
    map[display.mirrorOf] = (map[display.mirrorOf] || []).concat([display.name])
  })
  return map
}

function logicalRect(display) {
  const scale = Number(display.scale) || 1
  const w = Math.round(Number(display.width) / scale)
  const h = Math.round(Number(display.height) / scale)
  const turned = Number(display.transform) % 2 === 1
  return { name: String(display.name), x: Number(display.x) || 0, y: Number(display.y) || 0, w: turned ? h : w, h: turned ? w : h }
}

function layoutRects(displays) {
  return displays.filter(display => display && display.enabled && display.width > 0 && !isMirror(display)).map(logicalRect)
}

function copyRects(rects) {
  return Array.from(rects || []).map(rect => ({ name: rect.name, x: rect.x, y: rect.y, w: rect.w, h: rect.h }))
}

function overlaps(a, b) {
  return a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h
}

function piled(rects) {
  return rects.some((a, index) => rects.slice(index + 1).some(b => overlaps(a, b)))
}

function layoutBounds(rects) {
  const x = Math.min(...rects.map(rect => rect.x))
  const y = Math.min(...rects.map(rect => rect.y))
  const right = Math.max(...rects.map(rect => rect.x + rect.w))
  const bottom = Math.max(...rects.map(rect => rect.y + rect.h))
  return { x, y, right, bottom, w: right - x, h: bottom - y }
}

function normalizeLayout(rects) {
  const bounds = layoutBounds(rects)
  return rects.map(rect => ({ name: rect.name, x: rect.x - bounds.x, y: rect.y - bounds.y, w: rect.w, h: rect.h }))
}

function alignAlong(position, size, start, length, snap) {
  const aligned = Math.round(Math.max(start - size + 1, Math.min(start + length - 1, position)))
  const targets = [start, start + (length - size) / 2, start + length - size]
  let best = aligned
  let bestDistance = snap
  targets.forEach(target => {
    const distance = Math.abs(aligned - target)
    if (distance <= bestDistance) {
      best = Math.round(target)
      bestDistance = distance
    }
  })
  return best
}

function dropDisplay(rects, name, x, y, snap) {
  const all = copyRects(rects)
  const moving = all.find(rect => rect.name === name)
  const others = all.filter(rect => rect.name !== name)
  if (!moving || others.length === 0)
    return null
  let best = null
  let bestDistance = Infinity
  others.forEach(other => {
    const alongY = alignAlong(y, moving.h, other.y, other.h, snap)
    const alongX = alignAlong(x, moving.w, other.x, other.w, snap)
    const spots = [
      { x: other.x - moving.w, y: alongY },
      { x: other.x + other.w, y: alongY },
      { x: alongX, y: other.y - moving.h },
      { x: alongX, y: other.y + other.h }
    ]
    spots.forEach(spot => {
      const placed = { name, x: spot.x, y: spot.y, w: moving.w, h: moving.h }
      const distance = Math.hypot(placed.x - x, placed.y - y)
      if (!others.some(rect => overlaps(placed, rect)) && distance < bestDistance) {
        best = placed
        bestDistance = distance
      }
    })
  })
  return best ? normalizeLayout(all.map(rect => rect.name === name ? best : rect)) : null
}

function placeDisplay(rects, name, side) {
  const all = copyRects(rects)
  const moving = all.find(rect => rect.name === name)
  const others = all.filter(rect => rect.name !== name)
  if (!moving || others.length === 0)
    return null
  const bounds = layoutBounds(others)
  const centerX = Math.round(bounds.x + (bounds.w - moving.w) / 2)
  const centerY = Math.round(bounds.y + (bounds.h - moving.h) / 2)
  const point = side === "left" ? { x: bounds.x - moving.w, y: centerY }
    : side === "right" ? { x: bounds.right, y: centerY }
    : side === "above" ? { x: centerX, y: bounds.y - moving.h }
    : { x: centerX, y: bounds.bottom }
  return dropDisplay(all, name, point.x, point.y, Infinity)
}

function sameLayout(a, b) {
  return !!a && !!b && a.length === b.length
    && a.every(rect => b.some(other => other.name === rect.name && other.x === rect.x && other.y === rect.y))
}

function modeOf(display) {
  return `${display.width}x${display.height}@${Number(Number(display.refreshRate).toFixed(2))}`
}

function fastestMode(display, size, rate) {
  const rates = ratesAt(display.availableModes, size)
    .filter(each => rate === undefined || Math.abs(each - Number(rate)) < 0.01)
  return rates.length > 0 ? `${size}@${Number(Math.max(...rates).toFixed(2))}` : ""
}

function specOf(display, changes) {
  return Object.assign({
    name: display.name,
    mode: modeOf(display),
    position: `${display.x}x${display.y}`,
    scale: normalizeScale(display.scale) || "1",
    transform: Number(display.transform) || 0,
    mirror: isMirror(display) ? display.mirrorOf : "none"
  }, changes || {})
}

function commandArgs(specs) {
  return specs.flatMap(spec => [spec.name, spec.mode, spec.position, String(spec.scale), String(spec.transform), spec.mirror])
}

function enabledDisplays(displays) {
  return displays.filter(display => display && display.enabled && display.width > 0)
}

function resized(displays, name, width, height, scale, transform, mode) {
  const target = displays.find(display => display.name === name)
  if (!target)
    return []
  const change = { mode, scale: normalizeScale(scale), transform }
  const placed = enabledDisplays(displays).filter(display => !isMirror(display))
  if (placed.length <= 1 || isMirror(target))
    return [specOf(target, change)]
  const before = logicalRect(target)
  const after = logicalRect(Object.assign({}, target, { width, height, scale, transform }))
  const moved = placed.map(display => {
    const rect = display.name === name ? after : logicalRect(display)
    const shiftX = display.name !== name && rect.x >= before.x + before.w ? after.w - before.w : 0
    const shiftY = display.name !== name && rect.y >= before.y + before.h ? after.h - before.h : 0
    return Object.assign(rect, { x: rect.x + shiftX, y: rect.y + shiftY })
  })
  const settled = piled(moved) ? moved.map(rect => {
    const display = placed.find(each => each.name === rect.name)
    return Object.assign(rect, { x: display.x, y: display.y })
  }) : moved
  return placed.map(display => {
    const rect = settled.find(each => each.name === display.name)
    const position = { position: `${rect.x}x${rect.y}` }
    return specOf(display, display.name === name ? Object.assign(change, position) : position)
  })
}

function arranged(displays, rects) {
  return enabledDisplays(displays).map(display => {
    const rect = rects.find(each => each.name === display.name)
    return rect ? specOf(display, { position: `${rect.x}x${rect.y}` }) : null
  }).filter(spec => spec)
}

function mirrored(displays, enabled) {
  const internal = enabledDisplays(displays).find(display => isInternal(display.name))
  if (!internal)
    return []
  return enabledDisplays(displays).filter(display => !isInternal(display.name)).map(display => specOf(display, {
    mode: "preferred",
    position: "auto",
    scale: "1",
    transform: 0,
    mirror: enabled ? internal.name : "none"
  }))
}
