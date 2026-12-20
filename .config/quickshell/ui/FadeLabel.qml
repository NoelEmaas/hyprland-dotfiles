import QtQuick
import qs.core
import qs.ui

Label {
  id: root

  property string value: ""
  property string shown: ""

  text: shown
  font.pixelSize: Style.font.body

  onValueChanged: {
    if (shown === "" || value === "") {
      swap.stop()
      opacity = 1
      shown = value
    } else {
      swap.restart()
    }
  }
  Component.onCompleted: shown = value

  SequentialAnimation {
    id: swap

    NumberAnimation {
      target: root
      property: "opacity"
      to: 0
      duration: Style.duration(Style.motion.fast)
      easing.type: Easing.OutCubic
    }

    ScriptAction {
      script: root.shown = root.value
    }

    NumberAnimation {
      target: root
      property: "opacity"
      to: 1
      duration: Style.duration(Style.motion.slow)
      easing.type: Easing.OutCubic
    }
  }
}
