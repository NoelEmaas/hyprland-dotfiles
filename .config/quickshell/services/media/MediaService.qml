import QtQuick
import Quickshell
import Quickshell.Io

Scope {
  id: root

  function answer(handled) {
    return handled ? "ok" : "unhandled"
  }

  IpcHandler {
    target: "media"

    function status(): string {
      return Media.status()
    }

    function playPause(): string {
      return root.answer(Media.runAction("playPause"))
    }

    function next(): string {
      return root.answer(Media.runAction("next"))
    }

    function previous(): string {
      return root.answer(Media.runAction("previous"))
    }

    function play(): string {
      return root.answer(Media.runAction("play"))
    }

    function pause(): string {
      return root.answer(Media.runAction("pause"))
    }

    function sourceNext(): string {
      return root.answer(Media.switchSource(1))
    }

    function sourcePrevious(): string {
      return root.answer(Media.switchSource(-1))
    }

    function sourceSwitch(): string {
      return root.answer(Media.switchSource(1, true))
    }

    function sourceSwitchPrevious(): string {
      return root.answer(Media.switchSource(-1, true))
    }
  }
}
