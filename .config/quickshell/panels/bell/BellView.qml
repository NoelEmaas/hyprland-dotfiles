import QtQuick
import qs.core
import qs.ui

Item {
  id: root

  property Controller controller: null
  property bool pinned: false
  property real maxListHeight: 560

  readonly property real listHeight: Math.min(column.implicitHeight, maxListHeight)
  readonly property real pickerReach: controller.pickerOpen ? picker.y + picker.height + 8 : 0

  function focusKeys() {
    keys.forceActiveFocus()
  }

  function scrollToTop() {
    list.contentY = 0
  }

  function flick(velocity) {
    list.flick(0, velocity)
  }

  implicitHeight: Math.max(header.height + 10 + listHeight + 8 + footer.height, pickerReach)

  Connections {
    target: root.controller

    function onScrollTopRequested() {
      root.scrollToTop()
    }

    function onFlickRequested(velocity) {
      root.flick(velocity)
    }
  }

  Item {
    id: keys
    anchors.fill: parent
    focus: true
    Keys.onPressed: event => event.accepted = root.controller.handleKey(event)
  }

  Header {
    id: header
    width: parent.width
    controller: root.controller
  }

  Flickable {
    id: list
    anchors.top: header.bottom
    anchors.topMargin: Style.space.lg
    anchors.bottom: footer.top
    anchors.bottomMargin: Style.space.md
    width: parent.width
    contentWidth: width
    contentHeight: column.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    interactive: contentHeight > height
    flickDeceleration: 2600
    maximumFlickVelocity: 7000

    WheelScroll {
      view: list
    }

    Column {
      id: column
      width: list.width
      spacing: Style.space.xxl

      SilenceBanner {
        visible: root.controller.silenced
        width: parent.width
        onTurnOff: root.controller.toggleSilence()
      }

      EmptyState {
        visible: root.controller.shown.length === 0
        width: parent.width
      }

      NeedList {
        width: parent.width
        controller: root.controller
      }

      RowList {
        width: parent.width
        controller: root.controller
        title: "Today"
        rows: root.controller.todayRows
      }

      RowList {
        width: parent.width
        controller: root.controller
        title: "Earlier"
        rows: root.controller.earlierRows
        clock: true
      }
    }
  }

  EdgeFade {
    view: list
    surface: Theme.popup
  }

  EdgeFade {
    view: list
    surface: Theme.popup
    atBottom: true
  }

  Footer {
    id: footer
    anchors.bottom: parent.bottom
    width: parent.width
    opacity: root.pinned ? 1 : 0

    Behavior on opacity {
      NumberAnimation { duration: Style.duration(Style.motion.quick); easing.type: Easing.OutCubic }
    }
  }

  SourcePicker {
    id: picker
    visible: root.controller.pickerOpen
    x: header.titleLeft
    y: header.y + header.height + 4
    z: 10
    controller: root.controller
  }
}
