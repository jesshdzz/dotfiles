pragma Singleton
// Clima de wttr.in. Sin conexión conserva el último dato; si nunca lo tuvo, la barra no muestra nada.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property string city: "Oaxaca"
    property string temp: ""
    property string sky: ""
    property string icon: "sun"
    property string details: ""

    function iconFor(code, night) {
        if (code === 113) return night ? "moon" : "sun"
        if (code === 116 && !night) return "partly"
        if ([116, 119, 122].includes(code)) return "cloud"
        if ([143, 248, 260].includes(code)) return "fog"
        if ([200, 386, 389, 392, 395].includes(code)) return "storm"
        if ([176, 263, 266, 281, 284, 293, 296, 299, 302, 305, 308, 311, 314, 353, 356, 359].includes(code)) return "rain"
        return "snow"
    }

    Process {
        id: fetch
        running: true
        command: ["curl", "-sf", "--max-time", "15", `https://wttr.in/${encodeURIComponent(root.city)}?format=j1&lang=es`]
        stdout: StdioCollector {
            onStreamFinished: {
                let now
                try { now = JSON.parse(text).current_condition[0] } catch (error) { return }
                const hour = new Date().getHours()
                root.temp = now.temp_C + "°"
                root.sky = now.lang_es?.[0]?.value ?? now.weatherDesc[0].value
                root.icon = root.iconFor(Number(now.weatherCode), hour < 6 || hour >= 19)
                root.details = `Humedad ${now.humidity} %, viento ${now.windspeedKmph} km/h`
            }
        }
        onExited: code => again.interval = code === 0 ? 900000 : 60000
    }
    Timer { id: again; interval: 900000; running: true; repeat: true; onTriggered: fetch.running = true }
}
