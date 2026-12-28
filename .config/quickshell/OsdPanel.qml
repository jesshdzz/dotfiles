import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: root
    implicitWidth: 320
    implicitHeight: 48
    property string kind: Osd.kind           // se conserva mientras se cierra
    Connections { target: Osd; function onKindChanged() { if (Osd.kind) root.kind = Osd.kind } }
    readonly property PwNode node: kind === "microfono" ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink
    PwObjectTracker { objects: [root.node] }
    Glide {
        readonly property var audio: root.node?.audio ?? null
        x: 20; y: 6; width: 280
        off: root.kind !== "brillo" && (audio?.muted ?? true)
        value: root.kind === "brillo" ? Osd.level : audio?.volume ?? 0
        icon: root.kind === "brillo" ? "brightness" : root.kind === "microfono" ? (off ? "micOff" : "mic") : off ? "muted" : value < 0.5 ? "quiet" : "volume"
        enabled: true
    }
}
