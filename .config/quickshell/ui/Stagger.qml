import QtQuick
import qs.core

Item {
  id: root

  property Item target: null
  property Item scope: null
  property bool play: false
  property real distance: 10
  property int step: 26
  property int duration: 280
  property int maxSteps: 9
  property real overshoot: 1.25
  property bool fade: true

  property var risers: []

  function rowsUnder(item) {
    if (!item)
      return []
    return Array.from(item.children).filter(child => child && child.visible && child.width > 0 && child.height > 0)
  }

  function findRows(item, depth) {
    if (!item || depth > 8)
      return null
    const rows = rowsUnder(item)
    if (item.contentItem && item.contentItem !== item && rows.length <= 1)
      return findRows(item.contentItem, depth + 1)
    if (rows.length >= 2)
      return item
    if (rows.length === 1)
      return findRows(rows[0], depth + 1)
    return null
  }

  function riserFor(row) {
    const known = risers.find(riser => riser.row === row)
    if (known)
      return known
    const riser = riserComponent.createObject(root, { row: row })
    row.transform = [...Array.from(row.transform), riser]
    risers = [...risers, riser]
    return riser
  }

  function run() {
    const holder = target || findRows(scope, 0)
    if (!holder)
      return
    rowsUnder(holder).forEach((row, index) => riserFor(row).start(Math.min(index, maxSteps) * step))
  }

  onPlayChanged: if (play) Qt.callLater(run)
  Component.onCompleted: if (play) Qt.callLater(run)

  visible: false
  width: 0
  height: 0

  Component {
    id: riserComponent

    Translate {
      id: riser

      property Item row: null
      property real progress: 1
      property int delay: 0

      function start(wait) {
        flow.stop()
        delay = wait
        progress = 0
        if (root.fade && row)
          row.opacity = 0
        flow.start()
      }

      y: (1 - progress) * root.distance

      readonly property SequentialAnimation flow: SequentialAnimation {
        PauseAnimation { duration: Style.duration(riser.delay) }
        ParallelAnimation {
          NumberAnimation {
            target: riser
            property: "progress"
            to: 1
            duration: Style.duration(root.duration)
            easing.type: Easing.OutBack
            easing.overshoot: root.overshoot
          }
          NumberAnimation {
            target: root.fade ? riser.row : null
            property: "opacity"
            to: 1
            duration: Style.duration(Math.round(root.duration * 0.6))
            easing.type: Easing.OutCubic
          }
        }
      }

      Component.onDestruction: flow.stop()
    }
  }
}
