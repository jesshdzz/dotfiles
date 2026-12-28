// Lista de atajos (sale de keybinds.sh)
import QtQuick
import Quickshell.Io

ListPanel {
    id: root
    property var entries: []
    hint: "Buscar un atajo"
    empty: entries.length ? "Ningún atajo coincide" : ""
    implicitWidth: 640
    rowHeight: 38
    visibleRows: 13
    find: text => { const words = Apps.plain(text.trim()).split(/\s+/); return entries.filter(e => words.every(w => Apps.plain(e.name + " " + e.keys).includes(w))) }
    onChosen: Panels.close()
    Process {
        running: true
        command: [Theme.scripts + "/keybinds.sh", "lista"]
        stdout: StdioCollector { onStreamFinished: root.entries = text.split("\n").filter(Boolean).map(line => { const [keys, ...rest] = line.split(/ {2,}/); return { keys, name: rest.join("  ") } }) }
    }
}
