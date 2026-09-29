pragma Singleton
import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: root
    visible: false
    width: 0
    height: 0

    // Follows PipeWire's own default sink, so switching output — plugging in
    // headphones, say — is picked up with no polling and no re-query.
    readonly property PwNode sink: Pipewire.defaultAudioSink

    // PwNode.audio stays null unless the node is tracked, so bind whichever
    // node is currently the default. This replaces the old `pactl subscribe`
    // watcher: the service now talks to PipeWire directly and spawns no
    // subprocess at all, so there is nothing left that can orphan itself and
    // hold a pipewire-pulse client slot.
    PwObjectTracker { objects: root.sink ? [root.sink] : [] }

    readonly property PwNodeAudio audio: root.sink ? root.sink.audio : null

    // True once a default sink exists and its audio data is live.
    readonly property bool available: root.audio !== null

    // 0-100, matching what the widgets render.
    readonly property int  volume: root.audio ? Math.round(root.audio.volume * 100) : 0
    readonly property bool muted:  root.audio ? root.audio.muted : false

    readonly property real step: 0.05

    function toggleMute() {
        if (root.audio) root.audio.muted = !root.audio.muted
    }

    // delta > 0 raises, delta < 0 lowers. Capped at 100% to match the `-l 1`
    // on niri's XF86AudioRaiseVolume binding.
    function setVolume(delta) {
        if (!root.audio) return
        var next = root.audio.volume + (delta > 0 ? root.step : -root.step)
        root.audio.volume = Math.max(0, Math.min(1, next))
    }

    // Absolute percentage (0-100), for the notification centre slider.
    function setVolumePercent(percent) {
        if (!root.audio) return
        root.audio.volume = Math.max(0, Math.min(1, percent / 100))
    }
}
