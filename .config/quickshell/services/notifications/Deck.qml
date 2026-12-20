import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "Store.js" as Store
import "Markup.js" as Markup
import "Delivery.js" as Delivery

Item {
  id: root

  readonly property alias toasts: toasts
  readonly property alias scene: scene
  readonly property alias keyboard: keyboard
  readonly property alias actions: actions
  readonly property alias compositor: compositor

  readonly property int lowDuration: 5000
  readonly property int normalDuration: 8000
  readonly property int maxDuration: 30000
  readonly property int maxLive: 100
  readonly property int replayCount: 6
  readonly property int onScreen: scene.onScreen

  property var refs: ({})
  property int refsRevision: 0
  property var liveKeys: Object.create(null)
  property var held: []
  property int keySeed: 0
  property double now: Date.now()
  property string pinnedScreen: ""

  readonly property string targetScreen: compositor.screenNames.includes(pinnedScreen) ? pinnedScreen : compositor.focusedScreen

  function durationFor(urgency, requested) {
    if (urgency === NotificationUrgency.Critical)
      return 0
    const base = urgency === NotificationUrgency.Low ? lowDuration : normalDuration
    return Math.min(maxDuration, Math.max(base, requested > 0 ? requested : 0))
  }

  function reserve(key) {
    if (!key)
      return false
    if (liveKeys[key])
      return true
    if (Object.keys(liveKeys).length >= maxLive)
      return false
    liveKeys[key] = { originalId: 0, row: null, scheduled: false, held: false, refresh: null }
    return true
  }

  function unreserve(key) {
    if (!liveKeys[key])
      return
    delete liveKeys[key]
    held = held.filter(each => each !== key)
  }

  function nextKey() {
    let key
    do {
      keySeed += 1
      key = "n" + Date.now().toString(36) + keySeed.toString(36)
    } while (liveKeys[key])
    return key
  }

  function rowIndexFor(key) {
    for (let index = 0; index < toasts.count; index++) {
      if (toasts.get(index).key === key)
        return index
    }
    return -1
  }

  function rowFor(key) {
    const index = rowIndexFor(key)
    return index >= 0 ? toasts.get(index) : null
  }

  function isLive(key) {
    return !!liveKeys[key]
  }

  function keyForOriginal(id) {
    if (!id)
      return ""
    return Object.keys(liveKeys).find(key => liveKeys[key].originalId === id && refs[key]) || ""
  }

  function keyForDuplicate(row, notification) {
    const buttons = JSON.stringify(actions.senderActions(notification))
    return Object.keys(liveKeys).find(key => {
      if (scene.leaving[key])
        return false
      const shown = liveKeys[key].row || rowFor(key)
      return Store.isDuplicate(row, shown) && JSON.stringify(actions.actionsOf(key)) === buttons
    }) || ""
  }

  function holding() {
    return (scene.pointerIn || keyboard.active) && scene.expanded
  }

  function receive(notification) {
    const known = keyForOriginal(notification.id)
    const row = Store.snapshot(notification, known, NotificationUrgency)
    const key = known || keyForDuplicate(row, notification) || nextKey()
    row.key = key
    row.groupKey = Markup.regroup(row)
    if (!reserve(key)) {
      notification.tracked = false
      return
    }
    liveKeys[key].originalId = notification.id || 0
    notification.tracked = true
    row.duration = durationFor(notification.urgency, row.expireTimeout)

    const previous = refs[key]
    refs[key] = notification
    refsRevision += 1
    if (previous !== notification)
      watch(notification, key)
    if (previous && previous !== notification)
      untrack(previous)

    const muted = Delivery.quietReason(row, Notifications.doNotDisturb, compositor.fullscreenOn(targetScreen))
      || (Notifications.appQuieted(row) ? "silenced" : "")
    if (muted) {
      keepOffScreen(key, row, muted)
      return
    }
    Notifications.storePut(row)
    if (holding() && rowIndexFor(key) < 0) {
      const pending = liveKeys[key]
      pending.row = row
      if (!pending.held) {
        pending.held = true
        held = held.concat([key])
      }
      return
    }
    show(row)
  }

  function keepOffScreen(key, row, reason) {
    if (!Delivery.isEphemeral(row)) {
      Notifications.storeRecord(row, reason)
      Notifications.storeDrop(key)
    }
    release(key)
    if (rowIndexFor(key) < 0) {
      unreserve(key)
      Notifications.storeDrop(key)
    } else {
      liveKeys[key].row = null
    }
  }

  function untrack(notification) {
    try {
      notification.tracked = false
    } catch (error) {
      return
    }
  }

  function watch(notification, key) {
    const reservation = liveKeys[key]
    const current = () => liveKeys[key] === reservation && refs[key] === notification
    notification.closed.connect(() => {
      if (refs[key] !== notification)
        return
      delete refs[key]
      refsRevision += 1
      if (rowIndexFor(key) < 0)
        finishClose(key, "closed")
    })
    let queued = false
    const refresh = () => {
      if (!queued)
        return
      queued = false
      if (reservation.refresh === refresh)
        reservation.refresh = null
      if (current())
        receive(notification)
    }
    const schedule = () => {
      if (queued || !current())
        return
      queued = true
      reservation.refresh = refresh
      Qt.callLater(refresh)
    }
    const changes = [notification.summaryChanged, notification.bodyChanged, notification.appNameChanged,
      notification.appIconChanged, notification.imageChanged, notification.urgencyChanged,
      notification.expireTimeoutChanged, notification.hintsChanged, notification.actionsChanged]
    changes.forEach(change => change.connect(schedule))
  }

  function show(row) {
    const key = String(row.key || "")
    if (!reserve(key))
      return
    const pending = liveKeys[key]
    pending.row = row
    pending.originalId = row.originalId || 0
    if (pending.held) {
      pending.held = false
      held = held.filter(each => each !== key)
    }
    if (pending.scheduled)
      return
    pending.scheduled = true
    Qt.callLater(() => place(key, pending))
  }

  function place(key, pending) {
    if (liveKeys[key] !== pending)
      return
    if (pending.refresh)
      pending.refresh()
    pending.scheduled = false
    if (liveKeys[key] !== pending || pending.held || !pending.row)
      return
    const row = pending.row
    pending.row = null
    const index = rowIndexFor(key)
    if (index >= 0) {
      scene.update(() => {
        if (scene.leaving[key])
          scene.unmarkLeaving(key)
        Store.applyTo(toasts, index, row)
      })
      return
    }
    if (toasts.count === 0)
      pinnedScreen = compositor.focusedScreen
    scene.arrive(key, () => toasts.insert(0, row))
  }

  function releaseHeld() {
    const queue = held
    held = []
    for (const key of queue) {
      const pending = liveKeys[key]
      if (!pending || !pending.row)
        continue
      pending.held = false
      show(pending.row)
    }
  }

  function release(key, reason) {
    const ref = refs[key]
    if (!ref)
      return
    delete refs[key]
    refsRevision += 1
    try {
      if (reason === "expired")
        ref.expire()
      else if (reason)
        ref.dismiss()
      else
        ref.tracked = false
    } catch (error) {
      return
    }
  }

  function closeToast(key, reason, instant) {
    closeToasts([key], reason, instant)
  }

  function closeToasts(keys, reason, instant) {
    const why = reason || "dismissed"
    const shown = keys.filter(key => !scene.leaving[key] && rowIndexFor(key) >= 0)
    keys.filter(key => rowIndexFor(key) < 0).forEach(key => finishClose(key, why))
    scene.markLeaving(shown, why, instant)
  }

  function finishClose(key, reason) {
    scene.unmarkLeaving(key)
    if (!liveKeys[key])
      return
    const index = rowIndexFor(key)
    unreserve(key)
    release(key, reason)
    if (index >= 0)
      toasts.remove(index)
    scene.forget(key)
    if (!key.startsWith("placeholder"))
      Notifications.storeClose(key, reason)
  }

  function clearAll(reason, instant) {
    const keys = Object.keys(liveKeys)
    closeToasts(keys, reason, instant)
    return keys.length
  }

  function newestLive() {
    for (let index = 0; index < toasts.count; index++) {
      const key = String(toasts.get(index).key)
      if (!scene.leaving[key])
        return key
    }
    return ""
  }

  function dismissNewest(instant) {
    const key = newestLive()
    if (key)
      closeToast(key, "dismissed", instant)
    return key !== ""
  }

  function dismissBySummary(summary) {
    const needle = String(summary || "")
    if (!needle)
      return false
    const matches = row => !!row && String(row.summary || "").includes(needle)
    const keys = Object.keys(liveKeys).filter(key => matches(rowFor(key)) || matches(liveKeys[key].row))
    if (!keys.length)
      return false
    keys.forEach(key => liveKeys[key].row = null)
    closeToasts(keys, "dismissed")
    return true
  }

  function actOnNewest() {
    const key = newestLive()
    if (!key)
      return false
    const deeds = actions.deedsFor(key).length
    const click = actions.clickable(key)
    if (deeds + (click ? 1 : 0) > 1)
      keyboard.start(key)
    else if (click)
      actions.activate(key, true)
    else if (deeds)
      actions.runDeed(key, 0)
    else
      closeToast(key, "dismissed", true)
    return true
  }

  function invokeNewest() {
    const key = newestLive()
    if (key)
      actions.activate(key, true)
    return key !== ""
  }

  function runDeedOnNewest(index) {
    const key = newestLive()
    return key !== "" && actions.runDeed(key, index)
  }

  function toggleKeyboard() {
    if (keyboard.active) {
      keyboard.stop()
      return "off"
    }
    return keyboard.start() ? "on" : "none"
  }

  function toggleExpanded() {
    if (scene.expanded) {
      scene.collapse()
    } else if (toasts.count > 0) {
      const front = toasts.get(0)
      scene.pointerEntered(String(front.groupKey))
      scene.hoverKey = String(front.key)
    } else {
      scene.pointerEntered(undefined)
    }
    return scene.expanded ? "expanded" : "collapsed"
  }

  function activateEntry(key, entry) {
    if (isLive(key))
      actions.activate(key, true)
    else if (entry)
      actions.focusSender(entry)
  }

  function restoreRows(rows, replay) {
    const kept = new Set()
    const ordered = replay ? rows.slice().reverse() : rows
    for (const stored of ordered) {
      const row = Store.restored(stored)
      if (!row)
        continue
      if (liveKeys[row.key]) {
        if (!replay)
          continue
        row.key = nextKey()
        row.groupKey = Markup.regroup(row)
      }
      if (!reserve(row.key))
        break
      kept.add(row.key)
      show(row)
    }
    return kept
  }

  function replay() {
    const rows = Notifications.currentHistory().slice(0, replayCount)
    if (rows.length === 0)
      showPlaceholder("No recent notifications")
    else
      restoreRows(rows, true)
  }

  function showPlaceholder(summary) {
    const key = "placeholder" + nextKey()
    if (!reserve(key))
      return
    const row = Store.normalise({ key, summary, urgency: NotificationUrgency.Low, ts: Date.now() / 1000 })
    row.duration = lowDuration
    row.restored = true
    show(row)
  }

  Component.onCompleted: Notifications.register(root)
  Component.onDestruction: Notifications.unregister(root)

  ListModel {
    id: toasts

    onCountChanged: {
      if (count === 0)
        root.pinnedScreen = ""
      if (keyboard.active)
        Qt.callLater(() => keyboard.keepSelection(0))
    }
  }

  Scene {
    id: scene
    model: toasts
    holdOpen: keyboard.active
    onCollapsed: root.releaseHeld()
    onDeparted: (key, reason) => root.finishClose(key, reason)
    onResized: key => keyboard.keepInReach(key)
  }

  DeckKeyboard {
    id: keyboard
    deck: root
  }

  DeckActions {
    id: actions
    deck: root
  }

  CompositorWatch {
    id: compositor
    onUrgent: address => actions.raiseUrgent(address)
  }

  Timer {
    interval: 30000
    running: root.held.length > 0
    onTriggered: root.releaseHeld()
  }

  Timer {
    interval: 20000
    repeat: true
    triggeredOnStart: true
    running: toasts.count > 0
    onTriggered: root.now = Date.now()
  }
}
