pragma Singleton
// Qué panel está abierto y en qué monitor. Solo uno a la vez.
import Quickshell
import Quickshell.Hyprland

Singleton {
    property string open: ""      // el nombre de uno de los paneles de Bar.qml
    property string screen: ""
    readonly property bool themes: open === "temas" || open === "fondos"   // el mismo panel: «fondos» empieza en la fila de abajo

    function toggle(name, onScreen) {
        const target = onScreen ?? Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name
        if (open === name && screen === target) return close()
        screen = target
        open = name
    }
    // Al abrirse un panel bajo el ratón llegan movimientos falsos: solo cuenta si de verdad cambió de sitio
    property var mouse: null
    onOpenChanged: mouse = null
    function moved(item, event) {
        const p = item.mapToItem(null, event.x, event.y), real = mouse !== null && Math.hypot(p.x - mouse.x, p.y - mouse.y) > 2
        if (mouse === null || real) mouse = p
        return real
    }
    function show(name) { open = name }          // cambia de panel en el mismo monitor
    function close() { open = "" }
}
