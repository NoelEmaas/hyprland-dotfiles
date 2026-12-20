pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import qs.services.osd
import qs.services.system
import "Monitor.js" as Monitor

Singleton {
  id: root

  readonly property bool live: Panels.currentName === "monitor"

  property var displays: []
  property string shape: ""
  property var levels: ({})
  property string pendingMirror: ""
  property var pendingRects: null
  property var queue: []
  property bool settling: false
  property bool stale: false
  property string brightnessTarget: ""
  property int brightnessValue: 0
  property bool brightnessQueued: false

  readonly property string focusedName: (displays.find(display => display && display.focused) || { name: "" }).name
  readonly property bool busy: actionProc.running || settling || queue.length > 0

  readonly property var segments: Monitor.segments(displays)
  readonly property var layoutDisplays: Monitor.withPendingMirror(displays, pendingMirror)
  readonly property var layoutRects: Monitor.layoutRects(layoutDisplays)
  readonly property var shownRects: pendingRects || layoutRects
  readonly property var mirroredBy: Monitor.mirroredBy(layoutDisplays)
  readonly property bool layoutMovable: layoutRects.length > 1
  readonly property bool mirroredNow: displays.some(display => display && display.enabled && Monitor.isMirror(display))
  readonly property bool mirrorEnabled: pendingMirror !== "" ? pendingMirror === "on" : mirroredNow
  readonly property bool internalEnabled: displays.some(display => display && display.enabled && Monitor.isInternal(display.name))
  readonly property bool externalPresent: displays.some(display => display && !Monitor.isInternal(display.name))
  readonly property bool mirrorAvailable: internalEnabled && externalPresent
  readonly property bool layoutShown: layoutMovable || mirrorAvailable

  function brightnessOf(name) {
    const level = levels[name]
    return level === undefined || level === null ? -1 : level
  }

  function displayNamed(name) {
    return displays.find(display => display && display.name === name) || null
  }

  function refresh() {
    if (stateProc.running)
      stale = true
    else
      stateProc.running = true
  }

  function take(text) {
    const parsed = Monitor.parseDisplays(text)
    levels = Monitor.brightnessLevels(parsed)
    const next = Monitor.shapeOf(parsed)
    if (next !== shape) {
      shape = next
      displays = parsed
    }
    if (stale)
      return
    settling = false
    if (!busy)
      pendingRects = null
    if (pendingMirror !== "" && !busy) {
      if (mirroredNow === (pendingMirror === "on"))
        pendingMirror = ""
      else
        mirrorRecheck.restart()
    }
    pump()
  }

  function enqueue(make) {
    queue = queue.concat([make])
    pump()
  }

  function pump() {
    if (actionProc.running || settling || queue.length === 0)
      return
    const make = queue[0]
    queue = queue.slice(1)
    const specs = make()
    if (specs.length === 0) {
      pump()
      return
    }
    actionProc.command = [Paths.script("monitor.sh"), "apply", ...Monitor.commandArgs(specs)]
    actionProc.running = true
  }

  function show(name, percent) {
    levels = Object.assign({}, levels, { [name]: percent })
  }

  function setBrightness(name, value) {
    const percent = Monitor.clampBrightness(value)
    show(name, percent)
    brightnessTarget = name
    brightnessValue = percent
    if (brightnessProc.running) {
      brightnessQueued = true
      return
    }
    brightnessQueued = false
    brightnessProc.command = [Paths.script("monitor.sh"), "brightness", name, `${percent}`]
    brightnessProc.running = true
  }

  function previewBrightness(name, value) {
    const percent = Monitor.clampBrightness(value)
    show(name, percent)
    brightnessTarget = name
    brightnessValue = percent
    brightnessDebounce.restart()
  }

  function commitBrightness(name, value) {
    brightnessDebounce.stop()
    setBrightness(name, value)
  }

  function adjustBrightness(name, delta) {
    const level = brightnessOf(name)
    if (level >= 0)
      setBrightness(name, level + delta)
  }

  function setScale(name, scale) {
    enqueue(() => {
      const display = displayNamed(name)
      return display ? Monitor.resized(displays, name, display.width, display.height,
        Monitor.cleanScale(scale, display.width, display.height), Number(display.transform) || 0, Monitor.modeOf(display)) : []
    })
  }

  function setResolution(name, size, rate) {
    enqueue(() => {
      const display = displayNamed(name)
      const mode = display ? Monitor.fastestMode(display, size, rate) : ""
      if (mode === "")
        return []
      const width = Number(size.split("x")[0])
      const height = Number(size.split("x")[1])
      return Monitor.resized(displays, name, width, height, Monitor.cleanScale(display.scale, width, height), Number(display.transform) || 0, mode)
    })
  }

  function setRotation(name, degrees) {
    enqueue(() => {
      const display = displayNamed(name)
      return display ? Monitor.resized(displays, name, display.width, display.height,
        Monitor.normalizeScale(display.scale), Math.round(degrees / 90) % 4, Monitor.modeOf(display)) : []
    })
  }

  function setMirror(enabled) {
    if (enabled === mirrorEnabled || !mirrorAvailable)
      return
    pendingMirror = enabled ? "on" : "off"
    mirrorSettle.restart()
    enqueue(() => Monitor.mirrored(displays, enabled))
  }

  function applyLayout(place) {
    const rects = place()
    if (!rects || Monitor.sameLayout(rects, Monitor.normalizeLayout(Monitor.copyRects(layoutRects))))
      return
    pendingRects = rects
    enqueue(() => {
      const fresh = place()
      return fresh ? Monitor.arranged(displays, fresh) : []
    })
  }

  function placeDisplay(name, side) {
    if (layoutMovable)
      applyLayout(() => Monitor.placeDisplay(layoutRects, name, side))
  }

  function dropDisplay(name, x, y, snap) {
    applyLayout(() => Monitor.dropDisplay(layoutRects, name, x, y, snap))
  }

  onLiveChanged: if (live) refresh()
  Component.onCompleted: refresh()

  Connections {
    target: Osd

    function onArrived() {
      if (Osd.key === "brightness")
        outsideChange.restart()
    }

    function onChanged() {
      if (Osd.key === "brightness")
        outsideChange.restart()
    }
  }

  Connections {
    target: Compositor

    function onRawEvent(event) {
      if (/^monitor(added|removed)/.test(event.name))
        outsideChange.restart()
    }
  }

  Timer {
    id: outsideChange
    interval: 600
    onTriggered: root.refresh()
  }

  Timer {
    interval: 5000
    running: root.live
    repeat: true
    onTriggered: root.refresh()
  }

  Timer {
    id: brightnessDebounce
    interval: 180
    onTriggered: root.setBrightness(root.brightnessTarget, root.brightnessValue)
  }

  Timer {
    id: mirrorRecheck
    interval: 400
    onTriggered: root.refresh()
  }

  Timer {
    id: mirrorSettle
    interval: 6000
    onTriggered: root.pendingMirror = ""
  }

  Process {
    id: stateProc
    command: [Paths.script("monitor.sh"), "state"]
    stdout: StdioCollector {
      onStreamFinished: root.take(text)
    }
    onRunningChanged: {
      if (running || !root.stale)
        return
      root.stale = false
      Qt.callLater(root.refresh)
    }
  }

  Process {
    id: brightnessProc
    onRunningChanged: if (!running && root.brightnessQueued) Qt.callLater(() => root.setBrightness(root.brightnessTarget, root.brightnessValue))
  }

  Process {
    id: actionProc
    onRunningChanged: {
      if (running)
        return
      root.settling = true
      Qt.callLater(root.refresh)
    }
  }
}
