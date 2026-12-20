import QtQuick
import Quickshell.Services.Mpris
import qs.services.media
import "Music.js" as Music

Item {
  id: root

  property bool opened: false
  property string chosenKey: ""

  readonly property var players: Media.players.filter(Music.hasTrack)
  readonly property var current: players.find(each => Media.keyOf(each) === chosenKey) || Media.activePlayer
  readonly property bool hasTrack: Music.hasTrack(current)
  readonly property bool playing: hasTrack && current.isPlaying === true
  readonly property real length: hasTrack && current.lengthSupported ? Math.max(0, Number(current.length) || 0) : 0
  readonly property real position: hasTrack && current.positionSupported ? Math.max(0, Number(current.position) || 0) : 0
  readonly property real progress: length > 0 ? Math.min(1, position / length) : 0

  signal closeRequested()

  function open() {
    opened = true
    chosenKey = ""
  }

  function close() {
    opened = false
  }

  function choose(player) {
    chosenKey = Media.keyOf(player)
    Media.selectPlayer(chosenKey)
  }

  function skip(direction) {
    if (!current)
      return
    if (direction > 0 && current.canGoNext)
      current.next()
    else if (direction < 0 && current.canGoPrevious)
      current.previous()
  }

  function togglePlaying() {
    if (current && current.canTogglePlaying)
      current.togglePlaying()
  }

  function seek(fraction) {
    if (!current || !current.canSeek || length <= 0)
      return
    current.position = Math.max(0, Math.min(1, fraction)) * length
    current.positionChanged()
  }

  function cycleLoop() {
    if (!current || !current.loopSupported)
      return
    const order = [MprisLoopState.None, MprisLoopState.Playlist, MprisLoopState.Track]
    current.loopState = order[(order.indexOf(current.loopState) + 1) % order.length]
  }

  function handleKey(event) {
    const actions = {
      [Qt.Key_Space]: togglePlaying,
      [Qt.Key_Right]: () => skip(1),
      [Qt.Key_Left]: () => skip(-1)
    }
    const action = actions[event.key]
    if (!action)
      return false
    action()
    return true
  }

  Timer {
    interval: 500
    repeat: true
    running: root.playing
    onTriggered: root.current.positionChanged()
  }
}
