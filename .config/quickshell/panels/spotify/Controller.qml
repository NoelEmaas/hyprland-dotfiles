import QtQuick
import qs.core
import "Icons.js" as Icons
import "Spotify.js" as Spotify

Item {
  id: root

  readonly property int side: Style.space.panel
  readonly property color fieldColor: Theme.light ? Theme.group : Theme.inset
  readonly property color edge: Theme.tint(0.09)
  readonly property alias store: store
  readonly property alias toast: toast

  property bool opened: false
  property string page: "section"
  property string section: "home"
  property string scope: "all"
  property string searchText: ""
  property bool quiet: false
  property var searchData: null
  property var detail: null
  property var history: []
  property int sel: 0
  property bool menuOpen: false
  property int menuSel: 0
  property bool devicesOpen: false
  property int deviceSel: 0

  readonly property var source: ({ ready: store.ready, page, section, scope, searchData, detail, homeData: store.homeData, sectionData: store.sectionData })
  readonly property var model: Spotify.buildModel(source)
  readonly property var items: model.items
  readonly property var current: items[sel] || null
  readonly property bool onTile: Spotify.onTile(model.blocks, sel)
  readonly property bool searching: page === "search" && (store.loading || searchDelay.running)
  readonly property bool busy: store.ready && (searching || store.loading || store.homeBusy || (!!detail && !!detail.pending))
  readonly property bool stale: searching && !!searchData
  readonly property var menuItems: page === "search" ? Spotify.scopeMenu : Spotify.sectionMenu(store.homeData ? store.homeData.counts : null)
  readonly property string menuCurrent: page === "search" ? scope : section
  readonly property var menuCurrentItem: page === "open"
    ? { label: detail && detail.head ? detail.head.title : "", icon: Icons.back }
    : menuItems.find(item => item.id === menuCurrent) || menuItems[0]

  signal closeRequested()
  signal focusRequested()
  signal searchFocusRequested()
  signal searchClearRequested()
  signal revealRequested()

  function open() {
    opened = true
    menuOpen = false
    devicesOpen = false
    store.pendingPlay = null
    sel = 0
    store.active = true
    store.refreshStatus()
    Qt.callLater(focusField)
  }

  function close() {
    opened = false
    store.active = false
  }

  function dismiss() {
    closeRequested()
  }

  function focusField() {
    focusRequested()
  }

  function reload() {
    store.reloadCache()
    store.loadHome()
    store.pollNow()
    if (page === "section" && section !== "home")
      store.loadSection(section)
  }

  function reveal() {
    revealRequested()
  }

  function select(index) {
    sel = index
    reveal()
  }

  function move(delta) {
    if (items.length > 0)
      select(Spotify.clampIndex(sel + delta, items.length))
  }

  function moveRow(delta) {
    if (items.length > 0)
      select(Spotify.rowStep(model.blocks, sel, delta, items.length))
  }

  function clearSearchText() {
    quiet = true
    searchClearRequested()
    quiet = false
  }

  function setQuery(text) {
    searchText = text
    if (quiet)
      return
    if (text.trim() !== "") {
      if (page !== "search") {
        history = []
        detail = null
        page = "search"
        scope = "all"
        searchData = null
      }
      sel = 0
      searchDelay.restart()
    } else if (page === "search") {
      searchDelay.stop()
      store.cancelList()
      page = "section"
      sel = 0
    }
  }

  function runSearch() {
    const query = searchText.trim()
    if (query === "")
      return
    store.fetchList(["search", query, scope], false, result => {
      searchData = result
      sel = 0
    })
  }

  function setSection(name) {
    menuOpen = false
    history = []
    detail = null
    if (searchText !== "")
      clearSearchText()
    page = "section"
    section = name
    sel = 0
    if (name === "home")
      store.loadHome()
    else
      store.loadSection(name)
  }

  function setScope(name) {
    menuOpen = false
    scope = name
    sel = 0
    runSearch()
  }

  function follow(act) {
    if (page === "search")
      setScope(act)
    else if (act !== "")
      setSection(act)
  }

  function openItem(item) {
    if (item.locked) {
      toast.show("Spotify keeps its own playlists from personal apps", "info", 0)
      return
    }
    history = history.concat([{ page, detail, sel }])
    page = "open"
    detail = { head: { title: item.title, sub: item.sub, image: item.image, kind: item.kind, label: "" }, rows: [], context: item.uri, pending: true }
    sel = 0
    menuOpen = false
    store.fetchList(["open", item.kind, item.id], true, result => detail = result)
  }

  function back() {
    if (history.length === 0) {
      page = "section"
      detail = null
      return
    }
    const previous = history[history.length - 1]
    history = history.slice(0, -1)
    store.cancelList()
    page = previous.page
    detail = previous.detail
    sel = previous.sel
  }

  function play(item) {
    store.play(Spotify.playArgs(source, item, items))
  }

  function playAll() {
    if (detail)
      store.play(Spotify.contextArgs(detail.context))
  }

  function activate(index, alternate) {
    const item = items[index]
    if (!item)
      return
    sel = index
    if (item.kind === "more")
      store.loadSection(section, true)
    else if (item.kind === "track" || alternate)
      play(item)
    else
      openItem(item)
  }

  function cycle(delta) {
    const index = Math.max(0, menuItems.findIndex(item => item.id === menuCurrent))
    const next = menuItems[(index + delta + menuItems.length) % menuItems.length].id
    if (page === "search")
      setScope(next)
    else
      setSection(next)
  }

  function openMenu() {
    menuSel = Math.max(0, menuItems.findIndex(item => item.id === menuCurrent))
    devicesOpen = false
    menuOpen = true
  }

  function pickMenu(index) {
    const item = menuItems[index]
    if (item && page === "search")
      setScope(item.id)
    else if (item)
      setSection(item.id)
  }

  function pressScope() {
    if (page === "open")
      back()
    else if (menuOpen)
      menuOpen = false
    else
      openMenu()
    searchFocusRequested()
  }

  function toggleDevices() {
    devicesOpen = !devicesOpen
    menuOpen = false
    deviceSel = 0
    if (devicesOpen)
      store.loadDevices()
  }

  function closeDevices() {
    devicesOpen = false
    store.pendingPlay = null
    toast.clear()
  }

  function hover(index) {
    sel = index
  }

  function hoverMenu(index) {
    menuSel = index
  }

  function hoverDevice(index) {
    deviceSel = index
  }

  function closePopups() {
    menuOpen = false
    devicesOpen = false
  }

  function pickDevice(index) {
    store.useDevice(store.devices[index])
  }

  function retreat() {
    if (searchText !== "")
      searchClearRequested()
    else if (page === "open")
      back()
    else
      dismiss()
  }

  function handleMenuKey(key, shift, alt) {
    const count = menuItems.length
    if (key === Qt.Key_Escape || key === Qt.Key_Backspace || (key === Qt.Key_Up && alt))
      menuOpen = false
    else if (key === Qt.Key_Up || key === Qt.Key_Backtab || (key === Qt.Key_Tab && shift))
      menuSel = (menuSel - 1 + count) % count
    else if (key === Qt.Key_Down || key === Qt.Key_Tab)
      menuSel = (menuSel + 1) % count
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      pickMenu(menuSel)
    return true
  }

  function handleDeviceKey(key) {
    if (key === Qt.Key_Escape)
      closeDevices()
    else if (key === Qt.Key_Up)
      deviceSel = Math.max(0, deviceSel - 1)
    else if (key === Qt.Key_Down)
      deviceSel = Math.min(store.devices.length - 1, deviceSel + 1)
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      pickDevice(deviceSel)
    else
      return false
    return true
  }

  function handleKey(event) {
    const key = event.key
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    const shift = (event.modifiers & Qt.ShiftModifier) !== 0
    const alt = (event.modifiers & Qt.AltModifier) !== 0
    const enter = key === Qt.Key_Return || key === Qt.Key_Enter
    const tileKeys = onTile && searchText === ""
    if (menuOpen)
      return handleMenuKey(key, shift, alt)
    if (key === Qt.Key_Down && alt && page !== "open") {
      openMenu()
      return true
    }
    if (devicesOpen)
      return handleDeviceKey(key)
    if (key === Qt.Key_Escape)
      retreat()
    else if (key === Qt.Key_Tab)
      cycle(1)
    else if (key === Qt.Key_Backtab)
      cycle(-1)
    else if (key === Qt.Key_Down || (ctrl && key === Qt.Key_J))
      moveRow(1)
    else if (key === Qt.Key_Up || (ctrl && key === Qt.Key_K))
      moveRow(-1)
    else if (key === Qt.Key_PageDown)
      move(6)
    else if (key === Qt.Key_PageUp)
      move(-6)
    else if (tileKeys && key === Qt.Key_Right)
      move(1)
    else if (tileKeys && key === Qt.Key_Left)
      move(-1)
    else if (enter && shift)
      store.queue(current)
    else if (enter && ctrl && page === "open" && detail)
      playAll()
    else if (enter)
      activate(sel, ctrl)
    else if (key === Qt.Key_Backspace && searchText === "" && page === "open")
      back()
    else if (ctrl && key === Qt.Key_Space)
      store.control("toggle")
    else if (ctrl && key === Qt.Key_Right)
      store.control("next")
    else if (ctrl && key === Qt.Key_Left)
      store.control("prev")
    else if (ctrl && key === Qt.Key_D)
      toggleDevices()
    else
      return false
    return true
  }

  Store {
    id: store
    onMessage: (text, tone, duration) => toast.show(text, tone, duration)
    onStatusRead: {
      if (store.ready)
        root.reload()
      Qt.callLater(root.focusField)
    }
    onDeviceNeeded: {
      root.devicesOpen = true
      root.deviceSel = 0
    }
    onStarted: {
      root.devicesOpen = false
      toast.clear()
    }
  }

  Toast {
    id: toast
  }

  Timer {
    id: searchDelay
    interval: 280
    onTriggered: root.runSearch()
  }
}
