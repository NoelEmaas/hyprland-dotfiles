.pragma library

const black = { r: 0, g: 0, b: 0, a: 1 }

function hex(color) {
  const part = value => Math.round(value * 255).toString(16).padStart(2, "0")
  return `#${part(color.r)}${part(color.g)}${part(color.b)}`
}

function solid(color, alpha, soften) {
  const opacity = alpha === undefined ? color.a : alpha
  const width = soften === undefined ? 2 : soften
  return `fill="${hex(color)}" fill-opacity="${opacity}" stroke="${hex(color)}" stroke-opacity="${opacity}" stroke-width="${width}" stroke-linejoin="round" stroke-linecap="round"`
}

function line(color, width, alpha) {
  const opacity = alpha === undefined ? color.a : alpha
  return `fill="none" stroke="${hex(color)}" stroke-opacity="${opacity}" stroke-width="${width}" stroke-linecap="round" stroke-linejoin="round"`
}

let maskCount = 0

function cutOut(inner, cut) {
  maskCount += 1
  const id = `m${maskCount}`
  return `<defs><mask id="${id}" maskUnits="userSpaceOnUse" x="0" y="0" width="24" height="24">`
    + `<rect x="0" y="0" width="24" height="24" fill="#fff"/>${cut}</mask></defs>`
    + `<g mask="url(#${id})">${inner}</g>`
}

function fan(radius) {
  const angle = 44 * Math.PI / 180
  const left = (12 - radius * Math.sin(angle)).toFixed(2)
  const right = (12 + radius * Math.sin(angle)).toFixed(2)
  const top = (19.5 - radius * Math.cos(angle)).toFixed(2)
  return `M12 19.5L${left} ${top}A${radius} ${radius} 0 0 1 ${right} ${top}Z`
}

function wifi(level, hue, dim) {
  const reach = [1, 0.46, 0.73, 1][level <= 0 ? 0 : Math.min(3, level)]
  const rest = reach < 1 ? `<path d="${fan(13.5)}" ${solid(dim)}/>` : ""
  return `<g transform="translate(0 -0.7)">${rest}<path d="${fan(13.5 * reach)}" ${solid(hue, 1)}/></g>`
}

function wifiOff(color, dim) {
  const slash = "M3.5 3.5l17 17"
  const cut = `<path d="${slash}" ${line(black, 4.4)}/>`
  return cutOut(`<g transform="translate(0 -0.7)"><path d="${fan(13.5)}" ${solid(dim)}/></g>`, cut)
    + `<path d="${slash}" ${line(color, 2)}/>`
}

const speakerBody = "M3.5 9.3h3.1l4.4-3.7c.6-.5 1.4-.1 1.4.7v11.4c0 .8-.8 1.2-1.4.7l-4.4-3.7H3.5a1 1 0 0 1-1-1V10.3a1 1 0 0 1 1-1Z"

function speaker(hue, muted) {
  const body = `<path d="${speakerBody}" ${solid(hue, undefined, 1.6)}/>`
  if (muted)
    return `${body}<path d="M16.3 9.7l4.6 4.6M20.9 9.7l-4.6 4.6" ${line(hue, 2.1)}/>`
  return `${body}<path d="M15.6 9.2a4 4 0 0 1 0 5.6" ${line(hue, 2.1)}/>`
    + `<path d="M18.3 6.6a7.6 7.6 0 0 1 0 10.8" ${line(hue, 2.1)}/>`
}

function sun(hue) {
  const ray = index => {
    const angle = index * Math.PI / 4
    const point = radius => `${(12 + radius * Math.cos(angle)).toFixed(2)} ${(12 + radius * Math.sin(angle)).toFixed(2)}`
    return `<path d="M${point(7.4)}L${point(9.2)}" ${line(hue, 2.2)}/>`
  }
  return `<circle cx="12" cy="12" r="4.3" ${solid(hue, undefined, 1.2)}/>`
    + Array.from({ length: 8 }, (_, index) => ray(index)).join("")
}

function monitor(hue) {
  return `<rect x="2.8" y="4" width="18.4" height="12.6" rx="2.6" ${solid(hue, undefined, 1.2)}/>`
    + `<path d="M12 17v3M8.5 20.2h7" ${line(hue, 2)}/>`
}

function bluetooth(hue) {
  return `<path d="M12 3.2l4.8 4.4L12 12zM12 12l4.8 4.4L12 20.8z" ${solid(hue, undefined, 1.9)}/>`
    + `<path d="M12 3.2v17.6" ${line(hue, 2.2)}/>`
    + `<path d="M6.8 7.4L12 12M6.8 16.6L12 12" ${line(hue, 2.3)}/>`
}

function headphones(hue) {
  return `<path d="M4.5 14.5V12a7.5 7.5 0 0 1 15 0v2.5" ${line(hue, 2.2)}/>`
    + `<rect x="3" y="13.2" width="5" height="7.6" rx="2.2" ${solid(hue, undefined, 1)}/>`
    + `<rect x="16" y="13.2" width="5" height="7.6" rx="2.2" ${solid(hue, undefined, 1)}/>`
}

const bellBody = "M12 3.2a5.6 5.6 0 0 0-5.6 5.6c0 4.4-1 6.6-2.1 7.7-.5.5-.1 1.3.6 1.3h14.2c.7 0 1.1-.8.6-1.3-1.1-1.1-2.1-3.3-2.1-7.7A5.6 5.6 0 0 0 12 3.2Z"
const bellClapper = "M9.8 19.6h4.4a2.2 2.2 0 0 1-4.4 0Z"

function bellShape(hue) {
  return `<path d="${bellBody}" ${solid(hue, undefined, 1.2)}/><path d="${bellClapper}" ${solid(hue, undefined, 1)}/>`
}

function bell(hue, unread, dot) {
  if (!unread)
    return bellShape(hue)
  return cutOut(bellShape(hue), `<circle cx="18.4" cy="5.4" r="4.6" fill="#000"/>`)
    + `<circle cx="18.4" cy="5.4" r="2.9" fill="${hex(dot)}"/>`
}

function bellOff(hue) {
  const slash = "M3.5 3.5l17 17"
  return cutOut(bellShape(hue), `<path d="${slash}" ${line(black, 4.6)}/>`)
    + `<path d="${slash}" ${line(hue, 2)}/>`
}

function ethernet(hue) {
  const port = "M5.6 5h12.8a2.2 2.2 0 0 1 2.2 2.2v7.2a2.2 2.2 0 0 1-2.2 2.2H16v1.8a1.2 1.2 0 0 1-1.2 1.2H9.2A1.2 1.2 0 0 1 8 18.4v-1.8H5.6a2.2 2.2 0 0 1-2.2-2.2V7.2A2.2 2.2 0 0 1 5.6 5Z"
  const pins = `<path d="M9 9.2v2.6M12 9.2v2.6M15 9.2v2.6" ${line(black, 1.6)}/>`
  return cutOut(`<path d="${port}" ${solid(hue, undefined, 1)}/>`, pins)
}
