pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.core
import qs.services.system
import "Audio.js" as Audio

Singleton {
  id: root

  readonly property bool live: Panels.currentName === "audio"
  readonly property var sink: AudioGraph.sink
  readonly property var source: AudioGraph.source
  readonly property var nodes: AudioGraph.nodes
  readonly property var players: Mpris.players ? Array.from(Mpris.players.values) : []

  property var sinkAvailability: ({})
  property var sourceAvailability: ({})
  property var lastSinks: []
  property var lastSources: []

  readonly property var candidateSinks: nodes.filter(node => node && node.isSink && !node.isStream)
  readonly property var candidateSources: nodes.filter(node => Audio.isInputDevice(node, sourceAvailability))
  readonly property var streams: nodes.filter(node => Audio.isPlaybackStream(node) && node.audio)
  readonly property var sinks: Audio.availableDevices(candidateSinks, sinkAvailability, sink)
  readonly property var sources: Audio.availableDevices(candidateSources, sourceAvailability, source)

  property var sinkRows: []
  property var sourceRows: []
  property var streamRows: []

  readonly property bool hasOutput: !!(sink && sink.audio)
  readonly property real outputVolume: hasOutput ? sink.audio.volume : 0
  readonly property bool outputMuted: hasOutput && sink.audio.muted

  readonly property bool inputViaWpctl: untyped.active
  readonly property bool inputKnown: !inputViaWpctl || untyped.known
  readonly property bool hasInput: !!(source && source.audio) || (inputViaWpctl && untyped.known)
  readonly property real inputVolume: inputViaWpctl ? untyped.volume : (source && source.audio ? source.audio.volume : 0)
  readonly property bool inputMuted: inputViaWpctl ? untyped.muted : !!(source && source.audio && source.audio.muted)
  readonly property var peakNode: inputViaWpctl || !AudioGraph.metered ? null : source

  readonly property bool anyAudible: (hasOutput && !outputMuted) || (hasInput && !inputMuted)
  readonly property string subtitle: Audio.subtitle(hasOutput, outputMuted, Audio.nodeLabel(sink))

  signal rowsChanged()

  function nodeFor(row) {
    return row ? nodes.find(node => node && node.id === row.id && String(node.name || "") === row.name) || null : null
  }

  function snapshot() {
    if (!live)
      return
    sinkRows = Audio.rowSnapshot(sinks.length > 0 ? sinks : lastSinks)
    sourceRows = Audio.rowSnapshot(sources.length > 0 ? sources : lastSources)
    streamRows = Audio.rowSnapshot(streams)
    rowsChanged()
  }

  function clearRows() {
    settle.stop()
    sinkRows = []
    sourceRows = []
    streamRows = []
  }

  function setOutputVolume(value) {
    if (hasOutput)
      sink.audio.volume = Audio.clamp(value, 0, 1)
  }

  function toggleOutputMute() {
    if (hasOutput)
      sink.audio.muted = !sink.audio.muted
  }

  function setInputVolume(value) {
    if (inputViaWpctl)
      untyped.setVolume(value)
    else if (source && source.audio)
      source.audio.volume = Audio.clamp(value, 0, 1)
  }

  function setInputMuted(muted) {
    if (inputViaWpctl)
      untyped.setMuted(muted)
    else if (source && source.audio)
      source.audio.muted = muted
  }

  function toggleInputMute() {
    if (hasInput)
      setInputMuted(!inputMuted)
  }

  function toggleAllMuted() {
    const mute = anyAudible
    if (hasOutput)
      sink.audio.muted = mute
    if (hasInput)
      setInputMuted(mute)
  }

  function setStreamVolume(node, value) {
    if (node && node.audio)
      node.audio.volume = Audio.clamp(value, 0, 1.5)
  }

  function toggleStreamMute(node) {
    if (node && node.audio)
      node.audio.muted = !node.audio.muted
  }

  function useSink(node) {
    if (node)
      AudioGraph.useSink(node)
  }

  function useSource(node) {
    if (node)
      AudioGraph.useSource(node)
  }

  function streamLabel(node) {
    return Audio.streamLabel(node, players, streams)
  }

  onLiveChanged: live ? snapshot() : clearRows()
  onSinksChanged: {
    if (sinks.length > 0)
      lastSinks = sinks
    if (live)
      settle.restart()
  }
  onSourcesChanged: {
    if (sources.length > 0)
      lastSources = sources
    if (live)
      settle.restart()
  }
  onStreamsChanged: if (live) settle.restart()

  Binding {
    target: AudioGraph
    property: "tracked"
    value: [...new Set([root.sink, root.source, ...root.candidateSinks, ...root.candidateSources, ...root.streams].filter(node => node))]
  }

  WpctlInput {
    id: untyped
    node: root.source
    live: root.live
  }

  Timer {
    id: settle
    interval: 75
    onTriggered: root.snapshot()
  }

  Timer {
    interval: 5000
    running: root.live
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!sinkCheck.running)
        sinkCheck.running = true
      if (!sourceCheck.running)
        sourceCheck.running = true
    }
  }

  Process {
    id: sinkCheck
    command: [Paths.script("audio.sh"), "availability", "sinks"]
    stdout: StdioCollector {
      onStreamFinished: root.sinkAvailability = Audio.parseAvailability(text)
    }
  }

  Process {
    id: sourceCheck
    command: [Paths.script("audio.sh"), "availability", "sources"]
    stdout: StdioCollector {
      onStreamFinished: root.sourceAvailability = Audio.parseAvailability(text)
    }
  }
}
