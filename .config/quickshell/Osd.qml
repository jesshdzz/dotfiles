pragma Singleton
// Indicador breve de volumen, micrófono o brillo. Lo piden volume.sh y brightness.sh.
import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root
    property string kind: ""       // "", "volumen", "microfono" o "brillo"
    property string screen: ""
    property real level: 0         // solo para el brillo: el audio lo da PipeWire
    function show(what, value) {
        screen = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name
        level = value / 100
        kind = what
        hide.restart()
    }
    Timer { id: hide; interval: 1500; onTriggered: root.kind = "" }
}
