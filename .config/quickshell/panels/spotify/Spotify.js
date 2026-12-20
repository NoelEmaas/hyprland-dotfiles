.pragma library
.import "Icons.js" as Icons

const tilesPerRow = 6
const sectionTitles = { liked: "Liked songs", playlists: "Your playlists", albums: "Your albums", recent: "Recently played" }
const scopeTitles = { track: "Songs", album: "Albums", artist: "Artists", playlist: "Playlists" }
const scopeMenu = [
  { id: "all", label: "All", icon: Icons.layers },
  { id: "track", label: "Songs", icon: Icons.note, divided: true },
  { id: "album", label: "Albums", icon: Icons.disc },
  { id: "artist", label: "Artists", icon: Icons.user },
  { id: "playlist", label: "Playlists", icon: Icons.list }
]

function sectionMenu(counts) {
  const known = counts || {}
  return [
    { id: "home", label: "Home", icon: Icons.home },
    { id: "liked", label: "Liked songs", icon: Icons.heart, count: known.liked, divided: true },
    { id: "playlists", label: "Playlists", icon: Icons.list, count: known.playlists },
    { id: "albums", label: "Albums", icon: Icons.disc, count: known.albums },
    { id: "recent", label: "Recently played", icon: Icons.clock }
  ]
}

function rowStyle(kind) {
  if (kind === "track")
    return "song"
  return kind === "playlist" || kind === "liked" ? "playlist" : kind
}

function builder() {
  const blocks = []
  const items = []
  const add = item => {
    items.push(item)
    return items.length - 1
  }
  return {
    blocks,
    items,
    head: (title, more, act) => blocks.push({ type: "head", title, more: more || "", act: act || "" }),
    gap: size => blocks.push({ type: "gap", size }),
    rows: (list, style) => list.forEach(item => blocks.push({ type: "row", style, item, idx: add(item) })),
    row: (item, style) => blocks.push({ type: "row", style, item, idx: add(item) }),
    top: item => blocks.push({ type: "top", item, idx: add(item) }),
    detail: (head, context) => blocks.push({ type: "detail", head, context }),
    tiles: list => {
      const tiles = list.slice(0, tilesPerRow).map(item => ({ item, idx: add(item) }))
      if (tiles.length > 0)
        blocks.push({ type: "tiles", tiles })
    },
    empty: text => blocks.push({ type: "empty", text }),
    ghost: (kind, count) => blocks.push({ type: "ghost", kind, count: count || 0 })
  }
}

function searchModel(build, search, scope) {
  if (!search) {
    if (scope === "all") {
      build.ghost("top")
      build.gap(14)
      build.head("Songs")
      build.ghost("song", 4)
      build.gap(14)
      build.head("Albums")
      build.ghost("tiles")
    } else {
      build.head(scopeTitles[scope] || "")
      build.ghost(scope === "playlist" ? "playlist" : "song", 7)
    }
    return
  }
  const groups = search.groups || []
  if (groups.length === 0)
    build.empty(`Nothing found for “${search.query}”`)
  const scoped = scope !== "all"
  groups.forEach((group, index) => {
    if (index > 0)
      build.gap(14)
    if (group.kind === "top") {
      build.top(group.rows[0])
      return
    }
    build.head(group.name, scoped ? "" : "More", scoped ? "" : group.kind)
    if (group.kind === "album" && !scoped)
      build.tiles(group.rows)
    else
      build.rows(group.rows, rowStyle(group.kind))
  })
}

function detailModel(build, detail) {
  const head = detail.head || {}
  build.detail(head, detail.context || "")
  build.gap(10)
  if (detail.pending)
    build.ghost(head.kind === "artist" ? "song" : "track", 9)
  else
    build.rows(detail.rows || [], head.kind === "artist" ? "album" : "track")
}

function homeModel(build, home) {
  if (!home) {
    build.head("Jump back in")
    build.ghost("tiles")
    build.gap(16)
    build.head("Your playlists")
    build.ghost("playlist", 6)
    return
  }
  if ((home.jump || []).length > 0) {
    build.head("Jump back in")
    build.tiles(home.jump)
    build.gap(16)
  }
  const playlists = home.playlists || []
  const total = (home.counts && home.counts.playlists) || playlists.length - 1
  build.head("Your playlists", playlists.length > 1 ? `All ${total}` : "", "playlists")
  build.rows(playlists.slice(0, 8), "playlist")
}

function sectionModel(build, section, data) {
  const title = sectionTitles[section]
  if (!data) {
    build.head(title)
    build.ghost(section === "playlists" ? "playlist" : "song", 8)
    return
  }
  build.head(title, data.total ? String(data.total) : "")
  if (data.rows.length === 0)
    build.empty(section === "recent" ? "Nothing played lately" : "Nothing here yet")
  build.rows(data.rows, section === "albums" ? "album" : section === "playlists" ? "playlist" : "song")
  const shown = shownCount(section, data)
  if (section !== "recent" && shown < (data.total || 0))
    build.row({ kind: "more", title: "Show more", sub: `${shown} of ${data.total}` }, "more")
}

function buildModel(source) {
  const build = builder()
  if (!source.ready)
    return { blocks: [], items: [] }
  if (source.page === "search")
    searchModel(build, source.searchData, source.scope)
  else if (source.page === "open" && source.detail)
    detailModel(build, source.detail)
  else if (source.page === "section" && source.section === "home")
    homeModel(build, source.homeData)
  else if (source.page === "section")
    sectionModel(build, source.section, source.sectionData[source.section])
  return { blocks: build.blocks, items: build.items }
}

function shownCount(section, data) {
  return data.rows.length - (section === "playlists" ? 1 : 0)
}

function tileRanges(blocks) {
  return blocks.filter(block => block.type === "tiles")
    .map(block => ({ first: block.tiles[0].idx, last: block.tiles[block.tiles.length - 1].idx }))
}

function onTile(blocks, index) {
  return tileRanges(blocks).some(range => index >= range.first && index <= range.last)
}

function clampIndex(index, count) {
  return Math.max(0, Math.min(count - 1, index))
}

function rowStep(blocks, index, delta, count) {
  for (const range of tileRanges(blocks)) {
    const inside = index >= range.first && index <= range.last
    if (delta > 0 && inside)
      return clampIndex(range.last + 1, count)
    if (delta < 0 && index === range.last + 1)
      return range.first
    if (delta < 0 && inside)
      return Math.max(0, range.first - 1)
  }
  return clampIndex(index + delta, count)
}

function blockIndexOf(blocks, index) {
  return blocks.findIndex(block => block.idx === index
    || (block.type === "tiles" && index >= block.tiles[0].idx && index <= block.tiles[block.tiles.length - 1].idx))
}

function contextFor(source, item) {
  if (item.kind !== "track")
    return ""
  if (source.page === "open" && source.detail && source.detail.context)
    return source.detail.context
  if (source.page === "section" && source.section === "liked")
    return "liked"
  return ""
}

function contextArgs(context) {
  return context ? ["play", "--context", context] : null
}

function trackListArgs(item, items) {
  const uris = []
  items.forEach(candidate => {
    if (candidate.kind === "track" && candidate.uri && candidate.playable !== false && !uris.includes(candidate.uri))
      uris.push(candidate.uri)
  })
  if (!uris.includes(item.uri))
    uris.push(item.uri)
  return ["play"].concat(...uris.map(uri => ["--uri", uri]), ["--offset", item.uri])
}

function playArgs(source, item, items) {
  if (!item)
    return null
  if (item.kind === "track") {
    const context = contextFor(source, item)
    return context ? ["play", "--context", context, "--offset", item.uri] : trackListArgs(item, items)
  }
  if (item.kind === "liked")
    return contextArgs("liked")
  if (item.locked)
    return null
  return contextArgs(item.uri)
}

function deviceIcon(type) {
  const kind = String(type || "").toLowerCase()
  if (kind === "smartphone")
    return Icons.phone
  return kind === "computer" ? Icons.laptop : Icons.speaker
}

function position(now, at) {
  if (!now.active)
    return 0
  const played = now.progress + (now.playing ? Math.max(0, at - now.at) : 0)
  return Math.min(played, now.item ? now.item.duration : played)
}

function count(value) {
  return value === undefined || value === null ? "" : Number(value).toLocaleString()
}
