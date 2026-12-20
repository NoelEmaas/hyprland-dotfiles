import QtQuick
import qs.session
import "../session/KeyMap.js" as KeyMap

TextInput {
  id: input

  required property var login
  readonly property Password password: login.password

  width: 1
  height: 1
  opacity: 0
  focus: true
  echoMode: TextInput.Password

  function perform(action, typed) {
    const handlers = {
      toggleReveal: () => password.reveal(!password.revealed),
      holdReveal: () => password.reveal(true, true),
      nextLayout: () => login.nextLayout(),
      dismiss: () => login.dismiss(),
      submit: () => login.submit(),
      removeLast: () => password.removeLast(),
      clear: () => password.clear(),
      append: () => password.append(typed)
    }
    const handler = handlers[action]
    if (handler) handler()
  }

  onTextChanged: {
    if (text === "") return
    password.append(text)
    text = ""
  }

  Keys.onReleased: event => {
    if (event.key === Qt.Key_F8 && !event.isAutoRepeat && password.revealHeld) password.reveal(false)
  }

  Keys.onPressed: event => {
    event.accepted = true
    const pressed = { key: event.key, modifiers: event.modifiers, text: event.text, isAutoRepeat: event.isAutoRepeat }
    perform(KeyMap.action(pressed, !login.checking, login.layouts.count), event.text)
  }
}
