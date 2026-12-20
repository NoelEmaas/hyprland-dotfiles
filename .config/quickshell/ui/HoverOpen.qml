import QtQuick
import qs.core

Item {
  id: root

  property var panel: null
  property bool active: true
  property bool hovered: false
  property int openDelay: 140
  property int glideDelay: 40
  property int closeDelay: 280

  property bool hoverMode: false
  property bool ownsYield: false
  property bool waitForLeave: false
  property Item watch: null

  readonly property bool panelOpen: panel !== null && panel.opened === true
  readonly property bool overCard: watch !== null && watch.hovered === true

  function claimPress() {
    if (!hoverMode)
      return false
    pin()
    return true
  }

  function pin() {
    hoverMode = false
    if (panel && ownsYield)
      panel.yielding = false
    ownsYield = false
  }

  function openByHover() {
    if (!active || !hovered || panelOpen || !panel)
      return
    panel.yielding = true
    ownsYield = true
    hoverMode = true
    Panels.open(panel.name, { screen: panel.screenName })
  }

  function closeByHover() {
    if (hoverMode && panelOpen && !hovered && !overCard)
      panel.close()
  }

  function watchCard() {
    if (watch || !panel || !panel.card)
      return
    watch = watchComponent.createObject(panel.card)
  }

  onPanelOpenChanged: {
    if (panelOpen) {
      watchCard()
      return
    }
    hoverMode = false
    waitForLeave = hovered
  }
  onHoveredChanged: if (!hovered) waitForLeave = false
  onPanelChanged: {
    if (watch)
      watch.destroy()
    watch = null
  }
  Component.onDestruction: if (watch) watch.destroy()

  visible: false
  width: 0
  height: 0

  Timer {
    interval: Panels.current !== null ? root.glideDelay : root.openDelay
    running: root.active && root.hovered && !root.waitForLeave && !root.panelOpen && root.panel !== null
    onTriggered: root.openByHover()
  }

  Timer {
    interval: root.closeDelay
    running: root.hoverMode && root.panelOpen && !root.hovered && !root.overCard
    onTriggered: root.closeByHover()
  }

  Connections {
    target: root.panel
    ignoreUnknownSignals: true

    function onVisibleChanged() {
      if (root.panel.visible || !root.ownsYield)
        return
      root.panel.yielding = false
      root.ownsYield = false
    }
  }

  Connections {
    target: root.watch

    function onPressed() {
      if (root.hoverMode)
        root.pin()
    }
  }

  Component {
    id: watchComponent

    Item {
      id: cardWatch

      readonly property bool hovered: hover.hovered

      signal pressed()

      anchors.fill: parent
      z: 100000

      HoverHandler {
        id: hover
      }

      PointHandler {
        acceptedButtons: Qt.AllButtons
        onActiveChanged: if (active) cardWatch.pressed()
      }
    }
  }
}
