// Panel de ajustes: volumen, brillo, conexiones, energía y estado del equipo
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Widgets

FocusScope {
    id: root
    required property var host      // la barra que lo abrió
    focus: true
    Keys.onEscapePressed: Panels.close()
    implicitWidth: 404
    implicitHeight: column.implicitHeight + 38

    function leave(...command) { Panels.close(); host.run(...command) }
    function tui(name, command) { leave(Theme.scripts + "/tui-toggle.sh", name, command) }

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.sink, root.source] }

    // Brillo del monitor donde se abrió: el del portátil por el sistema; el externo por DDC, que es lento
    readonly property bool laptop: host.modelData.name.startsWith("eDP")
    property real brightness: -1                 // -1: no se sabe
    property real wanted: -1
    function setBrightness(to) { brightness = wanted = Math.max(0.01, to); if (!apply.running) sendBrightness() }
    function sendBrightness() {
        const percent = Math.round(wanted * 100)
        wanted = -1
        apply.command = laptop ? ["brightnessctl", "-q", "-c", "backlight", "set", percent + "%"] : ["ddcutil", "setvcp", "10", String(percent)]
        apply.running = true
    }
    Process { id: apply; onExited: if (root.wanted >= 0) root.sendBrightness() }   // solo el último valor pedido
    Process {
        running: true
        command: root.laptop ? ["brightnessctl", "-m", "-c", "backlight"] : ["ddcutil", "--terse", "getvcp", "10"]
        stdout: StdioCollector {
            onStreamFinished: {   // «amdgpu_bl1,backlight,36044,55%,65535» o «VCP 10 C 50 100»
                const f = root.laptop ? text.trim().split(",") : text.trim().split(" ")
                const level = root.laptop ? Number(f[2]) / Number(f[4]) : Number(f[3]) / Number(f[4])
                if (level >= 0 && root.brightness < 0) root.brightness = level
            }
        }
    }

    // Luz nocturna: el servicio hyprsunset sigue el horario de hyprsunset.conf
    property bool night: false
    Process { id: nightState; running: true; command: ["systemctl", "--user", "is-active", "hyprsunset"]; stdout: StdioCollector { onStreamFinished: root.night = text.trim() === "active" } }
    Process { id: nightSwitch; onExited: nightState.running = true }

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wired: Networking.devices.values.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property string network: wifi?.networks.values.find(n => n.connected)?.name ?? ""
    readonly property var headset: Bluetooth.devices.values.filter(d => d.connected)

    component Line: Item { width: parent.width; height: 21; Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 1; color: Theme.faint } }

    Column {
        id: column
        x: 22; y: 16
        width: root.implicitWidth - 44

        Glide {
            readonly property var audio: root.sink?.audio ?? null
            enabled: audio !== null; off: audio?.muted ?? true
            icon: off ? "muted" : value < 0.5 ? "quiet" : "volume"
            value: audio?.volume ?? 0
            onMoved: to => { audio.muted = false; audio.volume = to }
            onIconClicked: audio.muted = !audio.muted
        }
        Glide {
            readonly property var audio: root.source?.audio ?? null
            enabled: audio !== null; off: audio?.muted ?? true
            icon: off ? "micOff" : "mic"
            value: audio?.volume ?? 0
            onMoved: to => { audio.muted = false; audio.volume = to }
            onIconClicked: audio.muted = !audio.muted
        }
        Glide { icon: "brightness"; enabled: root.brightness >= 0; value: Math.max(0, root.brightness); onMoved: to => root.setBrightness(to) }
        Line {}

        Toggle {
            icon: Networking.wifiEnabled ? "wifi" : "offline"; text: "Wi-Fi"; on: Networking.wifiEnabled
            detail: !on ? "Apagado" : root.network || (root.wired ? "Conectado por cable" : "Sin conexión")
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled; onRightClicked: root.tui("wifi", "nmtui")
        }
        Toggle {
            readonly property var adapter: Bluetooth.defaultAdapter
            icon: root.headset.length ? "bluetoothOn" : on ? "bluetooth" : "bluetoothOff"; text: "Bluetooth"; on: adapter?.enabled ?? false
            detail: !adapter ? "No disponible" : !on ? "Apagado" : root.headset.map(d => d.batteryAvailable ? `${d.name} ${Math.round(d.battery * 100)} %` : d.name).join(", ") || "Sin dispositivos"
            onClicked: if (adapter) adapter.enabled = !adapter.enabled; onRightClicked: root.tui("bluetooth", "bluetui")
        }
        Toggle { icon: Notices.silent ? "silent" : "bell"; text: "No molestar"; on: Notices.silent; detail: on ? "Solo avisos urgentes" : "Apagado"; onClicked: Notices.silent = !Notices.silent }
        Toggle { icon: "moon"; text: "Luz nocturna"; on: root.night; detail: on ? "De 20:00 a 7:00" : "Apagada"; onClicked: { nightSwitch.command = ["systemctl", "--user", on ? "stop" : "start", "hyprsunset"]; nightSwitch.running = true } }
        Toggle { icon: "cup"; text: "Mantener pantalla encendida"; on: SystemInfo.awake; detail: on ? "Sí" : "No"; onClicked: SystemInfo.awake = !SystemInfo.awake }

        Item { width: 1; height: 6 }
        // Modo de energía
        Rectangle {
            readonly property var modes: PowerProfiles.hasPerformanceProfile ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance] : [PowerProfile.PowerSaver, PowerProfile.Balanced]
            id: energy
            width: parent.width; height: 38; radius: 13
            color: Theme.faint
            Rectangle {
                x: 3 + Math.max(0, energy.modes.indexOf(PowerProfiles.profile)) * width; y: 3
                width: (energy.width - 6) / energy.modes.length; height: 32; radius: 10
                color: Theme.bg
                Behavior on x { NumberAnimation { duration: 450; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
            }
            Row {
                x: 3; height: parent.height
                Repeater {
                    model: energy.modes
                    Label {
                        required property int modelData
                        width: (energy.width - 6) / energy.modes.length; height: parent.height
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData === PowerProfile.PowerSaver ? "Ahorro" : modelData === PowerProfile.Balanced ? "Equilibrado" : "Rendimiento"
                        color: PowerProfiles.profile === modelData ? Theme.fg : Theme.dim
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: PowerProfiles.profile = modelData }
                    }
                }
            }
        }
        Line {}

        Row {
            width: parent.width; spacing: 18
            Graph { width: (parent.width - 36) / 3; value: SystemInfo.cpu + " %"; label: "CPU"; note: SystemInfo.temperature ? SystemInfo.temperature + "°" : ""; history: SystemInfo.cpuHistory; onClicked: root.tui("monitor", "btop") }
            Graph { width: (parent.width - 36) / 3; value: SystemInfo.memory + " %"; label: "RAM"; note: SystemInfo.memoryText; history: SystemInfo.memoryHistory; onClicked: root.tui("monitor", "btop") }
            Graph {
                readonly property bool big: SystemInfo.network >= 1000000
                width: (parent.width - 36) / 3; label: "Red"; note: big ? "MB/s" : "KB/s"
                value: big ? (SystemInfo.network / 1000000).toFixed(1) : Math.round(SystemInfo.network / 1000)
                history: SystemInfo.networkHistory; peak: Math.max(500000, ...SystemInfo.networkHistory); onClicked: root.tui("monitor", "btop")
            }
        }
        Line {}

        // Apps en segundo plano
        Row {
            visible: SystemTray.items.values.length > 0
            height: visible ? 38 : 0
            spacing: 4
            Repeater {
                model: SystemTray.items
                Item {
                    id: tray
                    required property SystemTrayItem modelData
                    width: 34; height: 34
                    Rectangle { anchors.fill: parent; radius: 12; color: Theme.faint; visible: over.containsMouse }
                    IconImage { anchors.centerIn: parent; implicitSize: 19; source: tray.modelData.icon }
                    MouseArea {
                        id: over
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: event => {
                            const at = tray.mapToItem(null, 0, tray.height)
                            if (event.button === Qt.LeftButton && !tray.modelData.onlyMenu) { tray.modelData.activate(); Panels.close() }
                            else if (tray.modelData.hasMenu) tray.modelData.display(root.host, at.x, at.y)
                        }
                    }
                }
            }
        }
        Item {
            width: parent.width; height: 34
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: (parent.width - 5 * 34) / 4
                IconButton { icon: "camera"; onClicked: root.leave(Theme.scripts + "/capture-menu.sh") }
                IconButton { icon: SystemInfo.recording ? "stop" : "record"; color: SystemInfo.recording ? Theme.red : Theme.fg; onClicked: root.leave(Theme.scripts + "/screenrecord.sh", "region") }
                IconButton { icon: "palette"; onClicked: root.leave(Theme.scripts + "/theme-menu.sh") }
                IconButton { icon: "lock"; onClicked: root.leave("loginctl", "lock-session") }
                IconButton { icon: "power"; onClicked: root.leave(Theme.scripts + "/power-menu.sh") }
            }
        }
    }
}
