pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import "Weather.js" as Weather
import "../../core/Format.js" as Format

Singleton {
  id: root

  property var report: null
  property int retryDelay: 10000
  property string fetching: ""

  readonly property var settings: Settings.values.weather || ({})
  readonly property real latitude: Weather.bounded(settings.latitude, -90, 90)
  readonly property real longitude: Weather.bounded(settings.longitude, -180, 180)
  readonly property bool located: isFinite(latitude) && isFinite(longitude)
  readonly property string units: ["metric", "imperial"].includes(settings.units) ? settings.units : "auto"
  readonly property string request: located ? `${units} ${latitude} ${longitude}` : units
  readonly property bool ready: report !== null
  readonly property string place: Format.cleanText(located ? settings.name : "", 40) || (report ? report.place : "")
  readonly property string kind: report ? Weather.kindFor(report.code, report.isDay) : "cloud"
  readonly property string condition: report ? Weather.conditionFor(report.code, report.isDay) : ""

  function refresh(force) {
    if (fetch.running)
      return
    const location = located ? [String(latitude), String(longitude)] : []
    fetching = request
    fetch.command = [Paths.script("weather.sh"), ...(force ? ["--force"] : []), units, ...location]
    fetch.running = true
  }

  function refreshIfOlder(minutes) {
    if (!report || Date.now() - report.updatedAt > minutes * 60000)
      refresh(false)
  }

  function receive(text) {
    const parsed = fetching === request ? Weather.parse(text) : null
    if (parsed)
      report = parsed
  }

  function finished(exitCode) {
    if (fetching !== request) {
      Qt.callLater(refresh, false)
      return
    }
    if (exitCode === 0) {
      retryDelay = 10000
      return
    }
    retry.interval = retryDelay
    retry.restart()
    retryDelay = Math.min(300000, retryDelay * 2)
  }

  onRequestChanged: {
    report = null
    if (!startup.running)
      Qt.callLater(refresh, false)
  }

  Process {
    id: fetch
    stdout: StdioCollector {
      onStreamFinished: root.receive(text)
    }
    onExited: exitCode => root.finished(exitCode)
  }

  Timer {
    interval: 30 * 60000
    running: true
    repeat: true
    onTriggered: root.refresh(false)
  }

  Timer {
    id: startup
    interval: 1000
    running: true
    onTriggered: root.refresh(false)
  }

  Timer {
    id: retry
    onTriggered: root.refresh(false)
  }
}
