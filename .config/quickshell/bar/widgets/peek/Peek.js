.pragma library

function windowsOn(toplevels, workspaceId, origin, screen) {
  if (workspaceId <= 0)
    return []
  return toplevels
    .filter(toplevel => toplevel.workspace && toplevel.workspace.id === workspaceId && toplevel.wayland)
    .map(toplevel => {
      const info = toplevel.lastIpcObject || {}
      const at = Array.isArray(info.at) ? info.at : [origin.x + screen.width / 4, origin.y + screen.height / 4]
      const size = Array.isArray(info.size) ? info.size : [screen.width / 2, screen.height / 2]
      return {
        source: toplevel.wayland,
        x: Number(at[0]) - origin.x,
        y: Number(at[1]) - origin.y,
        width: Math.max(40, Number(size[0]) || 0),
        height: Math.max(30, Number(size[1]) || 0)
      }
    })
}

function outline(left, shoulder, width, height, roundness) {
  const body = left + shoulder
  const end = body + width
  return `M${left} 0`
    + ` A${shoulder} ${shoulder} 0 0 1 ${body} ${shoulder}`
    + ` V${height - roundness}`
    + ` A${roundness} ${roundness} 0 0 0 ${body + roundness} ${height}`
    + ` H${end - roundness}`
    + ` A${roundness} ${roundness} 0 0 0 ${end} ${height - roundness}`
    + ` V${shoulder}`
    + ` A${shoulder} ${shoulder} 0 0 1 ${end + shoulder} 0`
    + " Z"
}

function countText(count) {
  return count === 1 ? "1 window" : `${count} windows`
}
