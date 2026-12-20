pragma Singleton
import QtQuick
import Quickshell
import qs.core
import "Store.js" as Store
import "Markup.js" as Markup
import "Delivery.js" as Delivery

Singleton {
  id: root

  property var deck: null
  property bool doNotDisturb: false
  property var appQuiet: ({})
  property real seenTs: Date.now() / 1000
  property var liveEntries: []
  property var historyEntries: []
  property bool storeReady: false

  readonly property string stateDir: Paths.stateOf("notifications")
  readonly property int onScreen: deck ? deck.onScreen : 0
  readonly property var entries: {
    const live = liveEntries.slice().reverse().map(entry => describe(entry, true))
    const seen = new Set(live.map(entry => entry.key))
    const past = historyEntries.filter(entry => entry && entry.key && !seen.has(entry.key)).map(entry => describe(entry, false))
    return live.concat(past).sort((first, second) => second.ts - first.ts)
  }
  readonly property int count: entries.length
  readonly property int unreadCount: entries.filter(entry => entry.ts > seenTs).length

  function describe(entry, live) {
    return {
      key: String(entry.key),
      live,
      app: String(entry.app || ""),
      source: String(entry.source || ""),
      appIcon: String(entry.appIcon || ""),
      groupKey: String(entry.groupKey || ""),
      summary: String(entry.summary || ""),
      body: String(entry.body || ""),
      bodyLine: Markup.oneLine(entry.body),
      urgency: Number(entry.urgency) || 0,
      failure: Store.isFailure("", entry.appIcon, entry.summary),
      redacted: Store.redacted(entry),
      ts: Number(entry.ts) || 0,
      closedTs: Number(entry.closed_ts) || 0,
      closedReason: String(entry.closed_reason || "")
    }
  }

  function appKey(entry) {
    return Store.appKey(entry)
  }

  function register(owner) {
    deck = owner
  }

  function unregister(owner) {
    if (deck === owner)
      deck = null
  }

  function setDoNotDisturb(value) {
    if (doNotDisturb === !!value)
      return
    doNotDisturb = !!value
    files.save("quiet")
  }

  function toggleDoNotDisturb() {
    setDoNotDisturb(!doNotDisturb)
  }

  function markRead() {
    seenTs = Date.now() / 1000
  }

  function keysOf(value) {
    return (Array.isArray(value) ? value : [value]).map(String).filter(Boolean)
  }

  function dismiss(value) {
    const keys = keysOf(value)
    if (!keys.length)
      return
    const live = keys.filter(key => Store.liveEntry(liveEntries, key))
    live.forEach(storeDrop)
    if (deck)
      deck.closeToasts(keys.filter(key => deck.isLive(key)), "dismissed", true)
    const drop = new Set(keys)
    historyEntries = historyEntries.filter(entry => !drop.has(entry.key))
    files.save("history")
  }

  function clear(app) {
    if (app) {
      dismiss(entries.filter(entry => appKey(entry) === app).map(entry => entry.key))
      return
    }
    liveEntries = []
    historyEntries = []
    files.save("live")
    files.save("history")
    if (deck)
      deck.clearAll("dismissed", true)
  }

  function activate(key) {
    if (deck)
      deck.activateEntry(String(key), Store.liveEntry(liveEntries, key) || historyEntries.find(entry => entry.key === key) || null)
  }

  function replay() {
    if (deck)
      deck.replay()
  }

  function quietUntil(app) {
    const until = Number(appQuiet[app] || 0)
    return until > Date.now() / 1000 ? until : 0
  }

  function setAppQuiet(next) {
    appQuiet = next
    files.save("appQuiet")
  }

  function quietApp(app, seconds) {
    if (!app)
      return
    const now = Date.now() / 1000
    const next = Object.fromEntries(Object.entries(appQuiet).filter(([, until]) => until > now))
    next[Store.appKey({ app })] = Math.round(now + (seconds > 0 ? seconds : 3600))
    setAppQuiet(next)
  }

  function unquietApp(app) {
    const next = Object.assign({}, appQuiet)
    delete next[app]
    setAppQuiet(next)
  }

  function appQuieted(row) {
    if (Delivery.bypassesQuiet(row) || String((row && row.code) || ""))
      return false
    const name = appKey(row)
    return name !== "" && Number(appQuiet[name] || 0) > Date.now() / 1000
  }

  function storePut(row) {
    if (row.transient) {
      storeDrop(row.key)
      return
    }
    liveEntries = Store.putLive(liveEntries, Store.persistable(row))
    files.save("live")
  }

  function storeClose(key, reason) {
    const entry = Store.liveEntry(liveEntries, key)
    if (!entry)
      return
    storeDrop(key)
    storeRecord(entry, reason)
  }

  function storeDrop(key) {
    if (!Store.liveEntry(liveEntries, key))
      return
    liveEntries = Store.dropLive(liveEntries, key)
    files.save("live")
  }

  function storeRecord(row, reason) {
    const now = Date.now() / 1000
    historyEntries = Store.addHistory(historyEntries, Store.closedEntry(row, reason, now), now)
    files.save("history")
  }

  function currentHistory() {
    const kept = Store.retain(historyEntries, Date.now() / 1000)
    if (kept.length !== historyEntries.length) {
      historyEntries = kept
      files.save("history")
    }
    return kept
  }

  NotificationFiles {
    id: files
    store: root
  }

  NotificationIpc {
    store: root
  }
}
