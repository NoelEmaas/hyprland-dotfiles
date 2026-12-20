import QtQuick
import qs.core
import qs.ui
import "LocalSend.js" as LocalSend

Item {
  id: root

  property Controller controller: null
  property var last: null
  property bool shown: false
  property bool result: false

  readonly property var current: controller.transfer
  readonly property var transfer: current || last
  readonly property bool live: LocalSend.isLive(transfer)
  readonly property bool good: !!transfer && transfer.state === "done"
  readonly property color tone: good ? Theme.green : Theme.red
  readonly property string phaseKey: current ? `${current.id || ""}:${current.state}` : ""

  function update() {
    if (!current)
      return
    last = current
    shown = true
    if (live) {
      result = false
      resultDelay.stop()
      hold.stop()
    } else {
      resultDelay.interval = good && !result ? 380 : 0
      resultDelay.restart()
    }
  }

  onPhaseKeyChanged: update()
  Component.onCompleted: update()

  width: parent.width
  height: shown ? (result ? 68 : 92) : 0
  visible: height > 0.5
  clip: true

  Behavior on height {
    NumberAnimation { duration: Style.duration(root.shown ? 220 : 200); easing.type: Easing.OutCubic }
  }

  Timer {
    id: resultDelay
    onTriggered: {
      root.result = true
      outcome.play()
      hold.interval = root.good ? 2400 : 4800
      hold.restart()
    }
  }

  Timer {
    id: hold
    onTriggered: {
      root.shown = false
      root.controller.store.run(["dismiss"])
    }
  }

  Box {
    x: root.controller.side
    y: 12
    width: parent.width - root.controller.side * 2
    height: root.result ? 56 : 80
    opacity: root.shown ? 1 : 0

    Behavior on height {
      NumberAnimation { duration: Style.duration(220); easing.type: Easing.OutCubic }
    }

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(root.shown ? Style.motion.base : Style.motion.quick); easing.type: Easing.OutCubic }
    }

    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      color: Theme.alpha(root.tone, 0.06)
      opacity: root.result ? 1 : 0

      Behavior on opacity {
        NumberAnimation { duration: Style.duration(260); easing.type: Easing.OutCubic }
      }
    }

    LiveTransfer {
      anchors.fill: parent
      controller: root.controller
      transfer: root.transfer
      good: root.good
      live: root.live
      opacity: root.result ? 0 : 1
    }

    TransferResult {
      id: outcome
      anchors.fill: parent
      controller: root.controller
      transfer: root.transfer
      good: root.good
      tone: root.tone
      opacity: root.result ? 1 : 0
    }
  }
}
