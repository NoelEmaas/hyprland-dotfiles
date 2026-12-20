pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.core

Singleton {
  id: root

  property var tracked: []

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource
  readonly property var nodes: Pipewire.nodes ? Array.from(Pipewire.nodes.values) : []
  readonly property bool metered: true

  function useSink(node) {
    Pipewire.preferredDefaultAudioSink = node
    Quickshell.execDetached([Paths.script("audio.sh"), "output", `${node.id}`, `${node.name}`])
  }

  function useSource(node) {
    if (node.audio)
      Pipewire.preferredDefaultAudioSource = node
    Quickshell.execDetached([Paths.script("audio.sh"), "input", `${node.id}`, `${node.name}`])
  }

  PwObjectTracker {
    objects: root.tracked
  }
}
