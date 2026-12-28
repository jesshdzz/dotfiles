pragma Singleton
// Datos del sistema que comparten las barras de todos los monitores
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    // Música: la que suena o, si no, la que está en pausa
    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values.find(p => p.trackTitle) ?? null
    readonly property bool playing: player?.isPlaying ?? false
    property var wave: new Array(14).fill(0)   // de 0 a 1
    readonly property var bars: [0, 3, 6, 9, 11].map(i => (wave[i] + wave[i + 1] + wave[i + 2]) / 3)
    Process {
        running: root.playing
        command: ["cava", "-p", Theme.home + "/.config/cava/waybar.conf"]
        stdout: SplitParser {
            onRead: line => { const v = line.split(";").slice(0, 14).map(n => Number(n) / 7 || 0); if (v.length === 14) root.wave = v }
        }
        onRunningChanged: if (!running) root.wave = new Array(14).fill(0)
    }

    // Procesador, memoria y red, con su historia para las gráficas
    readonly property int samples: 40
    function push(history, value) { return [...history.slice(1 - samples), value] }
    property int cpu: 0
    property var cpuHistory: []
    property int temperature: 0
    property int memory: 0
    property string memoryText: ""
    property var memoryHistory: []
    property real network: 0                     // bytes por segundo, bajada y subida
    property var networkHistory: []
    property var lastBytes: [0, 0]
    property var before: [0, 0]
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
            const total = v.reduce((a, b) => a + b, 0), idle = v[3] + v[4]
            const [t, i] = root.before
            if (t && total > t) root.cpu = Math.round(100 * (1 - (idle - i) / (total - t)))
            root.before = [total, idle]
            root.cpuHistory = root.push(root.cpuHistory, root.cpu)
        }
    }
    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const kb = key => Number(new RegExp(`^${key}:\\s+(\\d+)`, "m").exec(text())?.[1] ?? 0)
            const total = kb("MemTotal"), used = total - kb("MemAvailable")
            root.memory = Math.round(100 * used / total)
            root.memoryText = `${(used / 1048576).toFixed(1)} de ${Math.round(total / 1048576)} GiB`
            root.memoryHistory = root.push(root.memoryHistory, root.memory)
        }
    }
    FileView {
        id: netdev
        path: "/proc/net/dev"
        onLoaded: {   // sin contar las redes internas (docker, máquinas virtuales)
            const bytes = text().split("\n").slice(2).map(l => l.trim().split(/[:\s]+/)).filter(f => /^(en|eth|wl|usb|tun|wg|ppp)/.test(f[0])).reduce((sum, f) => sum + Number(f[1]) + Number(f[9]), 0)
            const now = Date.now(), [old, at] = root.lastBytes
            if (at) { root.network = Math.max(0, (bytes - old) / ((now - at) / 1000)); root.networkHistory = root.push(root.networkHistory, root.network) }
            root.lastBytes = [bytes, now]
        }
    }
    Process {   // el número de hwmon cambia entre arranques
        running: true
        command: ["sh", "-c", "ls /sys/devices/pci0000:00/0000:00:18.3/hwmon/*/temp1_input"]
        stdout: StdioCollector { onStreamFinished: thermal.path = text.trim() }
    }
    FileView { id: thermal; onLoaded: root.temperature = Math.round(Number(text()) / 1000) }
    Timer {
        interval: 3000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: { stat.reload(); meminfo.reload(); netdev.reload(); if (thermal.path) thermal.reload() }
    }

    // Grabación de pantalla: screenrecord.sh avisa al empezar y al terminar; solo mientras graba se consulta cada segundo
    property string recording: ""
    function checkRecording() { record.running = true }
    Process {
        id: record
        running: true
        command: [Theme.scripts + "/screenrecord.sh", "status"]
        stdout: StdioCollector { onStreamFinished: root.recording = (/\d+:\d+/.exec(text) ?? [""])[0] }
    }
    Timer { interval: 1000; running: root.recording !== ""; repeat: true; onTriggered: record.running = true }

    property bool awake: false   // mantener la pantalla encendida
}
