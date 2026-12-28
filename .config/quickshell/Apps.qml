pragma Singleton
// Lo que encuentra el buscador: aplicaciones (primero las que más se abren), ventanas abiertas, acciones y cuentas
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "calc.mjs" as Calc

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
    function iconFor(name) { return Quickshell.iconPath(DesktopEntries.heuristicLookup(name ?? "")?.icon ?? name ?? "", "application-x-executable") }
    function run(...command) { Panels.close(); Quickshell.execDetached(command) }

    readonly property var actions: [
        { name: Notices.silent ? "Desactivar «no molestar»" : "No molestar", icon: "silent", keys: "SUPER + CTRL + N", keywords: ["silencio", "notificaciones", "avisos"], run: () => { Notices.silent = !Notices.silent; Panels.close() } },
        { name: "Luz nocturna", icon: "moon", keywords: ["filtro", "azul", "noche"], run: () => run("sh", "-c", "systemctl --user is-active -q hyprsunset && systemctl --user stop hyprsunset || systemctl --user start hyprsunset") },
        { name: SystemInfo.awake ? "Dejar que la pantalla se apague" : "Mantener pantalla encendida", icon: "cup", keywords: ["cafeina", "suspender"], run: () => { SystemInfo.awake = !SystemInfo.awake; Panels.close() } },
        { name: "Capturar región", icon: "crop", keys: "SUPER + CTRL + C", keywords: ["pantalla", "screenshot"], run: () => run("sh", "-c", 'sleep 0.75; exec "$0" region', Theme.scripts + "/screenshot.sh") },
        { name: "Capturar o grabar", icon: "camera", keys: "SUPER + C", keywords: ["video", "pantalla", "color"], run: () => Panels.show("captura") },
        { name: "Temas", icon: "palette", keys: "SUPER + CTRL + SHIFT + ESPACIO", keywords: ["colores", "apariencia"], run: () => Panels.show("temas") },
        { name: "Fondos", icon: "image", keys: "SUPER + ALT + ESPACIO", keywords: ["wallpaper", "imagen"], run: () => Panels.show("fondos") },
        { name: "Mapa de workspaces", icon: "apps", keys: "SUPER + D", keywords: ["ventanas", "escritorios"], run: () => Panels.show("mapa") },
        { name: "Portapapeles", icon: "copy", keys: "SUPER + CTRL + V", keywords: ["copiar", "historial"], run: () => Panels.show("portapapeles") },
        { name: "Atajos", icon: "search", keys: "SUPER + K", keywords: ["teclado", "ayuda"], run: () => Panels.show("atajos") },
        { name: "Ajustes rápidos", icon: "volume", keys: "SUPER + A", keywords: ["volumen", "brillo", "wifi", "bluetooth", "energia"], run: () => Panels.show("ajustes") },
        { name: "Bloquear", icon: "lock", keys: "SUPER + CTRL + L", keywords: ["pantalla"], run: () => run("loginctl", "lock-session") },
        { name: "Apagar, reiniciar o salir", icon: "power", keys: "SUPER + ESC", keywords: ["sesion", "suspender"], run: () => Panels.show("sesion") }
    ]
    function search(text) {
        const query = plain(text.trim()), uses = app => used[app.id] ?? 0
        const found = DesktopEntries.applications.values.filter(app => !app.noDisplay)
            .map(app => ({ kind: 0, uses: uses(app), points: query ? score(app, query) : 1, name: app.name, detail: app.comment || app.genericName, image: Quickshell.iconPath(app.icon, "application-x-executable"), run: () => launch(app) }))
        if (query.length > 1) {
            for (const w of Hyprland.toplevels.values) if (w.workspace)
                found.push({ kind: 1, points: score({ name: w.title, keywords: [w.lastIpcObject?.class] }, query), name: w.title, detail: w.workspace.id > 0 ? "Abierta en el workspace " + w.workspace.id : "Abierta en el scratchpad",
                             image: iconFor(w.lastIpcObject?.class), run: () => { Panels.close(); Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${w.address}" })`) } })
            for (const action of actions) found.push(Object.assign({ kind: 2, points: score(action, query) }, action))
        }
        const rows = found.filter(r => r.points > 0).sort((a, b) => b.points - a.points || a.kind - b.kind || b.uses - a.uses || a.name.localeCompare(b.name))
        const result = Calc.calc(text)
        if (result) rows.unshift({ name: "= " + result, detail: "Enter copia el resultado", icon: "calculate", run: () => run("wl-copy", "--", result) })
        return rows
    }
    function launch(app) {
        used = Object.assign({}, used, { [app.id]: (used[app.id] ?? 0) + 1 })
        store.setText(JSON.stringify(used))
        Quickshell.execDetached({ command: app.runInTerminal ? ["alacritty", "-e", ...app.command] : app.command, workingDirectory: app.workingDirectory || Theme.home })
        Panels.close()
    }
}
