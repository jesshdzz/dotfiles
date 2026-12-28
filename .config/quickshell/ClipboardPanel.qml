// Historial del portapapeles: elegir una entrada la vuelve a copiar
import QtQuick
import Quickshell
import Quickshell.Io

ListPanel {
    id: root
    property var entries: []
    property bool read: false
    hint: "Buscar en el portapapeles"
    empty: !read ? "" : entries.length ? "Nada coincide" : "Todavía no has copiado nada"
    rowHeight: 42
    visibleRows: 10
    find: text => { const words = Apps.plain(text.trim()); return entries.filter(e => Apps.plain(e.name).includes(words)) }
    onChosen: row => {
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", row.id])
        Panels.close()
    }
    Process {
        running: true
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.entries = text.split("\n").filter(Boolean).map(line => {
                    const tab = line.indexOf("\t"), image = line.match(/\[\[ binary data (.+) (\w+) (\d+x\d+) \]\]/)
                    return { id: line.slice(0, tab), name: image ? `Imagen ${image[2].toUpperCase()} de ${image[3]}` : line.slice(tab + 1).trim() }
                })
                root.read = true
            }
        }
    }
}
