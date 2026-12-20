import QtQuick
import qs.core

WheelHandler {
  id: root

  property Flickable view: null
  property real touchpadGain: 4.5
  property real notch: 110
  property var recent: []
  property real wheelTarget: 0

  function bottom() {
    return view.originY + Math.max(0, view.contentHeight - view.height)
  }

  function clamp(y) {
    return Math.max(view.originY, Math.min(bottom(), y))
  }

  function follow(pixels) {
    notchAnimation.stop()
    if (view.flicking || view.moving)
      view.cancelFlick()
    const delta = pixels * touchpadGain
    view.contentY = clamp(view.contentY - delta)
    const now = Date.now()
    recent = recent.filter(sample => now - sample.time < 90).concat([{ time: now, delta }])
    glide.restart()
  }

  function step(steps) {
    const from = notchAnimation.running ? wheelTarget : view.contentY
    wheelTarget = clamp(from - steps * notch)
    notchAnimation.stop()
    notchAnimation.from = view.contentY
    notchAnimation.to = wheelTarget
    notchAnimation.start()
  }

  function release() {
    const samples = recent
    recent = []
    if (samples.length < 2)
      return
    const span = Math.max(16, samples[samples.length - 1].time - samples[0].time)
    const travelled = samples.slice(1).reduce((total, sample) => total + sample.delta, 0)
    const velocity = travelled / span * 1000
    if (Math.abs(velocity) > 250)
      view.flick(0, velocity)
  }

  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
  target: null
  onWheel: event => {
    event.accepted = true
    if (event.pixelDelta.y !== 0)
      follow(event.pixelDelta.y)
    else if (event.angleDelta.y !== 0)
      step(event.angleDelta.y / 120)
  }

  property Timer glide: Timer {
    interval: 45
    onTriggered: root.release()
  }

  property NumberAnimation notchAnimation: NumberAnimation {
    target: root.view
    property: "contentY"
    duration: Style.duration(Style.motion.medium)
    easing.type: Easing.OutCubic
  }
}
