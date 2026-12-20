pragma Singleton
import QtQuick
import Quickshell

Singleton {
  id: root

  property var tracked: []
  property var sink: nodes[0]
  property var source: nodes[3]

  readonly property bool metered: false
  readonly property var nodes: [
    device(48, "bluez_output.4C_87_5D_2A_91_07.1", "Arc Headphones", "Audio/Sink", { "device.api": "bluez5" }, arcOut),
    device(52, "alsa_output.pci-0000_00_1f.3.analog-stereo", "Speakers", "Audio/Sink", {}, speakers),
    device(57, "alsa_output.pci-0000_01_00.1.hdmi-stereo", "Desk Monitor", "Audio/Sink", {}, monitor),
    device(61, "alsa_input.usb-Studio_Mic-00.analog-stereo", "Podcast Mic", "Audio/Source", { "device.bus": "usb" }, podcastMic),
    device(63, "alsa_input.pci-0000_00_1f.3.analog-stereo", "Built-in Microphone", "Audio/Source", {}, builtinMic),
    device(66, "bluez_input.4C_87_5D_2A_91_07.0", "Arc Headphones", "Audio/Source", { "device.api": "bluez5" }, arcIn),
    stream(81, "Spotify", spotify),
    stream(84, "Firefox", firefox),
    stream(88, "Discord", discord)
  ]

  function device(id, name, nickname, type, extra, audio) {
    const sinking = type === "Audio/Sink"
    const properties = Object.assign({ "node.name": name, "node.nick": nickname, "media.class": type }, extra)
    return { id, name, nickname, description: nickname, type, properties, ready: true, isSink: sinking, isStream: false, audio }
  }

  function stream(id, app, audio) {
    const properties = { "application.name": app, "media.class": "Stream/Output/Audio" }
    return { id, name: app.toLowerCase(), nickname: "", description: app, type: "Stream/Output/Audio", properties, ready: true, isSink: true, isStream: true, audio }
  }

  function useSink(node) {
    sink = node
  }

  function useSource(node) {
    source = node
  }

  QtObject { id: arcOut; property real volume: 0.62; property bool muted: false }
  QtObject { id: speakers; property real volume: 0.45; property bool muted: false }
  QtObject { id: monitor; property real volume: 0.8; property bool muted: false }
  QtObject { id: podcastMic; property real volume: 0.75; property bool muted: false }
  QtObject { id: builtinMic; property real volume: 0.5; property bool muted: false }
  QtObject { id: arcIn; property real volume: 0.6; property bool muted: false }
  QtObject { id: spotify; property real volume: 0.85; property bool muted: false }
  QtObject { id: firefox; property real volume: 0.55; property bool muted: false }
  QtObject { id: discord; property real volume: 0.7; property bool muted: true }
}
