pragma Singleton
// Aplicaciones instaladas, ordenadas por lo que más se abre
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var used: ({})          // veces que se ha abierto cada una

    FileView {
        id: store
        path: Quickshell.stateDir + "/apps.json"
        blockLoading: true
        printErrors: false           // la primera vez todavía no existe
        onLoaded: { try { root.used = JSON.parse(text()) } catch (error) { root.used = {} } }
    }

    function plain(text) { return (text ?? "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "") }
    function score(app, query) {     // 0: no coincide
        const name = plain(app.name)
        if (name.startsWith(query)) return 100
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(query))) return 80
        if (name.includes(query)) return 60
        if ([app.genericName, ...(app.keywords ?? [])].some(t => plain(t).split(/\s+/).some(w => w.startsWith(query)))) return 40
        let i = 0
        for (const letter of name) if (letter === query[i]) i++
        return i === query.length && query.length > 2 ? 20 : 0   // letras sueltas en orden: «vsc»
    }
    function search(text) {
        const query = plain(text.trim()), uses = app => used[app.id] ?? 0
        return DesktopEntries.applications.values.filter(app => !app.noDisplay)
            .map(app => ({ app, points: query ? score(app, query) : 1 })).filter(r => r.points > 0)
            .sort((a, b) => b.points - a.points || uses(b.app) - uses(a.app) || a.app.name.localeCompare(b.app.name))
            .map(r => r.app)
    }
    function launch(app) {
        used = Object.assign({}, used, { [app.id]: (used[app.id] ?? 0) + 1 })
        store.setText(JSON.stringify(used))
        Quickshell.execDetached({ command: app.runInTerminal ? ["alacritty", "-e", ...app.command] : app.command, workingDirectory: app.workingDirectory || Theme.home })
        Panels.close()
    }
}
