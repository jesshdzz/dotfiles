pragma Singleton
// Temas instalados (carpetas de ~/.config/themes) y cómo aplicarlos
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var list: []          // { id, name, colors }, con «Del fondo» primero
    property string current: ""

    function refresh() { reader.running = true }
    function preview(theme) { Theme.preview = theme.id === current ? null : theme.colors }
    function apply(theme) {
        if (theme.id !== current) {
            setter.command = ["env", "THEME_QUIET=1", Theme.scripts + "/theme-set.sh", theme.id]
            setter.running = true
        }
        Panels.close()
    }
    Connections { target: Panels; function onOpenChanged() { if (Panels.open === "temas") root.refresh(); else if (!setter.running) Theme.preview = null } }
    Process { id: setter; onExited: { Theme.preview = null; root.refresh() } }

    Process {
        id: reader
        running: true
        // «Del fondo» se calcula con el fondo de pantalla de ahora; si falla, vale la última paleta guardada
        command: ["sh", "-c", `cd ~/.config/themes || exit
            for t in */; do t=\${t%/}; [ -L "$t" ] || [ ! -f "$t/colors" ] && continue
                echo "@@$t"; cat "$t/colors"
                [ "$t" = fondo ] && "$0" fondo "$(readlink -f current-background)" 2>/dev/null
            done; echo "@@"; basename "$(readlink current)"; true`, Theme.scripts + "/theme-colors.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                const blocks = text.split(/^@@/m).slice(1)
                root.current = blocks.pop().trim()
                root.list = blocks.map(b => { const colors = Theme.parse(b.slice(b.indexOf("\n"))); return { id: b.split("\n")[0], name: colors.name, colors } })
                    .sort((a, b) => (b.id === "fondo") - (a.id === "fondo") || a.name.localeCompare(b.name))
            }
        }
    }
}
