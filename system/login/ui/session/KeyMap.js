.pragma library

const controlCharacters = /[\x00-\x1f\x7f-\x9f]/g

function printable(typed) {
  return typed.replace(controlCharacters, "")
}

function isBacktab(key, modifiers) {
  return key === Qt.Key_Backtab || (key === Qt.Key_Tab && (modifiers & Qt.ShiftModifier))
}

function action(event, editable, layoutCount) {
  const { key, modifiers, text, isAutoRepeat } = event
  const extraModifiers = modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)
  if (isBacktab(key, modifiers) && !extraModifiers) {
    return !isAutoRepeat && editable && layoutCount > 1 ? "nextLayout" : "ignore"
  }
  if (key === Qt.Key_Tab && !extraModifiers) {
    return !isAutoRepeat && editable ? "toggleReveal" : "ignore"
  }
  if (key === Qt.Key_F8 && (modifiers & Qt.AltModifier)) {
    return "holdReveal"
  }
  if (key === Qt.Key_Escape || text === "\x1b") {
    return "dismiss"
  }
  if (key === Qt.Key_Return || key === Qt.Key_Enter || text === "\n" || text === "\r") {
    return "submit"
  }
  if (key === Qt.Key_Backspace || key === Qt.Key_Delete || text === "\x7f") {
    return "removeLast"
  }
  if (["\x15", "\x17", "\x03", "\x04"].includes(text)) {
    return "clear"
  }
  return "append"
}
