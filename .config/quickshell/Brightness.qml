pragma Singleton
// Brillo de cada monitor: el del portátil por el sistema y el externo por DDC, que tarda.
// El valor cambia aquí al instante; al monitor solo se le manda el último pedido.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    component Light: Scope {
        id: light
        property bool laptop: false
        property real level: -1          // de 0 a 1; -1: no se sabe
        property real wanted: -1
        readonly property real stride: laptop ? 0.05 : 0.1
        function refresh() { reader.running = true }
        function set(to) { level = wanted = Math.max(0.01, Math.min(1, to)); if (!apply.running) send() }
        function send() {
            const percent = Math.round(wanted * 100)
            wanted = -1
            apply.command = laptop ? ["brightnessctl", "-q", "-c", "backlight", "set", percent + "%"] : ["ddcutil", "--noverify", "setvcp", "10", String(percent)]
            apply.running = true
        }
        function step(up) {              // al siguiente múltiplo del paso
            if (level < 0) {
                refresh()
                Quickshell.execDetached(["notify-send", "Brillo del monitor", "No responde. Si es externo, revisa que DDC/CI esté activado en su menú."])
                return false
            }
            const at = level / stride
            set((up ? Math.floor(at + 0.01) + 1 : Math.ceil(at - 0.01) - 1) * stride)
            return true
        }
        Process { id: apply; onExited: if (light.wanted >= 0) light.send() }
        Process {
            id: reader
            running: true
            command: light.laptop ? ["brightnessctl", "-m", "-c", "backlight"] : ["ddcutil", "--terse", "getvcp", "10"]
            stdout: StdioCollector {
                onStreamFinished: {   // «amdgpu_bl1,backlight,36044,55%,65535» o «VCP 10 C 50 100»
                    const f = light.laptop ? text.trim().split(",") : text.trim().split(" ")
                    const level = light.laptop ? Number(f[2]) / Number(f[4]) : Number(f[3]) / Number(f[4])
                    if (level >= 0 && light.wanted < 0 && !apply.running) light.level = level
                }
            }
        }
    }
    readonly property Light internal: Light { laptop: true }
    readonly property Light external: Light {}
    function of(screen) { return screen.startsWith("eDP") ? internal : external }
}
