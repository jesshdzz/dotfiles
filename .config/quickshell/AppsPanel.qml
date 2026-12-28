// Lanzador de aplicaciones
import Quickshell

ListPanel {
    hint: "Buscar aplicaciones"
    empty: "Ninguna aplicación se llama así"
    find: text => Apps.search(text).map(app => ({ app, name: app.name, detail: app.comment || app.genericName, image: Quickshell.iconPath(app.icon, "application-x-executable") }))
    onChosen: row => Apps.launch(row.app)
}
