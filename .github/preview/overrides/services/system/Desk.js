.pragma library

const windows = [
  { address: "55d1a3f0", tile: [0, 0, 0.5, 1], appId: "firefox", title: "Getting started · Fernleaf — Mozilla Firefox", workspace: 1 },
  { address: "55d1b210", tile: [0.5, 0.6, 1, 1], appId: "foot", title: "alex@nimbus: ~/code/fernleaf", workspace: 1 },
  { address: "55d1c4a8", tile: [0.5, 0, 1, 0.6], appId: "dev.zed.Zed", title: "build.py — fernleaf", workspace: 1 },
  { address: "55d1d7e0", tile: [0, 0, 0.58, 1], appId: "obsidian", title: "Weekly review - Notes - Obsidian", workspace: 2 },
  { address: "55d1e930", tile: [0.58, 0, 1, 1], appId: "Slack", title: "design-crit (Channel) - Acme - Slack", workspace: 2 },
  { address: "55d1fa18", tile: [0, 0, 1, 1], appId: "spotify", title: "Spotify Premium", workspace: 3 },
  { address: "55d20b44", tile: [0, 0, 1, 1], appId: "libreoffice-writer", title: "Coast trip.odt - LibreOffice Writer", workspace: 4 }
]

const gapOut = 16
const gapIn = 8
const barHeight = 48

function span(start, end, origin, length) {
  const from = origin + start * length + (start > 0 ? gapIn : 0)
  const to = origin + end * length - (end < 1 ? gapIn : 0)
  return [Math.round(from), Math.round(to - from)]
}

function place(tile, width, height) {
  const left = span(tile[0], tile[2], gapOut, width - gapOut * 2)
  const top = span(tile[1], tile[3], barHeight + gapOut, height - barHeight - gapOut * 2)
  return { at: [left[0], top[0]], size: [left[1], top[1]] }
}

function build(monitor, width, height) {
  const workspaces = [...new Set(windows.map(each => each.workspace))].sort((a, b) => a - b)
    .map(id => ({ id, name: String(id), monitor, urgent: false, toplevels: { values: [] } }))
  const toplevels = windows.map((each, rank) => {
    const workspace = workspaces.find(space => space.id === each.workspace)
    const geometry = place(each.tile, width, height)
    const toplevel = {
      address: each.address,
      title: each.title,
      workspace,
      wayland: { appId: each.appId, title: each.title },
      lastIpcObject: { address: "0x" + each.address, at: geometry.at, size: geometry.size, class: each.appId, title: each.title, focusHistoryID: rank, workspace: { id: workspace.id, name: workspace.name } }
    }
    workspace.toplevels.values.push(toplevel)
    return toplevel
  })
  return { workspaces, toplevels }
}
