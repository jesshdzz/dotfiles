pragma Singleton
// Qué panel está abierto y en qué monitor. Solo uno a la vez.
import Quickshell
import Quickshell.Hyprland

Singleton {
    property string open: ""      // "avisos", "ajustes" o "temas"
    property string screen: ""

    function toggle(name, onScreen) {
        const target = onScreen ?? Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name
        if (open === name && screen === target) return close()
        screen = target
        open = name
    }
    function close() { open = "" }
}
