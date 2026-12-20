import QtQuick
import qs.services.system
import "Security.js" as Security
import "Markup.js" as Markup
import "Delivery.js" as Delivery
import "Windows.js" as Windows

Item {
  id: root

  required property var deck

  property double raiseUntil: 0
  property var raiseFor: null
  property var codeTaken: []

  function actionList(ref) {
    return ref && ref.actions ? Array.from(ref.actions).slice(0, Security.MAX_ACTIONS) : []
  }

  function senderActions(ref) {
    return actionList(ref).map(action => ({
      id: String(action.identifier || ""),
      text: Security.bounded(String(action.text || action.identifier || ""), Security.MAX_ACTION_LABEL)
    })).filter(action => action.id && action.id.length <= Security.MAX_ACTION_ID && action.id !== "default"
      && !/^settings$/i.test(action.text) && !/^settings$/i.test(action.id))
  }

  function actionsOf(key, revision) {
    return senderActions(deck.refs[key])
  }

  function deedsFor(key) {
    const row = deck.rowFor(key)
    return row ? Delivery.deeds(row, actionsOf(key)) : []
  }

  function runDeed(key, index) {
    const deed = deedsFor(key)[index]
    if (!deed)
      return false
    if (deed.kind === "code")
      copyCode(deed.value, key)
    else
      invokeAction(key, String(deed.value))
    return true
  }

  function invokeAction(key, identifier) {
    if (typeof identifier !== "string" || identifier.length > Security.MAX_ACTION_ID)
      return
    invokeSenderAction(key, identifier)
    deck.closeToast(key, "activated")
  }

  function invokeSenderAction(key, identifier) {
    const action = actionList(deck.refs[key]).find(each => String(each.identifier) === identifier)
    if (!action)
      return false
    try {
      action.invoke()
    } catch (error) {
      return false
    }
    const row = deck.rowFor(key) || {}
    raiseFor = { pid: Number(row.senderPid || 0), source: String(row.source || ""), app: String(row.app || "") }
    raiseUntil = Date.now() + 3000
    return true
  }

  function openWindows() {
    return Windows.fromToplevels(Compositor.toplevels ? Compositor.toplevels.values : [])
  }

  function raiseUrgent(address) {
    if (Date.now() > raiseUntil || !raiseFor)
      return
    const windows = openWindows()
    const own = [
      ...Windows.forSource(windows, raiseFor.source),
      ...Windows.forSource(windows, raiseFor.app),
      ...(raiseFor.pid ? windows.filter(window => window.pid === raiseFor.pid) : [])
    ]
    const hit = own.find(window => window.address === "0x" + address)
    if (!hit)
      return
    raiseUntil = 0
    focusWindow(hit)
  }

  function focusWindow(window) {
    if (window && /^0x[0-9a-f]+$/i.test(String(window.address || "")))
      Compositor.dispatch(`hl.dsp.focus({ window = hl.get_window("address:${window.address}") })`)
  }

  function senderWindow(row) {
    const windows = openWindows()
    return Windows.byPid(windows, row.senderPid) || Windows.mostRecent(Windows.forSource(windows, row.source))
  }

  function clickable(key) {
    const row = deck.rowFor(key)
    if (!row)
      return false
    if (actionList(deck.refs[key]).some(action => String(action.identifier) === "default"))
      return true
    return !!(Windows.byPid(openWindows(), row.senderPid) || Markup.hostname(row.source) || String(row.link || ""))
  }

  function focusSender(row) {
    const window = senderWindow(row)
    if (window)
      focusWindow(window)
    else if (Markup.hostname(row.source))
      Security.openExternalUrl(`https://${Markup.hostname(row.source)}/`)
    else if (String(row.link || ""))
      Security.openExternalUrl(String(row.link))
  }

  function activate(key, instant) {
    raiseUntil = 0
    const row = deck.rowFor(key)
    if (!invokeSenderAction(key, "default") && row)
      focusSender(row)
    deck.closeToast(key, "activated", instant)
  }

  function copyCode(value, key) {
    const row = deck.rowFor(String(key || ""))
    const codes = row ? String(row.codes) : ""
    if (!row || !codes.split(" ").includes(String(value)))
      return
    clipboard.copySecret(value)
    if (codes.indexOf(" ") <= 0)
      codeTaken = codeTaken.concat([String(key)])
  }

  SecretClipboard {
    id: clipboard
  }

  Timer {
    interval: 900
    repeat: true
    running: root.codeTaken.length > 0
    onTriggered: {
      const pending = root.codeTaken
      root.codeTaken = []
      pending.forEach(key => root.deck.closeToast(key, "activated"))
    }
  }
}
