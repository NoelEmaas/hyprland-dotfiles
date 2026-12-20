.pragma library

function isProxy(player) {
  const bus = String(player?.dbusName || "").toLowerCase()
  return bus.includes("playerctld") || String(player?.desktopEntry || "").toLowerCase() === "playerctld"
}

function hasMetadata(player) {
  return !!(player && (player.trackTitle || player.trackArtist || player.identity || player.desktopEntry))
}

function hasTrack(player) {
  return !!(player && (player.trackTitle || player.trackArtist || player.trackAlbum || player.trackArtUrl))
}

function hasShownTrack(player) {
  return !!(player && (player.trackTitle || player.trackArtist))
}

function canControl(player) {
  return !!(player && (player.canTogglePlaying || player.canPlay || player.canPause || player.canGoNext || player.canGoPrevious))
}

function canHandle(player, action) {
  if (!player)
    return false
  switch (action) {
  case "next":
    return !!player.canGoNext
  case "previous":
    return !!player.canGoPrevious
  case "play":
    return !!(player.canPlay || player.canTogglePlaying)
  case "pause":
    return !!(player.canPause || player.canTogglePlaying)
  case "playPause":
    return !!(player.canTogglePlaying || player.canPlay || player.canPause)
  default:
    return false
  }
}

function canCycle(player) {
  return !!(player && hasMetadata(player) && (player.isPlaying || player.canPlay))
}

function keyOf(player) {
  return player ? String(player.dbusName || player.desktopEntry || player.identity || "") : ""
}

function labelOf(player) {
  return player ? player.trackTitle || player.identity || player.desktopEntry || "" : ""
}

function summary(player, fallback) {
  const label = labelOf(player)
  if (label && player.trackArtist)
    return `${label} - ${player.trackArtist}`
  return label || fallback
}

function isPlaybackStream(node) {
  if (!node || !node.isStream || !node.audio)
    return false
  if (node.isSink === true)
    return true
  const mediaClass = String(node.type || "")
  return ["Stream/Output/Audio", "AudioOutStream", "Output"].some(part => mediaClass.includes(part))
}

function streamKey(label) {
  return String(label || "").toLowerCase()
    .replace(/^pipewire alsa \[/, "")
    .replace(/^alsa playback \[/, "")
    .replace(/\]$/, "")
    .replace(/[^a-z0-9]+/g, "")
}

function streamLabel(node) {
  const properties = node?.ready && node.properties ? node.properties : {}
  return properties["application.name"] || node?.description || properties["media.name"] || properties["node.name"] || node?.name || ""
}

function appLabel(player) {
  const bus = String(player?.dbusName || "").replace(/^org\.mpris\.MediaPlayer2\./, "").replace(/\.instance[0-9]+$/, "")
  return player ? player.desktopEntry || player.identity || bus : ""
}

function hasStream(player, streams) {
  const wanted = streamKey(appLabel(player))
  if (!wanted)
    return false
  return streams.some(node => {
    const found = streamKey(streamLabel(node))
    return found && (found.includes(wanted) || wanted.includes(found))
  })
}

function prefersShown(current, candidate) {
  return !current || (!hasShownTrack(current) && hasShownTrack(candidate))
}

function bucketOf(player, streamed) {
  if (streamed)
    return "stream"
  if (hasTrack(player))
    return "track"
  if (canControl(player))
    return "controllable"
  return hasMetadata(player) ? "identity" : ""
}

function idlePlayer(players, preferred, streamed) {
  const slots = {}
  players.filter(Boolean).forEach(player => {
    const bucket = bucketOf(player, streamed(player))
    if (!bucket)
      return
    const slot = bucket + (isProxy(player) ? "Proxy" : "Player")
    if (prefersShown(slots[slot], player))
      slots[slot] = player
  })
  const streamPreferred = preferred && streamed(preferred) ? preferred : null
  const ranked = [streamPreferred, slots.streamPlayer, slots.streamProxy, preferred, slots.trackPlayer, slots.trackProxy,
    slots.controllablePlayer, slots.controllableProxy, slots.identityPlayer, slots.identityProxy].filter(Boolean)
  return ranked.find(player => player === preferred || hasShownTrack(player)) || ranked[0] || null
}

function earliestPlaying(players, orderOf, accepts) {
  const playing = players
    .map((player, index) => ({ player, order: orderOf(player, index + 1000) }))
    .filter(entry => entry.player && entry.player.isPlaying && accepts(entry.player))
    .sort((first, second) => first.order - second.order)
  const direct = playing.find(entry => !isProxy(entry.player))
  return (direct || playing[0] || {}).player || null
}

function skipLanded(skip, player) {
  if (!player || !player.trackTitle)
    return false
  if (skip.wasPlaying && !player.isPlaying)
    return false
  return summary(player, "") !== skip.message
}

function feedbackKey(action, playing) {
  if (action === "playPause")
    return playing ? "media-pause" : "media-play"
  return `media-${action}`
}

function actionLabel(action, playing) {
  const labels = { next: "Next", previous: "Previous", play: "Play", pause: "Pause", source: "Source" }
  if (action === "playPause")
    return playing ? "Pause" : "Play"
  return labels[action] || "Media"
}
