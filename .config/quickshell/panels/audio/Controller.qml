import QtQuick

Item {
  id: root

  property var mixer: null

  property string focusSection: "output"
  property int selectedIndex: -1
  property bool cursorActive: false

  readonly property var visibleSections: ["output", "input", "streams"].filter(section => sectionVisible(section))
  readonly property bool headerHasCursor: cursorActive && focusSection === "header"

  signal closeRequested()
  signal scrollTopRequested()
  signal revealRequested(Item item, bool toTop)

  function rowsOf(section) {
    if (!mixer)
      return []
    return section === "output" ? mixer.sinkRows
      : section === "input" ? mixer.sourceRows
      : section === "streams" ? mixer.streamRows
      : []
  }

  function sectionVisible(section) {
    if (section === "input")
      return rowsOf("input").length > 0 || !!(mixer && mixer.source)
    return section === "output" || rowsOf(section).length > 0
  }

  function hasSlider(section) {
    return section === "output" || (section === "input" && !!(mixer && mixer.source))
  }

  function floorOf(section) {
    return hasSlider(section) ? -1 : 0
  }

  function has(section, index) {
    return cursorActive && focusSection === section && selectedIndex === index
  }

  function point(section, index) {
    cursorActive = true
    focusSection = section
    selectedIndex = index
  }

  function enter(section) {
    focusSection = section
    selectedIndex = floorOf(section)
  }

  function open() {
    focusSection = "output"
    selectedIndex = -1
    cursorActive = false
    scrollTopRequested()
  }

  function close() {
  }

  function reveal(item) {
    revealRequested(item, focusSection === "output" && selectedIndex === -1)
  }

  function moveCursor(delta) {
    const sections = visibleSections
    if (sections.length === 0)
      return
    if (focusSection === "header") {
      if (delta > 0)
        enter(sections[0])
      return
    }
    const position = sections.indexOf(focusSection)
    if (position < 0) {
      enter(sections[0])
      return
    }
    const last = rowsOf(focusSection).length - 1
    if (delta > 0) {
      if (selectedIndex < last)
        selectedIndex += 1
      else if (position < sections.length - 1)
        enter(sections[position + 1])
    } else if (selectedIndex > floorOf(focusSection)) {
      selectedIndex -= 1
    } else if (position > 0) {
      focusSection = sections[position - 1]
      const previousLast = rowsOf(focusSection).length - 1
      selectedIndex = previousLast >= 0 ? previousLast : floorOf(focusSection)
    } else {
      focusSection = "header"
    }
  }

  function selectedStream() {
    return focusSection === "streams" ? mixer.nodeFor(mixer.streamRows[selectedIndex]) : null
  }

  function adjust(delta) {
    const stream = selectedStream()
    if (focusSection === "output" && selectedIndex === -1)
      mixer.setOutputVolume(mixer.outputVolume + delta)
    else if (focusSection === "input" && selectedIndex === -1)
      mixer.setInputVolume(mixer.inputVolume + delta)
    else if (stream && stream.audio)
      mixer.setStreamVolume(stream, stream.audio.volume + delta)
  }

  function activate() {
    if (focusSection === "header")
      mixer.toggleAllMuted()
    else if (focusSection === "output" && selectedIndex === -1)
      mixer.toggleOutputMute()
    else if (focusSection === "output")
      mixer.useSink(mixer.nodeFor(mixer.sinkRows[selectedIndex]))
    else if (focusSection === "input" && selectedIndex === -1)
      mixer.toggleInputMute()
    else if (focusSection === "input")
      mixer.useSource(mixer.nodeFor(mixer.sourceRows[selectedIndex]))
    else
      mixer.toggleStreamMute(selectedStream())
  }

  function muteCursor() {
    if (focusSection === "streams")
      mixer.toggleStreamMute(selectedStream())
    else if (focusSection === "input")
      mixer.toggleInputMute()
    else
      mixer.toggleOutputMute()
  }

  function clamp() {
    const sections = visibleSections
    if (sections.length === 0 || focusSection === "header")
      return
    if (!sections.includes(focusSection)) {
      enter(sections[0])
      return
    }
    const floor = floorOf(focusSection)
    selectedIndex = Math.max(floor, Math.min(selectedIndex, Math.max(floor, rowsOf(focusSection).length - 1)))
  }

  function handleKey(event) {
    const key = event.key
    const text = event.text
    const vertical = key === Qt.Key_Down || text === "j" ? 1 : key === Qt.Key_Up || text === "k" ? -1 : 0
    const horizontal = key === Qt.Key_Right || text === "l" ? 1 : key === Qt.Key_Left || text === "h" ? -1 : 0
    const activating = key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space
    if (vertical !== 0 || horizontal !== 0) {
      if (!cursorActive)
        cursorActive = true
      else if (vertical !== 0)
        moveCursor(vertical)
      else
        adjust(horizontal * 0.05)
      return true
    }
    if (activating) {
      if (cursorActive)
        activate()
      return true
    }
    if (text === "m" || text === "M") {
      if (cursorActive)
        muteCursor()
      return true
    }
    return false
  }

  Connections {
    target: root.mixer

    function onRowsChanged() {
      root.clamp()
    }
  }
}
