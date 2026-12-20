.pragma library
.import "../../core/Format.js" as Format

const dayMs = 86400000
const weekdayNames = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
const defaultLifeExpectancy = 90

function dateKey(year, month, day) {
  return `${year}-${Format.pad2(Number(month) + 1)}-${Format.pad2(day)}`
}

function keyForDate(date) {
  return dateKey(date.getFullYear(), date.getMonth(), date.getDate())
}

function msUntilNextTick(nowMs, step) {
  return step - nowMs % step
}

function coerceWeekStart(value) {
  if (value === undefined || value === null)
    return null
  if (typeof value === "number")
    return isFinite(value) ? ((Math.round(value) % 7) + 7) % 7 : null
  const text = String(value).trim().toLowerCase()
  if (text === "")
    return null
  const named = weekdayNames.findIndex(day => day === text || day.slice(0, 3) === text)
  if (named >= 0)
    return named
  const parsed = parseInt(text, 10)
  return isFinite(parsed) ? ((parsed % 7) + 7) % 7 : null
}

function normalizedWeekStart(value, fallback) {
  const configured = coerceWeekStart(value)
  if (configured !== null)
    return configured
  const fallbackStart = coerceWeekStart(fallback)
  return fallbackStart === null ? 1 : fallbackStart
}

function weekStartName(index) {
  return weekdayNames[normalizedWeekStart(index, 1)]
}

function toggledWeekStart(index) {
  return normalizedWeekStart(index, 1) === 1 ? 0 : 1
}

function weekdayOrder(weekStart) {
  const start = normalizedWeekStart(weekStart, 1)
  return Array.from({ length: 7 }, (_, offset) => (start + offset) % 7)
}

function isoWeek(year, month, day) {
  const date = new Date(Date.UTC(year, month, day))
  const weekday = date.getUTCDay() || 7
  date.setUTCDate(date.getUTCDate() + 4 - weekday)
  const yearStart = Date.UTC(date.getUTCFullYear(), 0, 1)
  return Math.ceil(((date.getTime() - yearStart) / dayMs + 1) / 7)
}

function dayOfYear(year, month, day) {
  return Math.round((Date.UTC(year, month, day) - Date.UTC(year, 0, 1)) / dayMs) + 1
}

function yearProgress(year, month, day) {
  const total = dayOfYear(year, 11, 31)
  return Math.max(0, Math.min(1, (dayOfYear(year, month, day) - 1) / total))
}

function parseBirthYear(value, currentYear) {
  const text = String(value === undefined || value === null ? "" : value).trim()
  if (!/^\d{4}$/.test(text))
    return 0
  const year = parseInt(text, 10)
  return year > currentYear || year < currentYear - 120 ? 0 : year
}

function parseLifeExpectancy(value) {
  const text = String(value === undefined || value === null ? "" : value).trim()
  if (!/^\d+$/.test(text))
    return defaultLifeExpectancy
  const years = parseInt(text, 10)
  return years <= 0 || years > 150 ? defaultLifeExpectancy : years
}

function lifeProgress(birthYear, currentYear, expectancy) {
  const born = parseBirthYear(birthYear, currentYear)
  if (born <= 0)
    return 0
  return Math.max(0, Math.min(1, (currentYear - born) / parseLifeExpectancy(expectancy)))
}

function monthGrid(year, month, weekStart, todayKey) {
  const start = normalizedWeekStart(weekStart, 1)
  const leading = (new Date(Date.UTC(year, month, 1)).getUTCDay() - start + 7) % 7
  const cursor = new Date(Date.UTC(year, month, 1 - leading))
  const weeks = []
  for (let row = 0; row < 6; row++) {
    const days = []
    for (let column = 0; column < 7; column++) {
      const cellYear = cursor.getUTCFullYear()
      const cellMonth = cursor.getUTCMonth()
      const cellDay = cursor.getUTCDate()
      const key = dateKey(cellYear, cellMonth, cellDay)
      days.push({
        key,
        day: cellDay,
        weekday: cursor.getUTCDay(),
        inMonth: cellMonth === month && cellYear === year,
        today: key === todayKey
      })
      cursor.setUTCDate(cellDay + 1)
    }
    weeks.push(days)
  }
  return weeks
}

function weekAround(today, weekStart) {
  const offset = (today.getDay() - normalizedWeekStart(weekStart, 1) + 7) % 7
  return Array.from({ length: 7 }, (_, index) => {
    const date = new Date(today.getFullYear(), today.getMonth(), today.getDate() - offset + index, 12)
    return { day: date.getDate(), weekday: date.getDay(), today: index === offset, past: index < offset }
  })
}

function stepMonth(year, month, delta) {
  const target = new Date(Date.UTC(year, Number(month) + Number(delta), 1))
  return { year: target.getUTCFullYear(), month: target.getUTCMonth() }
}
