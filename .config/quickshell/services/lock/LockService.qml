import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.core
import qs.services.system

Scope {
  id: root

  property alias locked: persisted.locked
  property bool recoverStranded: true
  property bool pamReady: false
  property bool authenticating: false
  property string passwordText: ""
  property string pendingPassword: ""
  property string failureMessage: ""
  property alias failedAttempts: persisted.failedAttempts
  property alias lockedAt: persisted.lockedAt
  property bool blanked: false

  readonly property string pamConfig: "system-auth"
  readonly property string userName: String(Quickshell.env("USER") || "")

  function lock() {
    if (!pamReady)
      return "missing-pam"
    if (!locked) {
      lockedAt = Date.now() / 1000
      failedAttempts = 0
      failureMessage = ""
      passwordText = ""
      Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "0"])
      locked = true
    }
    return "ok"
  }

  function unlock() {
    authenticating = false
    pendingPassword = ""
    passwordText = ""
    failureMessage = ""
    failedAttempts = 0
    wake()
    locked = false
  }

  function blank() {
    if (!locked || authenticating || blanked)
      return
    blanked = true
    Compositor.dispatch(`hl.dsp.dpms({ action = "disable" })`)
  }

  function wake() {
    if (!blanked)
      return
    blanked = false
    Compositor.dispatch(`hl.dsp.dpms({ action = "enable" })`)
  }

  function submit(password) {
    if (!locked || authenticating || password.length === 0)
      return
    wake()
    pendingPassword = password
    failureMessage = ""
    authenticating = true
    if (!pam.start())
      fail()
    else
      Qt.callLater(answer)
  }

  function answer() {
    if (authenticating && pam.active && pam.responseRequired)
      pam.respond(pendingPassword)
  }

  function fail() {
    if (!authenticating)
      return
    authenticating = false
    pendingPassword = ""
    if (!locked)
      return
    passwordText = ""
    failedAttempts += 1
    failureMessage = `Authentication failed (${failedAttempts})`
    wake()
  }

  function status() {
    return JSON.stringify({ locked, secure: sessionLock.secure, pam: pamReady, authenticating, failedAttempts, blanked })
  }

  PersistentProperties {
    id: persisted
    reloadableId: "lockState"

    property bool locked: false
    property int failedAttempts: 0
    property real lockedAt: 0
  }

  Binding {
    target: Quickshell
    property: "watchFiles"
    value: !root.locked
  }

  WlSessionLock {
    id: sessionLock
    locked: root.locked

    WlSessionLockSurface {
      color: Theme.background

      LockView {
        anchors.fill: parent
        lockedAt: root.lockedAt
        passwordText: root.passwordText
        authenticating: root.authenticating
        failureMessage: root.failureMessage
        failedAttempts: root.failedAttempts
        onPasswordEdited: text => {
          root.passwordText = text
          if (text.length > 0)
            root.failureMessage = ""
        }
        onSubmitted: password => root.submit(password)
        onActivity: root.wake()
      }
    }
  }

  PamContext {
    id: pam
    config: root.pamConfig
    user: root.userName
    onResponseRequiredChanged: root.answer()
    onPamMessage: root.answer()
    onCompleted: result => {
      if (!root.authenticating)
        return
      if (result === PamResult.Success && root.locked)
        root.unlock()
      else
        root.fail()
    }
    onError: root.fail()
  }

  IdleMonitor {
    enabled: root.locked
    timeout: 5
    respectInhibitors: false
    onIsIdleChanged: {
      if (isIdle)
        root.blank()
    }
  }

  FileView {
    path: `/etc/pam.d/${root.pamConfig}`
    watchChanges: true
    printErrors: false
    onLoaded: root.pamReady = true
    onLoadFailed: root.pamReady = false
    onFileChanged: reload()
  }

  Process {
    id: strandedCheck
    command: ["sh", "-c", "pgrep -x hyprlock >/dev/null || hyprctl monitors -j"]
    running: root.recoverStranded && root.pamReady && !root.locked
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const stranded = text.trim() !== "" && JSON.parse(text).some(monitor => String(monitor.solitaryBlockedBy || "").includes("LOCK"))
          if (stranded)
            root.lock()
        } catch (error) {
          return
        }
      }
    }
  }

  IpcHandler {
    target: "lock"

    function lock(): string {
      return root.lock()
    }

    function isLocked(): bool {
      return root.locked
    }

    function wake(): void {
      root.wake()
    }

    function status(): string {
      return root.status()
    }
  }
}
