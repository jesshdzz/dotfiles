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
    property var bars: [0, 0, 0, 0, 0]
    Process {
        running: root.playing
        command: ["cava", "-p", Theme.home + "/.config/cava/waybar.conf"]
        stdout: SplitParser {
            onRead: line => {   // 14 barras de 0 a 7; aquí se muestran 5
                const v = line.split(";").map(Number)
                root.bars = [0, 3, 6, 9, 11].map(i => (v[i] + v[i + 1] + v[i + 2]) / 21 || 0)
            }
        }
        onRunningChanged: if (!running) root.bars = [0, 0, 0, 0, 0]
    }

    // Procesador
    property int cpu: 0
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
        }
    }
    Timer { interval: 3000; running: true; repeat: true; triggeredOnStart: true; onTriggered: stat.reload() }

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

    // Avisos (swaync)
    property int unread: 0
    property bool silent: false
    Process {
        id: notices
        running: true
        command: ["swaync-client", "-swb"]
        stdout: SplitParser {
            onRead: line => { const n = JSON.parse(line); root.unread = Number(n.text) || 0; root.silent = n.alt.startsWith("dnd") }
        }
        onExited: retry.start()
    }
    Timer { id: retry; interval: 5000; onTriggered: notices.running = true }

    property bool awake: false   // mantener la pantalla encendida
}
