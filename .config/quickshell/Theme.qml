pragma Singleton
// Colores del tema actual: los lee de themes/current-colors (lo escribe theme-set.sh) y cambia poco a poco al nuevo.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string scripts: home + "/.config/hypr/scripts"
    property var current: ({})
    property var preview: null       // la del selector de temas, mientras se elige
    readonly property var palette: preview ?? current

    property color bg: hex("bg", "1a1b26")
    property color fg: hex("fg", "c0caf5")
    property color dim: hex("dim", "8f97c0")
    property color pop: hex("pop", "ff9e64")
    property color red: hex("red", "f7768e")
    // Más transparente que la terminal, pero siguiendo lo que el tema necesita para leerse (theme-colors.py)
    readonly property color glass: Qt.alpha(bg, Number(palette.opacity ?? 0.84) - 0.1)
    readonly property color faint: Qt.alpha(fg, 0.13)
    readonly property color onPop: palette.pop_fg ? hex("pop_fg") : light ? fg : bg   // texto sobre el color de contraste
    readonly property bool light: palette.mode === "light"
    Behavior on bg { ColorAnimation { duration: root.preview ? 350 : 1200; easing.type: Easing.InOutQuad } }
    Behavior on fg { ColorAnimation { duration: root.preview ? 350 : 1200; easing.type: Easing.InOutQuad } }
    Behavior on dim { ColorAnimation { duration: root.preview ? 350 : 1200; easing.type: Easing.InOutQuad } }
    Behavior on pop { ColorAnimation { duration: root.preview ? 350 : 1200; easing.type: Easing.InOutQuad } }

    readonly property string font: "Rubik"
    // El tema Nothing trae su propia letra para la hora
    readonly property bool dots: (palette.lock_font ?? "").startsWith("Doto")
    // Arranca al instante y frena despacio, como las ventanas (hyprland.lua, curva «silk»)
    readonly property var silk: [0.16, 1, 0.3, 1, 1, 1]

    function parse(text) {   // formato de themes/<tema>/colors; si una clave se repite, vale la última
        const found = {}, pair = /\b(\w+)=(?:"([^"]*)"|'([^']*)'|(\S+))/g
        for (let m; (m = pair.exec(text)) !== null;) found[m[1]] = m[2] ?? m[3] ?? m[4]
        return found
    }
    function hex(key, fallback) { return "#" + (palette[key] ?? fallback) }

    FileView {
        path: root.home + "/.config/themes/current-colors"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const found = root.parse(text())
            if (found.bg && found.fg) root.current = found
        }
    }
}
