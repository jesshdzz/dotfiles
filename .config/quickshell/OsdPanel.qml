import QtQuick

Item {
    id: root
    implicitHeight: 36                       // como la pastilla cerrada: no se mueve nada
    property string kind: Osd.kind           // se conserva mientras se cierra
    Connections { target: Osd; function onKindChanged() { if (Osd.kind) root.kind = Osd.kind } }
    readonly property var audio: (kind === "microfono" ? Osd.source : Osd.sink)?.audio ?? null
    Glide {
        x: 16; width: parent.width - 32
        pace: 110
        off: root.kind !== "brillo" && (root.audio?.muted ?? true)
        value: root.kind === "brillo" ? Math.max(0, Osd.light.level) : root.audio?.volume ?? 0
        icon: root.kind === "brillo" ? "brightness" : root.kind === "microfono" ? (off ? "micOff" : "mic") : off ? "muted" : value < 0.5 ? "quiet" : "volume"
    }
}
