import QtQuick

Item {
  id: root

  property var displays: null

  property string selectedName: ""
  property string focusSection: ""
  property int selectedIndex: 0
  property bool cursorActive: false

  property string rotateName: ""
  property int rotateIndex: 0
  property real rotateX: 0
  property real rotateY: 0

  readonly property var mirrorModes: ["mirror", "extend"]
  readonly property var segments: displays ? displays.segments : []
  readonly property var current: segments.find(segment => segment.name === selectedName)
    || segments.find(segment => segment.focused) || segments[0] || null
  readonly property int currentIndex: segments.indexOf(current)
  readonly property int currentBrightness: current && displays ? displays.brightnessOf(current.name) : -1
  readonly property bool rotating: rotateName !== ""
  readonly property int rotateTransform: {
    const display = displays ? displays.displayNamed(rotateName) : null
    return display ? (Number(display.transform) || 0) % 4 : 0
  }
  readonly property var visibleSections: {
    const list = []
    if (segments.length > 1)
      list.push("displays")
    if (currentBrightness >= 0)
      list.push("brightness")
    if (current && current.scales.length > 0)
      list.push("scale")
    if (current && current.resolutions.length > 0)
      list.push("resolution")
    if (current && current.refreshes.length > 0)
      list.push("refresh")
    if (displays && displays.mirrorAvailable)
      list.push("mirror")
    if (displays && displays.layoutMovable)
      list.push("layout")
    return list
  }

  signal closeRequested()
  signal scrollTopRequested()
  signal revealRequested(Item item)
  signal rotateRequested(string name, Item item, real x, real y)
  signal rotateMenuRequested(string name)

  function has(section, index) {
    return cursorActive && focusSection === section && selectedIndex === index
  }

  function point(section, index) {
    cursorActive = true
    focusSection = section
    selectedIndex = index
  }

  function select(name) {
    selectedName = name
  }

  function reveal(item) {
    revealRequested(item)
  }

  function sectionCount(section) {
    if (!current)
      return 0
    return section === "displays" ? segments.length
      : section === "scale" ? current.scales.length
      : section === "resolution" ? current.resolutions.length
      : section === "refresh" ? current.refreshes.length
      : section === "mirror" ? mirrorModes.length
      : section === "layout" ? 1
      : 0
  }

  function firstIndex(section) {
    return section === "brightness" ? -1
      : section === "displays" ? Math.max(0, currentIndex)
      : section === "mirror" ? (displays.mirrorEnabled ? 1 : 0)
      : 0
  }

  function enter(section) {
    focusSection = section
    selectedIndex = firstIndex(section)
  }

  function open() {
    rotateName = ""
    selectedName = ""
    const landing = ["brightness", "scale"].find(section => visibleSections.includes(section)) || visibleSections[0] || ""
    enter(landing)
    cursorActive = false
    scrollTopRequested()
  }

  function close() {
    closeRotate()
  }

  function clamp() {
    const sections = visibleSections
    if (sections.length === 0)
      return
    if (!sections.includes(focusSection))
      enter(sections[0])
    else if (focusSection === "brightness")
      selectedIndex = -1
    else if (selectedIndex < 0 || selectedIndex >= sectionCount(focusSection))
      selectedIndex = 0
  }

  function moveCursor(delta) {
    const sections = visibleSections
    const position = sections.indexOf(focusSection)
    const next = position < 0 ? 0 : Math.max(0, Math.min(sections.length - 1, position + delta))
    if (sections.length > 0 && next !== position)
      enter(sections[next])
  }

  function moveSideways(delta) {
    if (focusSection === "brightness" && current) {
      displays.adjustBrightness(current.name, delta * 5)
    } else if (focusSection === "displays") {
      const next = Math.max(0, Math.min(segments.length - 1, currentIndex + delta))
      select(segments[next].name)
      selectedIndex = next
    } else if (["scale", "resolution", "refresh", "mirror"].includes(focusSection)) {
      selectedIndex = Math.max(0, Math.min(sectionCount(focusSection) - 1, selectedIndex + delta))
    }
  }

  function chooseScale(index) {
    if (current)
      displays.setScale(current.name, current.scales[index])
  }

  function chooseResolution(index) {
    if (current)
      displays.setResolution(current.name, current.resolutions[index])
  }

  function chooseRefresh(index) {
    if (current)
      displays.setResolution(current.name, current.current, current.refreshes[index].rate)
  }

  function activate() {
    if (focusSection === "mirror")
      displays.setMirror(mirrorModes[selectedIndex] === "mirror")
    else if (focusSection === "scale")
      chooseScale(selectedIndex)
    else if (focusSection === "resolution")
      chooseResolution(selectedIndex)
    else if (focusSection === "refresh")
      chooseRefresh(selectedIndex)
  }

  function openRotate(name, item, x, y) {
    rotateRequested(name, item, x, y)
  }

  function openRotateAt(name, x, y) {
    rotateName = name
    rotateX = x
    rotateY = y
    rotateIndex = rotateTransform
  }

  function openRotateForShown() {
    if (current)
      rotateMenuRequested(current.name)
  }

  function hoverRotate(index) {
    rotateIndex = index
  }

  function closeRotate() {
    rotateName = ""
  }

  function rotate(index) {
    displays.setRotation(rotateName, index * 90)
    closeRotate()
  }

  function handleRotateKey(vertical, activating, escaping) {
    if (vertical !== 0)
      rotateIndex = Math.max(0, Math.min(3, rotateIndex + vertical))
    else if (activating)
      rotate(rotateIndex)
    else if (escaping)
      closeRotate()
    return true
  }

  function handleKey(event) {
    const key = event.key
    const text = event.text
    const ctrl = (event.modifiers & Qt.ControlModifier) !== 0
    const vertical = key === Qt.Key_Down || key === Qt.Key_J ? 1 : key === Qt.Key_Up || key === Qt.Key_K ? -1 : 0
    const horizontal = key === Qt.Key_Right || key === Qt.Key_L ? 1 : key === Qt.Key_Left || key === Qt.Key_H ? -1 : 0
    const activating = key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space
    if (rotating)
      return handleRotateKey(vertical, activating, key === Qt.Key_Escape)
    if (ctrl && cursorActive && focusSection === "layout" && current && (vertical !== 0 || horizontal !== 0)) {
      const side = vertical > 0 ? "below" : vertical < 0 ? "above" : horizontal > 0 ? "right" : "left"
      displays.placeDisplay(current.name, side)
      return true
    }
    if (vertical !== 0 || horizontal !== 0) {
      if (!cursorActive)
        cursorActive = true
      else if (vertical !== 0)
        moveCursor(vertical)
      else
        moveSideways(horizontal)
      return true
    }
    if (activating) {
      if (cursorActive)
        activate()
      return true
    }
    if (text === "r" || text === "R") {
      openRotateForShown()
      return true
    }
    return false
  }

  onVisibleSectionsChanged: clamp()
}
