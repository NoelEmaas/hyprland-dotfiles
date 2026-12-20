.pragma library
.import "../../core/Format.js" as Format

function hasTrack(player) {
  return !!player && Format.cleanText(player.trackTitle) !== ""
}

function appName(player) {
  if (!player)
    return ""
  return Format.cleanText(player.identity, 40) || Format.cleanText(player.desktopEntry, 40) || "Player"
}

function subtitle(player) {
  if (!player)
    return ""
  const parts = [player.trackArtist, player.trackAlbum, player.identity, player.desktopEntry].map(part => Format.cleanText(part))
  return parts.find(part => part !== "") || "Now playing"
}

function artUrl(player) {
  const url = player ? Format.cleanText(player.trackArtUrl, 4096) : ""
  return /^(file|https?|data):/i.test(url) ? url : ""
}
