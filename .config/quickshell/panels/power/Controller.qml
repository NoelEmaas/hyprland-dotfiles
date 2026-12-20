import QtQuick

Item {
  id: root

  property var battery: null

  property int selectedIndex: 0
  property bool cursorActive: false

  readonly property int count: battery ? battery.profiles.length : 0

  signal closeRequested()

  function has(index) {
    return cursorActive && selectedIndex === index
  }

  function point(index) {
    cursorActive = true
    selectedIndex = index
  }

  function open() {
    cursorActive = false
    const current = battery.profiles.findIndex(each => each.name === battery.profile)
    selectedIndex = Math.max(0, current)
    battery.refresh()
  }

  function close() {
  }

  function handleKey(event) {
    const key = event.key
    const step = key === Qt.Key_Right || key === Qt.Key_L || key === Qt.Key_Down || key === Qt.Key_J ? 1
      : key === Qt.Key_Left || key === Qt.Key_H || key === Qt.Key_Up || key === Qt.Key_K ? -1
      : 0
    if (step !== 0) {
      if (cursorActive)
        selectedIndex = Math.max(0, Math.min(count - 1, selectedIndex + step))
      cursorActive = true
      return true
    }
    if (key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space) {
      if (cursorActive && selectedIndex < count)
        battery.setProfile(battery.profiles[selectedIndex].name)
      return true
    }
    return false
  }
}
