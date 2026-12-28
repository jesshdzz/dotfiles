// La barra de un monitor: tres pastillas y la etiqueta que explica cada icono
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: bar
    required property ShellScreen modelData
    property bool shown: true
    property bool drawer: false          // bandeja y pantalla encendida, tras la flecha
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int top: 10

    screen: modelData
    visible: shown
    anchors { top: true; left: true; right: true }
    implicitHeight: 100                  // sobra espacio abajo para las etiquetas; los clics ahí pasan de largo
    exclusiveZone: top + 36
    color: "transparent"
    WlrLayershell.namespace: "barra"
    mask: Region { item: left; Region { item: center } Region { item: right } }

    function run(...command) { Quickshell.execDetached(command) }
    function script(name, ...args) { run(Theme.scripts + "/" + name, ...args) }
    function tui(name, command) { script("tui-toggle.sh", name, command) }

    // Ventana con el foco en este monitor; si el foco está en el otro, la última que lo tuvo aquí
    readonly property var windows: monitor?.activeWorkspace?.toplevels.values ?? []
    readonly property HyprlandToplevel active: Hyprland.activeToplevel
    property HyprlandToplevel window: null
    readonly property string title: !window ? "Escritorio" : window.title.replace(/^[\u2190-\u2bff\s]+/, "") || window.title   // sin el símbolo que anteponen algunas apps
    onWindowsChanged: pickWindow()
    onActiveChanged: pickWindow()
    function pickWindow() {
        const recent = w => w.lastIpcObject?.focusHistoryID ?? 99
        if (windows.includes(active)) window = active
        else if (!windows.includes(window)) window = [...windows].sort((a, b) => recent(a) - recent(b))[0] ?? null
    }
    Component.onCompleted: Hyprland.refreshToplevels()

    SystemClock { id: clock; precision: SystemClock.Minutes }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    IdleInhibitor { window: bar; enabled: SystemInfo.awake }

    // ── Izquierda ─────────────────────────────────────────────
    Pill {
        id: left
        x: 12; y: bar.top
        spacing: 12

        BarButton {
            icon: "arch"; tip: "Aplicaciones, clic derecho: temas"; keys: "SUPER + ESPACIO"
            onClicked: bar.run("fuzzel"); onRightClicked: bar.script("theme-menu.sh"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        Row {
            height: parent.height
            Repeater {
                // Los mismos de hyprland.lua: 1 en el portátil y del 2 al 10 en el externo. Sin externo, los que existan.
                model: bar.screen.name === "HDMI-A-1" ? [2, 3, 4, 5, 6, 7, 8, 9, 10]
                     : Quickshell.screens.length > 1 ? [1]
                     : [...new Set([1, 2, 3, 4, 5, ...Hyprland.workspaces.values.map(w => w.id).filter(i => i > 0)])].sort((a, b) => a - b)
                Item {
                    id: ws
                    required property int modelData
                    readonly property bool current: bar.monitor?.activeWorkspace?.id === modelData
                    readonly property HyprlandWorkspace workspace: Hyprland.workspaces.values.find(w => w.id === modelData) ?? null
                    property string tip: "Workspace " + modelData
                    property string keys: "SUPER + " + modelData % 10
                    height: parent.height
                    width: mark.width + 8
                    Rectangle {
                        id: mark
                        anchors.centerIn: parent
                        height: 7; radius: 4
                        width: ws.current ? 24 : 7
                        color: ws.current ? Theme.pop : Theme.fg
                        opacity: ws.current ? 1 : ws.workspace?.toplevels.values.length ? 0.8 : 0.32
                        Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
                        Behavior on opacity { NumberAnimation { duration: 250 } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onContainsMouseChanged: tooltip.hover(ws, containsMouse)
                        onClicked: Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = ${ws.modelData} })` : `workspace ${ws.modelData}`)
                    }
                }
            }
        }
        Label { height: parent.height; text: bar.title; elide: Text.ElideRight; width: Math.min(implicitWidth, 300) }
    }

    // ── Centro ────────────────────────────────────────────────
    Pill {
        id: center
        anchors.horizontalCenter: parent.horizontalCenter
        y: bar.top
        spacing: 4

        BarButton {   // música: solo si hay algo sonando o en pausa
            id: music
            visible: SystemInfo.player !== null
            path: SystemInfo.playing ? "" : paths.play
            readonly property var paths: ({ play: "M8 5.500v13l10.500-6.500z" })
            implicitWidth: 30
            tip: SystemInfo.player ? [SystemInfo.player.trackTitle, SystemInfo.player.trackArtist].filter(Boolean).join(" · ") : ""
            onClicked: SystemInfo.player.togglePlaying(); onScrolled: up => up ? SystemInfo.player.next() : SystemInfo.player.previous(); onHovered: (b, inside) => tooltip.hover(b, inside)
            Row {
                anchors.centerIn: parent
                visible: SystemInfo.playing
                spacing: 2.5
                Repeater {
                    model: 5
                    Rectangle {
                        required property int index
                        anchors.verticalCenter: parent.verticalCenter
                        width: 2.5; radius: 1.25
                        height: 3 + 13 * SystemInfo.bars[index]
                        color: Theme.pop
                        Behavior on height { NumberAnimation { duration: 70 } }
                    }
                }
            }
        }
        BarButton {
            text: Qt.locale("es_MX").toString(clock.date, "dddd d 'de' MMMM")
            tip: "Calendario"; onHovered: (b, inside) => tooltip.hover(b, inside); onClicked: bar.calendar()
        }
        Item {
            height: parent.height
            width: time.implicitWidth + 12
            Label {
                id: time
                anchors.centerIn: parent
                text: Qt.formatDateTime(clock.date, "HH:mm")
                font.family: Theme.dots ? "Doto" : Theme.font
                font.pixelSize: Theme.dots ? 19 : 14
                font.weight: Theme.dots ? Font.Black : Font.Medium
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: bar.calendar() }
        }
        BarButton {
            visible: Weather.temp !== ""
            icon: Weather.icon; text: Weather.temp
            tip: `${Weather.sky} en ${Weather.city}. ${Weather.details}`
            onHovered: (b, inside) => tooltip.hover(b, inside); onClicked: bar.run("xdg-open", "https://wttr.in/" + Weather.city)
        }
    }
    function calendar() { run("sh", "-c", "busctl --user call local.waybar.Calendar /local/waybar/Calendar org.freedesktop.Application Activate 'a{sv}' 0 || ~/.config/waybar/scripts/calendar.py") }

    // ── Derecha ───────────────────────────────────────────────
    Pill {
        id: right
        anchors { right: parent.right; rightMargin: 12 }
        y: bar.top
        padding: 9
        spacing: 1

        BarButton {
            visible: SystemInfo.recording !== ""
            text: SystemInfo.recording; path: "M7 12a5 5 0 1 0 10 0a5 5 0 1 0-10 0"; color: Theme.red
            tip: "Grabando, clic para detener"; keys: "SUPER + ALT + C"
            onClicked: bar.script("screenrecord.sh"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            icon: "left"; rotation: bar.drawer ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
            tip: bar.drawer ? "Ocultar" : "Bandeja y pantalla encendida"
            onClicked: bar.drawer = !bar.drawer; onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        Row {
            visible: bar.drawer
            height: parent.height
            spacing: 1
            Repeater {
                model: SystemTray.items
                Item {
                    id: tray
                    required property SystemTrayItem modelData
                    property string tip: modelData.tooltipTitle || modelData.title || modelData.id
                    property string keys
                    height: parent.height; width: 29
                    IconImage { anchors.centerIn: parent; implicitSize: 16; source: tray.modelData.icon }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onContainsMouseChanged: tooltip.hover(tray, containsMouse)
                        onClicked: event => {
                            const item = tray.modelData
                            if (event.button === Qt.LeftButton && !item.onlyMenu) item.activate()
                            else if (item.hasMenu) item.display(bar, tray.mapToItem(null, 0, 0).x, bar.top + 42)
                        }
                    }
                }
            }
            BarButton {
                icon: "cup"; color: SystemInfo.awake ? Theme.pop : Theme.fg
                tip: SystemInfo.awake ? "La pantalla no se apagará" : "Mantener la pantalla encendida"
                onClicked: SystemInfo.awake = !SystemInfo.awake; onHovered: (b, inside) => tooltip.hover(b, inside)
            }
        }
        BarButton {
            icon: "cpu"; text: SystemInfo.cpu + " %"
            tip: "Procesador, abre btop"; keys: "SUPER + SHIFT + T"
            onClicked: bar.tui("monitor", "btop"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            icon: "camera"; tip: "Capturar o grabar, clic derecho: región"; keys: "SUPER + C"
            onClicked: bar.script("capture-menu.sh"); onRightClicked: bar.script("screenshot.sh", "region"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            readonly property int profile: PowerProfiles.profile
            icon: profile === PowerProfile.Performance ? "performance" : profile === PowerProfile.PowerSaver ? "saver" : "balanced"
            tip: "Energía: " + (profile === PowerProfile.Performance ? "rendimiento" : profile === PowerProfile.PowerSaver ? "ahorro" : "equilibrada") + ", clic para cambiar"
            onClicked: PowerProfiles.profile = profile === PowerProfile.PowerSaver ? PowerProfile.Balanced
                     : profile === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile ? PowerProfile.Performance : PowerProfile.PowerSaver
            onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            icon: "sun"; tip: "Brillo, con la rueda"; keys: "teclas de brillo"
            onScrolled: up => bar.script("brightness.sh", up ? "raise" : "lower"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            readonly property PwNodeAudio audio: Pipewire.defaultAudioSink?.audio ?? null
            icon: !audio || audio.muted ? "muted" : audio.volume < 0.5 ? "quiet" : "volume"
            tip: !audio ? "Sin salida de audio" : (audio.muted ? "Silenciado" : `Volumen ${Math.round(audio.volume * 100)} %`) + ", clic: mezclador"; keys: "SUPER + CTRL + A"
            onClicked: bar.tui("audio", "wiremix"); onRightClicked: bar.run("swayosd-client", "--output-volume", "mute-toggle")
            onScrolled: up => bar.run("swayosd-client", "--output-volume", up ? "raise" : "lower"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
            readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi && d.connected)?.networks.values.find(n => n.connected) ?? null
            icon: wired ? "wired" : !wifi ? "offline" : wifi.signalStrength > 0.6 ? "wifi" : wifi.signalStrength > 0.3 ? "wifi2" : "wifi1"
            tip: wired ? "Red por cable" : wifi ? `Wi-Fi: ${wifi.name}, ${Math.round(wifi.signalStrength * 100)} %` : "Sin conexión"
            keys: "SUPER + CTRL + W"; onClicked: bar.tui("wifi", "nmtui"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            readonly property var on: Bluetooth.devices.values.filter(d => d.connected)
            readonly property bool powered: Bluetooth.defaultAdapter?.enabled ?? false
            icon: "bluetooth"; color: on.length ? Theme.pop : powered ? Theme.fg : Theme.dim
            opacity: powered ? 1 : 0.6
            tip: on.length ? on.map(d => d.batteryAvailable ? `${d.name} ${Math.round(d.battery * 100)} %` : d.name).join(", ") : powered ? "Bluetooth sin dispositivos" : "Bluetooth apagado"
            keys: "SUPER + CTRL + B"; onClicked: bar.tui("bluetooth", "bluetui"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            icon: SystemInfo.silent ? "silent" : "bell"; dot: SystemInfo.unread > 0 && !SystemInfo.silent
            tip: (SystemInfo.unread ? SystemInfo.unread + (SystemInfo.unread === 1 ? " aviso" : " avisos") : "Sin avisos") + ", clic derecho: no molestar"; keys: "SUPER + N"
            onClicked: bar.run("swaync-client", "-t", "-sw"); onRightClicked: bar.run("swaync-client", "-d", "-sw"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            readonly property UPowerDevice device: UPower.displayDevice
            readonly property int level: Math.round(device.percentage * 100)
            readonly property real remaining: device.timeToEmpty || device.timeToFull
            visible: device.isLaptopBattery
            path: outline + (UPower.onBattery ? [5.5, 8.5, 11.5, 14.5].slice(0, Math.max(1, Math.ceil(level / 25))).map(x => `M${x} 10.500v3`).join("")
                                              : "M11.500 9.500l-2.500 3h3l-2.500 3")
            readonly property string outline: "M5 7.500h11.500a2.500 2.500 0 0 1 2.500 2.500v4a2.500 2.500 0 0 1-2.500 2.500H5a2.500 2.500 0 0 1-2.500-2.500v-4A2.500 2.500 0 0 1 5 7.500zM21.500 11v2"
            text: level; color: UPower.onBattery && level <= 20 ? Theme.red : Theme.fg
            tip: `Batería ${level} %` + (remaining ? `, ${Math.floor(remaining / 3600)} h ${Math.floor(remaining % 3600 / 60)} min ${UPower.onBattery ? "restantes" : "para llenarse"}` : "") + (device.changeRate ? `, ${device.changeRate.toFixed(1)} W` : "")
            onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            icon: "power"; tip: "Sesión, clic derecho: bloquear"; keys: "SUPER + ESC"
            onClicked: bar.script("power-menu.sh"); onRightClicked: bar.run("loginctl", "lock-session"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
    }

    // ── Etiqueta: aparece bajo el icono con el ratón encima ───
    Rectangle {
        id: tooltip
        property Item target: null
        property bool open: false
        function hover(item, inside) {   // al pasar de un icono a otro, el nuevo puede avisar antes que el anterior
            if (inside && item.tip) { target = item; wait.restart() }
            else if (target === item) { wait.stop(); open = false }
        }
        Timer { id: wait; interval: tooltip.opacity > 0 ? 0 : 350; onTriggered: tooltip.open = true }

        readonly property real middle: target ? target.mapToItem(null, target.width / 2, 0).x : 0
        x: Math.max(12, Math.min(bar.width - width - 12, middle - width / 2))
        y: bar.top + 36 + (open ? 8 : 2)
        width: words.implicitWidth + 26
        height: 32
        radius: 12
        color: Qt.alpha(Theme.bg, 0.86)
        opacity: open ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Behavior on y { NumberAnimation { duration: 350; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
        Row {
            id: words
            anchors.centerIn: parent
            spacing: 10
            Label { text: tooltip.target?.tip ?? "" }
            Label { text: tooltip.target?.keys ?? ""; visible: text; color: Theme.dim }
        }
    }
}
