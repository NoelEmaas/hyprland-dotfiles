.pragma library

function addressOf(toplevel) {
  let address = String(toplevel && toplevel.address || "").trim()
  if (address && !address.startsWith("0x"))
    address = "0x" + address
  return /^0x[0-9a-f]+$/i.test(address) ? address : ""
}

function touched(order, address) {
  return address ? [address, ...order.filter(each => each !== address)].slice(0, 200) : order
}

function seeded(order, toplevels) {
  const history = toplevels
    .map(toplevel => ({ address: addressOf(toplevel), rank: toplevel.lastIpcObject && toplevel.lastIpcObject.focusHistoryID !== undefined ? toplevel.lastIpcObject.focusHistoryID : 9999 }))
    .filter(each => each.address && !order.includes(each.address))
    .sort((a, b) => a.rank - b.rank)
  return [...order, ...history.map(each => each.address)]
}

function byRecency(order) {
  const rank = address => {
    const at = order.indexOf(address)
    return at < 0 ? 100000 : at
  }
  return (a, b) => rank(a.address) - rank(b.address)
}

function tileSize(count, screenWidth, gap) {
  const slots = Math.max(1, count)
  const room = screenWidth - 2 * 160
  return Math.max(36, Math.min(52, Math.floor((room - (slots - 1) * gap) / slots)))
}
