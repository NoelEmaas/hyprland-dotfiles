pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import qs.services.osd
import "MediaModel.js" as MediaModel

Singleton {
  id: root

  property string preferredKey: ""
  property var startedAt: ({})
  property int playSerial: 0
  property var pendingSkip: null

  readonly property var players: Mpris.players ? Mpris.players.values : []
  readonly property var playbackStreams: (Pipewire.nodes ? Pipewire.nodes.values : []).filter(MediaModel.isPlaybackStream)
  readonly property var sources: players.filter(MediaModel.hasMetadata).sort((first, second) => {
    if (!!first.isPlaying !== !!second.isPlaying)
      return first.isPlaying ? -1 : 1
    if (MediaModel.isProxy(first) !== MediaModel.isProxy(second))
      return MediaModel.isProxy(first) ? 1 : -1
    const delta = first.isPlaying ? orderOf(first, 1000) - orderOf(second, 1000) : 0
    return delta || MediaModel.labelOf(first).localeCompare(MediaModel.labelOf(second))
  })
  readonly property var cycleSources: players.filter(MediaModel.canCycle).sort((first, second) => {
    if (MediaModel.isProxy(first) !== MediaModel.isProxy(second))
      return MediaModel.isProxy(first) ? 1 : -1
    return MediaModel.labelOf(first).localeCompare(MediaModel.labelOf(second))
  })
  readonly property var activePlayer: {
    const preferred = players.find(player => preferredKey && MediaModel.keyOf(player) === preferredKey && MediaModel.hasMetadata(player)) || null
    if (preferred && preferred.isPlaying)
      return preferred
    return MediaModel.earliestPlaying(players, orderOf, streamed)
      || MediaModel.earliestPlaying(players, orderOf, () => true)
      || MediaModel.idlePlayer(players, preferred, streamed)
  }
  readonly property bool hasPlayer: activePlayer !== null
  readonly property bool hasMedia: hasPlayer && MediaModel.hasShownTrack(activePlayer)
  readonly property bool isPlaying: hasPlayer && !!activePlayer.isPlaying
  readonly property string title: hasPlayer ? activePlayer.trackTitle || "" : ""
  readonly property string artist: hasPlayer ? activePlayer.trackArtist || "" : ""
  readonly property string album: hasPlayer ? activePlayer.trackAlbum || "" : ""
  readonly property string artUrl: hasPlayer ? activePlayer.trackArtUrl || "" : ""
  readonly property string identity: hasPlayer ? activePlayer.identity || activePlayer.desktopEntry || "" : ""
  readonly property bool canGoNext: hasPlayer && !!activePlayer.canGoNext
  readonly property bool canGoPrevious: hasPlayer && !!activePlayer.canGoPrevious
  readonly property bool canTogglePlaying: hasPlayer && MediaModel.canHandle(activePlayer, "playPause")
  readonly property bool canSeek: hasPlayer && !!activePlayer.canSeek && activePlayer.positionSupported && activePlayer.lengthSupported
  readonly property real length: hasPlayer && activePlayer.lengthSupported ? activePlayer.length : 0

  function orderOf(player, fallback) {
    const value = startedAt[MediaModel.keyOf(player)]
    return value === undefined ? fallback : value
  }

  function streamed(player) {
    return MediaModel.hasStream(player, playbackStreams)
  }

  function keyOf(player) {
    return MediaModel.keyOf(player)
  }

  function labelOf(player) {
    return MediaModel.labelOf(player)
  }

  function playerFor(key) {
    return key ? players.find(player => MediaModel.keyOf(player) === key) || null : null
  }

  function syncOrder() {
    const next = {}
    let serial = playSerial
    const alive = players.map(MediaModel.keyOf).filter(Boolean)
    players.filter(player => player.isPlaying && MediaModel.keyOf(player)).forEach(player => {
      const key = MediaModel.keyOf(player)
      next[key] = startedAt[key] !== undefined ? startedAt[key] : ++serial
    })
    if (preferredKey && !alive.includes(preferredKey))
      preferredKey = ""
    playSerial = serial
    startedAt = next
  }

  function selectPlayer(key) {
    const player = playerFor(key)
    if (!player || !MediaModel.hasMetadata(player))
      return false
    preferredKey = MediaModel.keyOf(player)
    return true
  }

  function feedback(action, player, playing) {
    Qt.callLater(() => Osd.message(MediaModel.feedbackKey(action, playing), MediaModel.summary(player, MediaModel.actionLabel(action, playing)), 0))
  }

  function perform(player, action) {
    if (!player)
      return false
    if (action === "next" && player.canGoNext) {
      player.next()
      return true
    }
    if (action === "previous" && player.canGoPrevious) {
      player.previous()
      return true
    }
    const wantsPlay = action === "play" || (action === "playPause" && !player.isPlaying)
    if (wantsPlay && player.canPlay) {
      player.play()
      return true
    }
    if (!wantsPlay && player.canPause) {
      player.pause()
      return true
    }
    if (player.canTogglePlaying && player.isPlaying !== wantsPlay) {
      player.togglePlaying()
      return true
    }
    return false
  }

  function playerForAction(action, targetKey) {
    const targeted = playerFor(targetKey)
    if (targeted)
      return targeted
    if (action === "pause" || action === "playPause") {
      const playing = MediaModel.earliestPlaying(players, orderOf, streamed) || MediaModel.earliestPlaying(players, orderOf, () => true)
      if (playing)
        return playing
    }
    if (MediaModel.canHandle(activePlayer, action))
      return activePlayer
    return sources.find(player => MediaModel.canHandle(player, action)) || activePlayer
  }

  function runAction(action, showFeedback = true, targetKey = "") {
    const player = playerForAction(action, targetKey)
    const wasPlaying = !!(player && player.isPlaying)
    const before = { player, action, message: MediaModel.summary(player, ""), wasPlaying, shown: false }
    const handled = perform(player, action)
    if (handled && MediaModel.keyOf(player))
      preferredKey = MediaModel.keyOf(player)
    if (!showFeedback)
      return handled
    const skipping = action === "next" || action === "previous"
    const earlier = pendingSkip && pendingSkip.player === player ? pendingSkip : null
    if (skipping && (handled || earlier)) {
      pendingSkip = Object.assign(earlier || before, { action })
      skipTimeout.restart()
    } else {
      pendingSkip = null
      feedback(action, player, wasPlaying)
    }
    return handled
  }

  function checkSkip(expired) {
    const skip = pendingSkip
    if (!skip)
      return
    if (MediaModel.skipLanded(skip, skip.player) || (expired && !skip.shown)) {
      feedback(skip.action, skip.player, false)
      skip.message = MediaModel.summary(skip.player, "")
      skip.shown = true
      skipTimeout.restart()
    } else if (expired) {
      pendingSkip = null
    }
  }

  function switchSource(delta, transfer = false, showFeedback = true) {
    const list = cycleSources
    if (list.length === 0)
      return false
    const current = activePlayer
    const index = Math.max(0, list.findIndex(player => MediaModel.keyOf(player) === MediaModel.keyOf(current)))
    const next = list[(index + delta + list.length) % list.length]
    preferredKey = MediaModel.keyOf(next)
    if (transfer && current && current.isPlaying && next !== current) {
      const started = next.isPlaying || perform(next, "play")
      if (started)
        perform(current, "pause")
    }
    pendingSkip = null
    if (showFeedback)
      Qt.callLater(() => Osd.message("media", MediaModel.summary(next, "Source"), 0))
    return true
  }

  function playPause() {
    return runAction("playPause")
  }

  function next() {
    return runAction("next")
  }

  function previous() {
    return runAction("previous")
  }

  function status() {
    const player = activePlayer
    return JSON.stringify({
      hasPlayer, hasMedia,
      playing: isPlaying,
      identity: player ? player.identity || "" : "",
      desktopEntry: player ? player.desktopEntry || "" : "",
      title, artist, album, artUrl, canGoNext, canGoPrevious, canTogglePlaying
    })
  }

  onPlayersChanged: syncOrder()
  Component.onCompleted: syncOrder()

  Instantiator {
    model: root.players

    delegate: Connections {
      required property var modelData

      target: modelData

      function onIsPlayingChanged() {
        root.syncOrder()
      }
    }
  }

  Connections {
    target: root.pendingSkip ? root.pendingSkip.player : null
    enabled: skipTimeout.running

    function onTrackTitleChanged() {
      skipSettle.restart()
    }

    function onTrackArtistChanged() {
      skipSettle.restart()
    }

    function onIsPlayingChanged() {
      skipSettle.restart()
    }
  }

  Timer {
    id: skipSettle
    interval: 40
    onTriggered: root.checkSkip(!skipTimeout.running)
  }

  Timer {
    id: skipTimeout
    interval: 1200
    onTriggered: {
      if (!skipSettle.running)
        root.checkSkip(true)
    }
  }

  PwObjectTracker {
    objects: root.playbackStreams
  }
}
