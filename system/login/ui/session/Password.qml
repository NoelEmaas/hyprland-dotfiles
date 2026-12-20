import QtQuick
import "KeyMap.js" as KeyMap

QtObject {
  id: password

  property bool editable: false
  property string text: ""
  property bool failed: false
  property bool revealed: false
  property bool revealHeld: false
  property int revealTimeout: 15000

  readonly property int length: [...text].length

  readonly property Timer hideTimer: Timer {
    interval: password.revealTimeout
    running: password.revealed && !password.revealHeld
    onTriggered: password.revealed = false
  }

  onEditableChanged: if (!editable) reveal(false)

  function reveal(shown, held) {
    revealHeld = !!held && shown && editable
    revealed = shown && editable
  }

  function touch() {
    if (hideTimer.running) hideTimer.restart()
  }

  function append(typed) {
    const kept = KeyMap.printable(typed)
    if (!editable || kept === "") return
    text += kept
    failed = false
    touch()
  }

  function removeLast() {
    if (!editable) return
    text = [...text].slice(0, -1).join("")
    touch()
  }

  function clear() {
    if (!editable) return
    text = ""
    touch()
  }

  function take() {
    const taken = text
    text = ""
    failed = false
    revealed = false
    revealHeld = false
    return taken
  }
}
