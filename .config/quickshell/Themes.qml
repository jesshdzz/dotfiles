pragma Singleton
// Temas instalados (carpetas de ~/.config/themes) y cómo aplicarlos
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var list: []          // { id, name, colors, walls }, con «Del fondo» primero
    property string current: ""
    property string wallpaper: ""  // la imagen puesta
    property string last: ""
    property int fresh: 0          // cambia cuando hay miniaturas nuevas
    function thumb(file) { return "file://" + encodeURI(Theme.home + "/.cache/fondos/" + file.split("/").pop()).replace(/#/g, "%23") + ".jpg?" + fresh }

    function refresh() { reader.running = true }
    function preview(theme) { Theme.preview = theme.id === current ? null : theme.colors }
    function apply(theme, wall) {
        if (theme.id !== current || wall !== wallpaper) {
            setter.command = theme.id === current && theme.id !== "fondo" ? [Theme.scripts + "/theme-bg.sh", "set", wall]
                           : ["env", "THEME_QUIET=1", Theme.scripts + "/theme-set.sh", theme.id, wall]
            setter.running = true
        }
        Panels.close()
    }
    Connections { target: Panels; function onOpenChanged() { if (Panels.themes) root.refresh(); else if (!setter.running) Theme.preview = null } }
    Process { id: setter; onExited: { Theme.preview = null; root.refresh() } }

    Process {
        id: reader
        running: true
        // «Del fondo» se calcula con el fondo de pantalla de ahora; si falla, vale la última paleta guardada
        command: ["sh", "-c", `cd ~/.config/themes || exit
            for t in */; do t=\${t%/}; [ -L "$t" ] || [ ! -f "$t/colors" ] && continue
                echo "@@$t"; cat "$t/colors"
                [ "$t" = fondo ] && "$0" fondo "$(readlink -f current-background)" 2>/dev/null
                echo; echo "@walls"; find -L "$PWD/$t/backgrounds" -maxdepth 1 -type f -regextype egrep -iregex '.*\\.(png|jpe?g|webp)' -exec readlink -f {} + | sort
            done; echo "@@"; basename "$(readlink current)"; readlink -f current-background; true`, Theme.scripts + "/theme-colors.py"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text === root.last) return     // sin cambios: no se rehacen las tarjetas
                root.last = text
                const blocks = text.split(/^@@/m).slice(1);
                [root.current, root.wallpaper] = blocks.pop().trim().split("\n")
                root.list = blocks.map(b => {
                    const [head, files] = b.split("@walls"), colors = Theme.parse(head.slice(head.indexOf("\n"))), cover = "/" + colors.cover
                    const walls = files.split("\n").filter(Boolean).sort((a, b) => b.endsWith(cover) - a.endsWith(cover))   // el representativo, primero
                    return { id: head.split("\n")[0], name: colors.name, colors, walls }
                })
                    .sort((a, b) => (b.id === "fondo") - (a.id === "fondo") || a.name.localeCompare(b.name))
            }
        }
    }

    Process {   // miniaturas que falten o hayan cambiado
        command: ["sh", "-c", `mkdir -p ~/.cache/fondos; cd ~/Imágenes/Wallpapers || exit
            for f in *; do m=~/.cache/fondos/$f.jpg; [ "$m" -nt "$f" ] || printf '%s\\0' "$f"; done |
            xargs -0 -r -P 4 -I{} sh -c 'ffmpegthumbnailer -i "$1" -o "$2/$1.jpg" -s 720 -q 9 >/dev/null 2>&1; echo listo' _ {} ~/.cache/fondos`]
        running: root.list.length > 0
        stdout: StdioCollector { onStreamFinished: if (text) root.fresh++ }
    }
}
