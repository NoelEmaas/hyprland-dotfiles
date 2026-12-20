pragma Singleton

import QtQuick
import Quickshell
import "OsdModel.js" as OsdModel

Singleton {
  id: root

  property string key: ""
  property bool hasProgress: true
  property real level: 0
  property string text: ""
  property int duration: 1200
  property bool open: false

  signal arrived()
  signal changed()

  function present(kind, progress, value, message, hold) {
    const sameKind = open && OsdModel.kindOf(key, hasProgress) === OsdModel.kindOf(kind, progress)
    key = kind
    hasProgress = progress
    level = value
    text = message
    duration = hold > 0 ? hold : 1200
    open = true
    hideTimer.restart()
    if (sameKind)
      changed()
    else
      arrived()
  }

  function show(kind, value) {
    const shown = OsdModel.clampLevel(value)
    present(String(kind), true, shown, `${Math.round(shown * 100)}`, 0)
  }

  function message(kind, text, hold) {
    present(String(kind), false, 0, String(text), Number(hold) || 0)
  }

  function close() {
    hideTimer.stop()
    open = false
  }

  function snapshot() {
    return JSON.stringify({ open, key, progress: hasProgress, level, text })
  }

  Timer {
    id: hideTimer
    interval: root.duration
    onTriggered: root.open = false
  }
}
