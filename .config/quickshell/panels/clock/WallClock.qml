import QtQuick
import "Calendar.js" as Calendar

Timer {
  id: root

  property int step: 60000
  property date date: new Date()

  function arm() {
    interval = Calendar.msUntilNextTick(Date.now(), step)
    restart()
  }

  function resync() {
    date = new Date()
    arm()
  }

  onStepChanged: arm()
  onTriggered: resync()
  Component.onCompleted: arm()
}
