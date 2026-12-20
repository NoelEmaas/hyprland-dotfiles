.pragma library
.import "../../ui/Icons.js" as Icons
.import "../../core/Format.js" as Format

const tiles = {
  "clear": { top: "#4F7FE0", bottom: "#8DB2F7", icon: Icons.sun, ink: "#FFE6A0" },
  "partly": { top: "#5A82D6", bottom: "#9DB8EE", icon: Icons.cloudSun, ink: "#FFF1CC" },
  "night": { top: "#26295A", bottom: "#4B4F94", icon: Icons.moon, ink: "#E6E8FF" },
  "night-cloud": { top: "#2F3354", bottom: "#565C86", icon: Icons.cloud, ink: "#E3E6F5" },
  "cloud": { top: "#566074", bottom: "#8E97AA", icon: Icons.cloud, ink: "#F1F3F8" },
  "fog": { top: "#666B74", bottom: "#9CA1AA", icon: Icons.fog, ink: "#F1F2F4" },
  "rain": { top: "#36557E", bottom: "#5F82AE", icon: Icons.rain, ink: "#DCEAFF" },
  "snow": { top: "#7F95B5", bottom: "#B8C7DD", icon: Icons.snow, ink: "#FFFFFF" },
  "storm": { top: "#3A3F5C", bottom: "#666C90", icon: Icons.storm, ink: "#FFE08A" }
}

const compassPoints = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]

function tileFor(kind) {
  return tiles[kind] || tiles.cloud
}

function kindFor(code, day) {
  if (code === 0 || code === 1)
    return day ? "clear" : "night"
  if (code === 2)
    return day ? "partly" : "night-cloud"
  if (code === 45 || code === 48)
    return "fog"
  if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82))
    return "rain"
  if ((code >= 71 && code <= 77) || code === 85 || code === 86)
    return "snow"
  if (code >= 95 && code <= 99)
    return "storm"
  return "cloud"
}

function conditionFor(code, day) {
  if (code === 0)
    return day ? "Sunny" : "Clear"
  if (code === 1)
    return "Mostly clear"
  if (code === 2)
    return "Partly cloudy"
  if (code === 3)
    return "Cloudy"
  if (code === 45 || code === 48)
    return "Fog"
  if (code >= 51 && code <= 57)
    return "Drizzle"
  if (code >= 61 && code <= 67)
    return "Rain"
  if (code >= 71 && code <= 77)
    return "Snow"
  if (code >= 80 && code <= 82)
    return "Showers"
  if (code === 85 || code === 86)
    return "Snow showers"
  if (code >= 95 && code <= 99)
    return "Thunderstorm"
  return ""
}

function bounded(value, low, high) {
  const number = Number(value)
  return value !== null && value !== "" && isFinite(number) && number >= low && number <= high ? number : NaN
}

function code(value) {
  const number = bounded(value, 0, 99)
  return isFinite(number) ? Math.round(number) : 3
}

function at(list, index) {
  return Array.isArray(list) ? list[index] : undefined
}

function clockOf(stamp) {
  const match = /T(\d\d):(\d\d)/.exec(Format.cleanText(stamp, 32))
  return match ? `${match[1]}:${match[2]}` : ""
}

function degrees(value) {
  return isFinite(value) ? `${Math.round(value)}°` : "--"
}

function compass(direction) {
  return isFinite(direction) ? compassPoints[Math.round(direction / 45) % 8] : ""
}

function hoursOf(hourly, temperatureRange) {
  const times = Array.isArray(hourly.time) ? hourly.time.slice(0, 24) : []
  return times.map((stamp, index) => ({
    time: clockOf(stamp).slice(0, 2),
    temp: bounded(at(hourly.temperature_2m, index), ...temperatureRange),
    code: code(at(hourly.weather_code, index)),
    isDay: Number(at(hourly.is_day, index)) !== 0,
    rain: bounded(at(hourly.precipitation_probability, index), 0, 100)
  })).filter(hour => isFinite(hour.temp) && hour.time !== "").slice(0, 7)
}

function daysOf(daily, temperatureRange) {
  const dates = Array.isArray(daily.time) ? daily.time.slice(0, 16) : []
  return dates.map((stamp, index) => {
    const parts = /^(\d{4})-(\d\d)-(\d\d)$/.exec(Format.cleanText(stamp, 16))
    return {
      date: parts ? new Date(Number(parts[1]), Number(parts[2]) - 1, Number(parts[3]), 12) : null,
      high: bounded(at(daily.temperature_2m_max, index), ...temperatureRange),
      low: bounded(at(daily.temperature_2m_min, index), ...temperatureRange),
      code: code(at(daily.weather_code, index)),
      rain: bounded(at(daily.precipitation_probability_max, index), 0, 100)
    }
  }).filter(day => day.date !== null && isFinite(day.high) && isFinite(day.low)).slice(0, 6)
}

function parse(text) {
  if (!text || text.length > 400000)
    return null
  let report
  try {
    report = JSON.parse(text)
  } catch (error) {
    return null
  }
  if (!report || typeof report !== "object" || !report.current || typeof report.current !== "object")
    return null
  const imperial = report.units === "imperial"
  const temperatureRange = imperial ? [-150, 160] : [-100, 70]
  const current = report.current
  const temperature = bounded(current.temperature_2m, ...temperatureRange)
  if (!isFinite(temperature))
    return null
  const hourly = report.hourly && typeof report.hourly === "object" ? report.hourly : {}
  const daily = report.daily && typeof report.daily === "object" ? report.daily : {}
  const location = report.location && typeof report.location === "object" ? report.location : {}
  const hours = hoursOf(hourly, temperatureRange)
  const days = daysOf(daily, temperatureRange)
  const fetched = bounded(report.fetched, 0, 1e11)
  return {
    imperial,
    temperature,
    code: code(current.weather_code),
    isDay: Number(current.is_day) !== 0,
    feelsLike: bounded(current.apparent_temperature, ...temperatureRange),
    humidity: bounded(current.relative_humidity_2m, 0, 100),
    wind: bounded(current.wind_speed_10m, 0, 500),
    windDirection: bounded(current.wind_direction_10m, 0, 360),
    uv: bounded(at(hourly.uv_index, 0), 0, 20),
    high: days.length > 0 ? days[0].high : NaN,
    low: days.length > 0 ? days[0].low : NaN,
    sunrise: clockOf(at(daily.sunrise, 0)),
    sunset: clockOf(at(daily.sunset, 0)),
    hours,
    days,
    place: Format.cleanText(location.place, 40).split(",")[0],
    updatedAt: isFinite(fetched) ? fetched * 1000 : Date.now()
  }
}
