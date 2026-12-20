import QtQuick
import qs.core
import qs.ui
import "../../services/monitor/Monitor.js" as Monitor

Item {
  id: root

  property var displays: null
  property Controller controller: null
  property bool playing: false

  readonly property var current: controller.current

  function focusKeys() {
    keys.forceActiveFocus()
  }

  function scrollToTop() {
    flick.contentY = 0
  }

  function reveal(item) {
    const top = item.mapToItem(column, 0, 0).y
    const bottom = top + item.height
    const room = Math.max(0, flick.contentHeight - flick.height)
    if (top < flick.contentY + 6)
      flick.contentY = Math.max(0, top - 6)
    else if (bottom > flick.contentY + flick.height - 6)
      flick.contentY = Math.min(room, bottom + 6 - flick.height)
  }

  function placeRotate(name, item, x, y) {
    const spot = item.mapToItem(root, x, y)
    controller.openRotateAt(name, spot.x, spot.y)
  }

  implicitHeight: column.implicitHeight

  Connections {
    target: root.controller

    function onScrollTopRequested() {
      root.scrollToTop()
    }

    function onRevealRequested(item) {
      root.reveal(item)
    }

    function onRotateRequested(name, item, x, y) {
      root.placeRotate(name, item, x, y)
    }

    function onRotateMenuRequested(name) {
      const map = arrange.map
      if (map && map.visible)
        root.placeRotate(name, map, map.width / 2, map.height / 2)
      else
        root.placeRotate(name, root, root.width / 2, 60)
    }
  }

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Flickable {
    id: flick
    anchors.fill: parent
    contentHeight: column.implicitHeight
    interactive: contentHeight > height
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    Column {
      id: column
      width: flick.width
      spacing: Style.space.section

      Header {
        controller: root.controller
      }

      BrightnessSection {
        visible: root.controller.currentBrightness >= 0
        displays: root.displays
        controller: root.controller
      }

      ChoiceSection {
        visible: root.current !== null && root.current.scales.length > 0
        controller: root.controller
        section: "scale"
        title: "Scale"
        note: root.current && root.current.logicalWidth > 0 ? `Looks like ${root.current.logicalWidth} × ${root.current.logicalHeight}` : ""
        labels: root.current ? root.current.scales.map(scale => `${Monitor.cleanScale(scale, root.current.width, root.current.height)}×`) : []
        activeIndex: root.current ? root.current.scaleIndex : -1
        onPicked: index => root.controller.chooseScale(index)
      }

      ChoiceSection {
        visible: root.current !== null && root.current.resolutions.length > 0
        controller: root.controller
        section: "resolution"
        title: "Resolution"
        note: root.current ? root.current.current.replace("x", " × ") : ""
        labels: root.current ? root.current.resolutions.map(Monitor.resolutionLabel) : []
        activeIndex: root.current ? root.current.resolutions.indexOf(root.current.current) : -1
        onPicked: index => root.controller.chooseResolution(index)
      }

      ChoiceSection {
        visible: root.current !== null && root.current.refreshes.length > 0
        controller: root.controller
        section: "refresh"
        title: "Refresh rate"
        note: root.current ? `${Math.round(root.current.refreshRate)} Hz` : ""
        labels: root.current ? root.current.refreshes.map(refresh => refresh.label) : []
        activeIndex: root.current ? root.current.refreshes.findIndex(refresh => Number(refresh.label) === Math.round(root.current.refreshRate)) : -1
        onPicked: index => root.controller.chooseRefresh(index)
      }

      ArrangeSection {
        id: arrange
        visible: root.displays.layoutShown
        displays: root.displays
        controller: root.controller
      }

      LoneSection {
        visible: !root.displays.layoutShown && root.controller.segments.length <= 1 && root.current !== null
        controller: root.controller
      }
    }
  }

  RotateMenu {
    controller: root.controller
  }

  Stagger {
    target: column
    play: root.playing
    fade: false
    distance: 8
  }
}
