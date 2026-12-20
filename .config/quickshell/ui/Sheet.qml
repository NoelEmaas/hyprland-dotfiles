import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

PanelWindow {
  id: root

  property bool open: false
  property string name: "sheet"
  property real contentWidth: 680
  property real contentHeight: 0
  default property alias content: body.content

  readonly property alias card: body.card
  readonly property bool exiting: motion.exiting
  readonly property bool revealed: width > 1 && height > 1

  signal outsideClicked()

  QtObject {
    id: motion

    property real enter: 0
    property bool exiting: false
  }

  function show() {
    exitAnimation.stop()
    if (motion.exiting) {
      motion.exiting = false
      returnAnimation.restart()
    } else if (revealed) {
      enterAnimation.restart()
    }
  }

  function hide() {
    enterAnimation.stop()
    if (motion.enter <= 0 || Style.duration(Style.motion.base) <= 0) {
      motion.enter = 0
      return
    }
    motion.exiting = true
    exitAnimation.restart()
  }

  onOpenChanged: open ? show() : hide()
  onRevealedChanged: if (revealed && open && !motion.exiting) enterAnimation.restart()

  visible: open || motion.exiting
  anchors { top: true; left: true; right: true; bottom: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: name
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: motion.exiting ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
  mask: motion.exiting ? passThrough : null

  Region {
    id: passThrough
  }

  NumberAnimation {
    id: enterAnimation
    target: motion
    property: "enter"
    from: 0
    to: 1
    duration: Style.duration(Style.motion.slow)
    easing.type: Easing.OutCubic
  }

  NumberAnimation {
    id: returnAnimation
    target: motion
    property: "enter"
    to: 1
    duration: Style.duration(Style.motion.medium)
    easing.type: Easing.OutCubic
  }

  NumberAnimation {
    id: exitAnimation
    target: motion
    property: "enter"
    to: 0
    duration: Style.duration(210)
    easing.type: Easing.Bezier
    easing.bezierCurve: Style.easeExit
    onFinished: motion.exiting = false
  }

  SheetBody {
    id: body
    anchors.fill: parent
    opacity: root.revealed ? 1 : 0
    contentWidth: root.contentWidth
    contentHeight: root.contentHeight
    enter: motion.enter
    exiting: motion.exiting
    devicePixelRatio: root.devicePixelRatio
    onOutsideClicked: root.outsideClicked()
  }
}
