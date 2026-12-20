import QtQuick
import qs.core

QtObject {
  function frosted(alpha) {
    return Theme.light ? Theme.alpha(Theme.white, Math.min(1, alpha * 1.3)) : Theme.alpha(Theme.black, alpha)
  }

  function textAt(alpha) {
    return Theme.alpha(Theme.text, alpha)
  }

  function inkAt(alpha) {
    return Theme.alpha(Theme.light ? Theme.white : Theme.text, alpha)
  }
}
