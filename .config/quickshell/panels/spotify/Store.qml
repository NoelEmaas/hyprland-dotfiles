import QtQuick
import Quickshell
import Quickshell.Io
import qs.core
import "Spotify.js" as Spotify

Item {
  id: root

  readonly property string helper: Paths.script("spotify-panel")
  readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || Paths.home + "/.cache") + "/spotify-panel"

  property bool active: false
  property var status: ({})
  property bool statusKnown: false
  property bool signingIn: false
  property string setupError: ""
  property var homeData: null
  property bool homeBusy: false
  property var sectionData: ({})
  property bool loading: false
  property int homeGeneration: 0
  property int listGeneration: 0
  property var now: ({ active: false })
  property double clock: Date.now()
  property bool nowBusy: false
  property var devices: []
  property var pendingPlay: null

  readonly property bool ready: !!status.client_id && !!status.signed_in
  readonly property real position: Spotify.position(now, clock)
  readonly property real duration: now.active && now.item ? now.item.duration : 0

  signal message(string text, string tone, int duration)
  signal statusRead()
  signal deviceNeeded()
  signal started()
  signal clientSaved()

  function call(args, callback) {
    const process = requestComponent.createObject(root, { command: [helper].concat(args), callback: callback || null })
    process.running = true
  }

  function handleError(result) {
    if (!result || !result.error)
      return false
    const code = result.error
    if (code === "signed_out")
      status = Object.assign({}, status, { signed_in: false })
    else if (code === "not_set_up")
      status = Object.assign({}, status, { client_id: false })
    else if (code === "choose_device") {
      devices = result.devices || []
      deviceNeeded()
      message("Pick where to play", "info", 0)
    } else if (code === "app_signin" || code === "nothing_playing" || code === "list_end")
      message(result.message, "info", 6000)
    else
      message(result.message || "Something went wrong", "bad", 0)
    return true
  }

  function refreshStatus() {
    call(["status"], result => {
      status = result
      statusKnown = true
      statusRead()
    })
  }

  function loadHome() {
    const generation = ++homeGeneration
    homeBusy = true
    call(["home"], result => {
      if (generation !== homeGeneration)
        return
      homeBusy = false
      if (!handleError(result))
        homeData = result
    })
  }

  function cancelList() {
    listGeneration++
    loading = false
  }

  function fetchList(args, quiet, onResult) {
    const generation = ++listGeneration
    if (!quiet)
      loading = true
    call(args, result => {
      if (generation !== listGeneration)
        return
      loading = false
      if (!handleError(result))
        onResult(result)
    })
  }

  function loadSection(name, more) {
    const have = more ? sectionData[name] || null : null
    const offset = have ? Spotify.shownCount(name, have) : 0
    fetchList(["section", name, String(offset)], have !== null, result => {
      if (have)
        result.rows = have.rows.concat(result.rows)
      sectionData = Object.assign({}, sectionData, { [name]: result })
    })
  }

  function pollNow() {
    if (nowBusy)
      return
    nowBusy = true
    call(["now"], result => {
      nowBusy = false
      if (result.error) {
        if (result.error === "signed_out")
          handleError(result)
        return
      }
      result.at = Date.now()
      now = result
    })
  }

  function refreshSoon() {
    nowSoon.restart()
  }

  function play(args, deviceId) {
    if (!args)
      return
    pendingPlay = args
    message("Starting…", "info", 30000)
    call(deviceId ? args.concat(["--device", deviceId]) : args, result => {
      if (handleError(result))
        return
      pendingPlay = null
      started()
      refreshSoon()
    })
  }

  function queue(item) {
    if (!item || item.kind !== "track")
      return
    call(["queue", item.uri], result => {
      if (!handleError(result))
        message("Added to the queue", "good", 0)
    })
  }

  function control(command) {
    call([command], result => {
      if (!handleError(result))
        refreshSoon()
    })
    if (command === "toggle" && now.active)
      now = Object.assign({}, now, { progress: position, at: Date.now(), playing: !now.playing })
  }

  function toggleShuffle() {
    call(["shuffle", now.shuffle ? "off" : "on"], result => {
      if (!handleError(result))
        refreshSoon()
    })
  }

  function seek(fraction) {
    if (!now.active || duration <= 0)
      return
    const target = Math.round(Math.max(0, Math.min(1, fraction)) * duration)
    now = Object.assign({}, now, { progress: target, at: Date.now() })
    call(["seek", String(target)], result => handleError(result))
  }

  function loadDevices() {
    call(["devices"], result => {
      if (!handleError(result))
        devices = result.devices || []
    })
  }

  function useDevice(device) {
    if (!device)
      return
    if (pendingPlay) {
      play(pendingPlay, device.id)
      return
    }
    call(["transfer", device.id], result => {
      if (handleError(result))
        return
      started()
      message("Playing on " + device.name, "good", 0)
      refreshSoon()
    })
  }

  function showApp() {
    call(["app", "show"])
  }

  function saveClientId(text) {
    setupError = ""
    call(["setup", "--client-id", text.trim()], result => {
      if (result.error) {
        setupError = result.message || "That didn’t work"
        return
      }
      status = result
      clientSaved()
    })
  }

  function signIn() {
    if (signingIn)
      return
    signingIn = true
    setupError = ""
    call(["login"], result => {
      signingIn = false
      if (result.error)
        setupError = result.message || "The sign-in didn’t finish"
      else
        refreshStatus()
    })
  }

  function setStartOn(choice) {
    call(["setup", "--start-on", choice], result => {
      if (!result.error)
        status = result
    })
  }

  function reloadCache() {
    homeCache.reload()
  }

  Component {
    id: requestComponent

    Process {
      id: request

      property var callback: null

      stdout: StdioCollector {
        id: collector

        onStreamFinished: {
          const lines = String(collector.text || "").trim().split("\n")
          let result = null
          try {
            result = JSON.parse(lines[lines.length - 1])
          } catch (error) {
            result = { error: "helper", message: "The Spotify helper didn’t answer" }
          }
          const done = request.callback
          request.callback = null
          if (done)
            done(result || {})
          Qt.callLater(() => request.destroy())
        }
      }
    }
  }

  FileView {
    id: homeCache
    path: root.cacheDir + "/home.json"
    printErrors: false
    onLoaded: {
      if (root.homeData)
        return
      try {
        root.homeData = JSON.parse(text())
      } catch (error) {
        root.homeData = null
      }
    }
  }

  Timer {
    running: root.active && root.ready
    interval: 4000
    repeat: true
    onTriggered: root.pollNow()
  }

  Timer {
    running: root.active && root.now.playing === true
    interval: 500
    repeat: true
    onTriggered: root.clock = Date.now()
  }

  Timer {
    id: nowSoon
    interval: 700
    onTriggered: root.pollNow()
  }
}
