//@ pragma UseQApplication
// Barra de pastillas. La inicia quickshell.service; barra.sh cambia entre esta y Waybar.
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    property bool shown: true
    Component.onCompleted: Themes.refresh()   // temas y miniaturas, listos antes de abrir el panel

    Variants {
        model: Quickshell.screens
        Bar { shown: root.shown }
    }

    // Desde los atajos y scripts: qs ipc call barra <función>
    IpcHandler {
        target: "barra"
        function alternar(): void { root.shown = !root.shown }
        function grabando(): void { SystemInfo.checkRecording() }
        function panel(nombre: string): void { Panels.toggle(nombre) }
        function volumen(orden: string): void { Osd.volume(orden) }
        function brillo(orden: string): void { Osd.brightness(orden) }
        function silencio(): void { Notices.silent = !Notices.silent }
    }
}
