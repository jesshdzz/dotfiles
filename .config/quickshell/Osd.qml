pragma Singleton
// Cambia el volumen, el micrófono o el brillo y lo enseña un momento en la pastilla central
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire

Singleton {
    id: root
    property string kind: ""       // "", "volumen", "microfono" o "brillo"
    property string screen: ""
    readonly property var light: Brightness.of(screen)
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.sink, root.source] }

    function show(what, on) { screen = on; kind = what; hide.restart() }
    function focused() { return Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name }
    // what: "raise", "lower", "mute" o "mic"
    function volume(what, on = focused()) {
        const audio = (what === "mic" ? source : sink)?.audio
        if (!audio) return
        if (what === "mute" || what === "mic") audio.muted = !audio.muted
        else {
            if (what === "raise") audio.muted = false
            audio.volume = Math.max(0, Math.min(1, Math.round((audio.volume + (what === "raise" ? 0.05 : -0.05)) * 100) / 100))
        }
        show(what === "mic" ? "microfono" : "volumen", on)
    }
    function brightness(what, on = focused()) { if (Brightness.of(on).step(what === "raise")) show("brillo", on) }
    Timer { id: hide; interval: 1500; onTriggered: root.kind = "" }
}
