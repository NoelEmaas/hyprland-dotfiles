import QtQuick
import qs.services.notifications
import "Bell.js" as Bell

Item {
  id: root

  property bool live: false

  property string filterKey: ""
  property bool pickerOpen: false
  property int pickerIndex: 0
  property real nowTs: Date.now() / 1000

  readonly property var entries: Notifications.entries
  readonly property bool silenced: Notifications.doNotDisturb
  readonly property real todayStart: Bell.startOfDay(nowTs)
  readonly property var sources: Bell.sourcesOf(entries, entry => Notifications.appKey(entry))
  readonly property var currentSource: sources.find(source => source.key === filterKey) || null
  readonly property var shown: filterKey === "" ? entries : entries.filter(entry => Notifications.appKey(entry) === filterKey)
  readonly property var needCards: Bell.needCards(shown, Notifications.seenTs, todayStart)
  readonly property int needCount: Bell.countOf(needCards)
  readonly property var todayRows: Bell.todayRows(shown, todayStart)
  readonly property var earlierRows: Bell.earlierRows(shown, todayStart)
  readonly property var pickerRows: [{ key: "", name: "All apps", count: entries.length, entry: null }].concat(sources)
  readonly property string subtitle: Bell.subtitle(shown.length, needCount, silenced)

  signal closeRequested()
  signal scrollTopRequested()
  signal flickRequested(real velocity)

  function open() {
    nowTs = Date.now() / 1000
    filterKey = ""
    pickerOpen = false
    scrollTopRequested()
  }

  function close() {
    pickerOpen = false
    Notifications.markRead()
  }

  function quietUntil(key) {
    return key === "" ? 0 : Bell.quietUntil(Notifications.appQuiet, key, nowTs)
  }

  function toggleQuiet(key) {
    if (key === "")
      return
    if (quietUntil(key) > 0)
      Notifications.unquietApp(key)
    else
      Notifications.quietApp(key, 3600)
    nowTs = Date.now() / 1000
  }

  function openPicker() {
    pickerIndex = Math.max(0, pickerRows.findIndex(row => row.key === filterKey))
    pickerOpen = true
  }

  function hoverPicker(index) {
    pickerIndex = index
  }

  function togglePicker() {
    if (pickerOpen)
      pickerOpen = false
    else
      openPicker()
  }

  function pickSource(index) {
    const row = pickerRows[index]
    filterKey = row ? row.key : ""
    pickerOpen = false
    scrollTopRequested()
  }

  function clearShown() {
    Notifications.clear(filterKey)
  }

  function toggleSilence() {
    Notifications.toggleDoNotDisturb()
  }

  function activate(key) {
    Notifications.activate(key)
    closeRequested()
  }

  function dismiss(keys) {
    Notifications.dismiss(keys)
  }

  function pickerKey(key) {
    const count = pickerRows.length
    if (key === Qt.Key_Escape || key === Qt.Key_S)
      pickerOpen = false
    else if (key === Qt.Key_Down || key === Qt.Key_Tab)
      pickerIndex = (pickerIndex + 1) % count
    else if (key === Qt.Key_Up || key === Qt.Key_Backtab)
      pickerIndex = (pickerIndex + count - 1) % count
    else if (key === Qt.Key_Return || key === Qt.Key_Enter)
      pickSource(pickerIndex)
    else if (key === Qt.Key_Q)
      toggleQuiet(pickerRows[pickerIndex].key)
    else
      return false
    return true
  }

  function handleKey(event) {
    const key = event.key
    if (pickerOpen)
      return pickerKey(key)
    if (key === Qt.Key_Escape && filterKey !== "")
      filterKey = ""
    else if (key === Qt.Key_Escape)
      closeRequested()
    else if (key === Qt.Key_S)
      openPicker()
    else if (key === Qt.Key_Q)
      toggleQuiet(filterKey)
    else if (key === Qt.Key_C)
      clearShown()
    else if (key === Qt.Key_D)
      toggleSilence()
    else if (key === Qt.Key_Down)
      flickRequested(-900)
    else if (key === Qt.Key_Up)
      flickRequested(900)
    else
      return false
    return true
  }

  onSourcesChanged: if (filterKey !== "" && !currentSource) filterKey = ""
  onLiveChanged: nowTs = Date.now() / 1000

  visible: false

  Timer {
    interval: 30000
    repeat: true
    running: root.live
    onTriggered: root.nowTs = Date.now() / 1000
  }
}
