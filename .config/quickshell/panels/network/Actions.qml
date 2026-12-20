import QtQuick
import Quickshell.Io
import qs.core
import "../../services/network/Network.js" as Net

Item {
  id: root

  property var store: null
  property string ssid: ""
  property string kind: ""
  property bool switching: false
  property string failedSsid: ""
  property string failedKind: ""
  property string failure: ""

  readonly property bool busy: kind !== ""
  readonly property string script: Paths.script("network.sh")

  signal reprompt(string ssid)
  signal finished(string ssid, string kind)

  function rowFor(name) {
    return store ? store.rows.find(row => row.ssid === name) || null : null
  }

  function settled(row) {
    if (kind === "connect")
      return row.connected
    if (kind === "disconnect")
      return !row.connected && !row.changing
    return !row.known && !row.changing
  }

  function begin(kindName, row, command, secret) {
    if (busy || runner.running || !row)
      return
    switching = kindName === "connect" && store.kind !== "disconnected"
    ssid = row.ssid
    kind = kindName
    clearFailure()
    if (settled(row)) {
      finish()
      return
    }
    runner.secret = secret || ""
    runner.command = command
    runner.running = true
    timeout.restart()
  }

  function connect(row) {
    begin("connect", row, [script, "connect", store.wifiInterface, row.ssid])
  }

  function join(row, passphrase) {
    begin("connect", row, [script, "join", store.wifiInterface, row.ssid], passphrase)
  }

  function enterprise(row, identity, password) {
    begin("connect", row, [script, "enterprise", store.wifiInterface, row.ssid, identity], password)
  }

  function disconnect(row) {
    begin("disconnect", row, ["nmcli", "device", "disconnect", store.wifiInterface])
  }

  function forget(row) {
    begin("forget", row, [script, "forget", row.ssid])
  }

  function stop() {
    timeout.stop()
    failDelay.stop()
    kind = ""
    ssid = ""
    switching = false
  }

  function finish() {
    const done = { ssid, kind }
    stop()
    finished(done.ssid, done.kind)
  }

  function fail(name, text, reason) {
    if (!busy || name !== ssid)
      return
    const row = rowFor(name)
    const needsCredentials = row !== null && Net.requiresCredentials(row.security)
    const connecting = kind === "connect"
    failedSsid = ssid
    failedKind = kind
    failure = text || Net.failureText(reason, needsCredentials)
    stop()
    if (connecting && Net.shouldReprompt(reason, needsCredentials))
      reprompt(name)
  }

  function clearFailure() {
    failedSsid = ""
    failedKind = ""
    failure = ""
  }

  function check() {
    if (failedKind === "connect" && store.rows.some(row => row.ssid === failedSsid && row.connected && !row.changing))
      clearFailure()
    const row = rowFor(ssid)
    if (busy && (row ? settled(row) : kind === "forget"))
      finish()
  }

  Connections {
    target: root.store

    function onRowsChanged() {
      root.check()
    }

    function onConnectionFailed(name, reason) {
      root.fail(name, "", reason)
    }
  }

  Process {
    id: runner

    property string secret: ""

    stdinEnabled: true
    stderr: StdioCollector {
      id: errors
    }
    onStarted: {
      if (secret !== "")
        write(secret + "\n")
      secret = ""
    }
    onExited: code => {
      if (code === 0 || !root.busy)
        return
      failDelay.target = root.ssid
      failDelay.reason = errors.text.includes("Secrets were required") ? "no-secrets" : "other"
      failDelay.restart()
    }
  }

  Timer {
    id: failDelay

    property string target: ""
    property string reason: ""

    interval: 750
    onTriggered: root.fail(target, "", reason)
  }

  Timer {
    id: timeout
    interval: 35000
    onTriggered: {
      runner.running = false
      root.fail(root.ssid, Net.timeoutText(root.kind), "")
    }
  }
}
