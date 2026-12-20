import QtQuick
import qs.core

Item {
  id: root

  property url source
  property size sourceSize
  property bool flipped: false

  readonly property Image front: flipped ? second : first
  readonly property Image back: flipped ? first : second

  function load() {
    if (fade.running) {
      fade.stop()
      settle()
    }
    back.opacity = 0
    back.source = source
  }

  function arrived(image) {
    if (image === back && image.status === Image.Ready && String(image.source) !== "")
      fade.restart()
  }

  function settle() {
    const old = front
    back.opacity = 1
    flipped = !flipped
    old.opacity = 0
    old.source = ""
  }

  onSourceChanged: load()
  Component.onCompleted: load()

  Image {
    id: first
    anchors.fill: parent
    z: root.flipped ? 1 : 0
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: false
    sourceSize: root.sourceSize
    opacity: 0
    onStatusChanged: root.arrived(first)
  }

  Image {
    id: second
    anchors.fill: parent
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    cache: false
    sourceSize: root.sourceSize
    opacity: 0
    onStatusChanged: root.arrived(second)
  }

  NumberAnimation {
    id: fade
    target: root.back
    property: "opacity"
    from: 0
    to: 1
    duration: Style.duration(Style.motion.slowest)
    easing.type: Easing.OutCubic
    onFinished: root.settle()
  }
}
