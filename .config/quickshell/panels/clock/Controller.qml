import QtQuick
import "Calendar.js" as Calendar

Item {
  id: root

  property date today: new Date()
  property int viewYear: today.getFullYear()
  property int viewMonth: today.getMonth()
  property bool editingLife: false
  property real wheelRemainder: 0

  readonly property alias prefs: prefs
  readonly property string todayKey: Calendar.keyForDate(today)
  readonly property bool viewingCurrentMonth: viewYear === today.getFullYear() && viewMonth === today.getMonth()
  readonly property var locale: Qt.locale()
  readonly property int weekStart: Calendar.normalizedWeekStart(prefs.weekStart, locale.firstDayOfWeek)
  readonly property var weekdays: Calendar.weekdayOrder(weekStart)
  readonly property var weeks: Calendar.monthGrid(viewYear, viewMonth, weekStart, todayKey)
  readonly property var weekDays: Calendar.weekAround(today, weekStart)
  readonly property int currentWeek: Calendar.isoWeek(today.getFullYear(), today.getMonth(), today.getDate())
  readonly property string monthTitle: `${locale.standaloneMonthName(viewMonth, Locale.LongFormat)} ${viewYear}`
  readonly property string nextWeekStartName: locale.dayName(Calendar.toggledWeekStart(weekStart), Locale.LongFormat)
  readonly property real yearDone: Calendar.yearProgress(today.getFullYear(), today.getMonth(), today.getDate())
  readonly property int birthYear: Calendar.parseBirthYear(prefs.birthYear, today.getFullYear())
  readonly property int lifeExpectancy: Calendar.parseLifeExpectancy(prefs.lifeExpectancy)
  readonly property real lifeDone: Calendar.lifeProgress(birthYear, today.getFullYear(), lifeExpectancy)

  signal closeRequested()
  signal editingFinished()

  function open() {
    goToToday()
  }

  function close() {
    if (editingLife)
      stopEditingLife()
  }

  function goToToday() {
    viewYear = today.getFullYear()
    viewMonth = today.getMonth()
  }

  function moveMonth(delta) {
    const next = Calendar.stepMonth(viewYear, viewMonth, delta)
    viewYear = next.year
    viewMonth = next.month
  }

  function moveYear(delta) {
    moveMonth(delta * 12)
  }

  function wheel(delta) {
    wheelRemainder += delta
    const steps = Math.trunc(wheelRemainder / 120)
    if (steps === 0)
      return
    wheelRemainder -= steps * 120
    moveMonth(-steps)
  }

  function toggleWeekStart() {
    prefs.save({ weekStart: Calendar.weekStartName(Calendar.toggledWeekStart(weekStart)) })
  }

  function startEditingLife() {
    editingLife = true
  }

  function stopEditingLife() {
    editingLife = false
    editingFinished()
  }

  function commitLife(bornText, expectancyText) {
    prefs.save({
      birthYear: Calendar.parseBirthYear(bornText, today.getFullYear()),
      lifeExpectancy: Calendar.parseLifeExpectancy(expectancyText)
    })
    stopEditingLife()
  }

  function clearLife() {
    if (birthYear > 0)
      prefs.save({ birthYear: 0 })
  }

  function handleKey(event) {
    const moves = {
      [Qt.Key_Left]: () => moveMonth(-1),
      [Qt.Key_Right]: () => moveMonth(1),
      [Qt.Key_Up]: () => moveYear(-1),
      [Qt.Key_Down]: () => moveYear(1),
      [Qt.Key_Return]: goToToday,
      [Qt.Key_Enter]: goToToday
    }
    const typed = {
      "[": () => moveMonth(-1),
      "]": () => moveMonth(1),
      "{": () => moveYear(-1),
      "}": () => moveYear(1),
      "t": goToToday,
      "w": toggleWeekStart
    }
    const action = moves[event.key] || typed[event.text.toLowerCase()]
    if (!action)
      return false
    action()
    return true
  }

  Prefs {
    id: prefs
  }

  WallClock {
    id: clock
    onDateChanged: {
      if (Calendar.keyForDate(clock.date) === root.todayKey)
        return
      const follow = root.viewingCurrentMonth
      root.today = clock.date
      if (follow)
        root.goToToday()
    }
  }
}
