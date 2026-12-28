// La barra de un monitor: tres pastillas, los paneles en que se transforman y la etiqueta que explica cada icono
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland

PanelWindow {
    id: bar
    required property ShellScreen modelData
    property bool shown: true
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property int top: 10

    // Lo que toca mostrar aquí: un panel abierto o la notificación que acaba de llegar
    readonly property string panel: Panels.screen === modelData.name ? Panels.open : ""
    readonly property bool notice: Notices.current !== null && panel !== "avisos" && Panels.open !== "avisos" && (Hyprland.focusedMonitor?.name ?? "") === modelData.name
    readonly property bool osd: Osd.kind !== "" && Osd.screen === modelData.name && panel === ""
    readonly property bool busy: center.busy || right.busy
    readonly property bool covered: window?.wayland?.fullscreen ?? false   // un video o un juego a pantalla completa
    readonly property bool resting: shown && !covered

    screen: modelData
    visible: shown || busy || panel !== "" || notice || osd
    anchors { top: true; left: true; right: true }
    implicitHeight: 760                  // siempre del alto del panel más grande: si cambia al abrir, la barra parpadea. Fuera de «mask» los clics pasan de largo
    exclusiveZone: shown ? top + 36 : 0
    color: "transparent"
    WlrLayershell.namespace: "barra"
    WlrLayershell.layer: busy ? WlrLayer.Overlay : WlrLayer.Top      // también sobre la pantalla completa
    // Primero el teclado (para Esc) y un instante después la detección de clics fuera: al revés, Hyprland la suelta
    WlrLayershell.keyboardFocus: panel ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    HyprlandFocusGrab { id: grab; windows: [bar]; onCleared: Panels.close() }
    Timer { id: settle; interval: 150; onTriggered: grab.active = bar.panel !== "" }
    onPanelChanged: { grab.active = false; if (panel) settle.restart() }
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
        visible: bar.resting

        BarButton {
            icon: "arch"; tip: "Aplicaciones, clic derecho: temas"; keys: "SUPER + ESPACIO"
            onClicked: bar.toggle("apps"); onRightClicked: bar.toggle("temas"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        Row {
            height: parent.height
            Repeater {
                // Los mismos de hyprland.lua: 1 en el portátil y del 2 al 10 en el externo. Sin externo, los que existan.
                model: bar.modelData.name === "HDMI-A-1" ? [2, 3, 4, 5, 6, 7, 8, 9, 10]
                     : Quickshell.screens.length > 1 ? [1]
                     : [...new Set([1, 2, 3, 4, 5, ...Hyprland.workspaces.values.map(w => w.id).filter(i => i > 0)])].sort((a, b) => a - b)
                Item {
                    id: ws
                    required property int modelData
                    readonly property bool current: bar.monitor?.activeWorkspace?.id === modelData
                    readonly property HyprlandWorkspace workspace: Hyprland.workspaces.values.find(w => w.id === modelData) ?? null
                    property string tip: "Workspace " + modelData + ", clic derecho: mapa"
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
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: event => event.button === Qt.RightButton ? bar.toggle("mapa") : Hyprland.dispatch(Hyprland.usingLua ? `hl.dsp.focus({ workspace = ${ws.modelData} })` : `workspace ${ws.modelData}`)
                    }
                }
            }
        }
        Label { height: parent.height; text: bar.title; elide: Text.ElideRight; width: Math.min(implicitWidth, bar.panel === "avisos" ? 130 : 300); visible: !["temas", "fondos", "mapa"].includes(bar.panel) }
    }

    // ── Centro ────────────────────────────────────────────────
    Pill {
        id: center
        // Centrada, pero sin pisar la pastilla derecha
        x: Math.max(12, Math.min((bar.width - width) / 2, (right.visible ? right.x : bar.width) - 10 - width))
        y: bar.top
        spacing: 4
        visible: bar.resting || busy
        panel: ({ avisos: noticesPanel, temas: themesPanel, fondos: wallsPanel, apps: appsPanel, portapapeles: clipboardPanel, atajos: keysPanel, mapa: mapPanel })[bar.panel] ?? (bar.osd ? osdPanel : bar.notice ? noticePopup : null)

        BarButton {   // música: solo si hay algo sonando o en pausa
            id: music
            visible: SystemInfo.player !== null
            icon: SystemInfo.playing ? "" : "play"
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
            tip: "Avisos y calendario"; keys: "SUPER + N"; onHovered: (b, inside) => tooltip.hover(b, inside); onClicked: bar.toggle("avisos")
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
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: bar.toggle("avisos") }
        }
        BarButton {
            visible: Weather.temp !== ""
            icon: Weather.icon; text: Weather.temp
            tip: `${Weather.sky} en ${Weather.city}. ${Weather.details}`
            onHovered: (b, inside) => tooltip.hover(b, inside); onClicked: bar.toggle("avisos"); onRightClicked: bar.run("xdg-open", "https://wttr.in/" + Weather.city)
        }
    }
    function toggle(name) { Panels.toggle(name, modelData.name) }
    Component { id: noticesPanel; NoticesPanel { now: clock.date } }
    Component { id: themesPanel; ThemesPanel {} }
    Component { id: wallsPanel; ThemesPanel { walls: true } }
    Component { id: appsPanel; AppsPanel {} }
    Component { id: clipboardPanel; ClipboardPanel {} }
    Component { id: keysPanel; KeysPanel {} }
    Component { id: mapPanel; MapPanel {} }
    Component { id: osdPanel; OsdPanel { implicitWidth: Math.max(280, center.restWidth) } }
    Component { id: sessionPanel; SessionPanel { host: bar } }
    Component { id: capturePanel; CapturePanel { host: bar } }
    Component { id: settingsPanel; SettingsPanel { host: bar } }
    Component {
        id: noticePopup
        Item {
            implicitWidth: 480
            implicitHeight: item.implicitHeight + 32
            property var kept: Notices.current        // se conserva mientras se cierra
            Connections { target: Notices; function onCurrentChanged() { if (Notices.current) kept = Notices.current } }
            NoticeItem { id: item; x: 20; y: 16; width: 440; popup: true; notice: kept }
        }
    }

    // ── Derecha ───────────────────────────────────────────────
    Pill {
        id: right
        anchors { right: parent.right; rightMargin: 12 }
        y: bar.top
        padding: 9
        spacing: 1
        alignRight: true
        visible: bar.resting || busy
        // En reposo, solo lo que dice algo; con el ratón encima se despliega hacia la izquierda y lo visible no se mueve
        follow: true
        property bool spread: false
        HoverHandler { id: near; onHoveredChanged: unfold.restart() }
        Timer { id: unfold; interval: near.hovered ? 90 : 700; onTriggered: right.spread = near.hovered }
        panel: ({ ajustes: settingsPanel, sesion: sessionPanel, captura: capturePanel })[bar.panel] ?? null

        BarButton {
            visible: SystemInfo.recording !== ""
            icon: "stop"; text: SystemInfo.recording; color: Theme.red
            tip: "Grabando, clic para detener"; keys: "SUPER + ALT + C"
            onClicked: bar.script("screenrecord.sh"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread
            icon: "left"; tip: "Ajustes"; keys: "SUPER + A"
            onClicked: bar.toggle("ajustes"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread
            icon: "power"; tip: "Sesión, clic derecho: bloquear"; keys: "SUPER + ESC"
            onClicked: bar.toggle("sesion"); onRightClicked: bar.run("loginctl", "lock-session"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread
            icon: "cpu"; text: SystemInfo.cpu + " %"
            tip: "Procesador, abre btop"; keys: "SUPER + SHIFT + T"
            onClicked: bar.tui("monitor", "btop"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread
            icon: "camera"; tip: "Capturar o grabar, clic derecho: región"; keys: "SUPER + C"
            onClicked: bar.toggle("captura"); onRightClicked: bar.script("screenshot.sh", "region"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread
            icon: "brightness"; tip: "Brillo, con la rueda"; keys: "teclas de brillo"
            onScrolled: up => Osd.brightness(up ? "raise" : "lower", bar.modelData.name); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread && (profile === PowerProfile.Balanced || profile === PowerProfile.Performance && !UPower.onBattery)
            readonly property int profile: PowerProfiles.profile
            icon: profile === PowerProfile.Performance ? "performance" : profile === PowerProfile.PowerSaver ? "saver" : "balanced"
            tip: "Energía: " + (profile === PowerProfile.Performance ? "rendimiento" : profile === PowerProfile.PowerSaver ? "ahorro" : "equilibrada") + ", clic para cambiar"
            onClicked: PowerProfiles.profile = profile === PowerProfile.PowerSaver ? PowerProfile.Balanced
                     : profile === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile ? PowerProfile.Performance : PowerProfile.PowerSaver
            onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread && !audio?.muted
            readonly property PwNodeAudio audio: Pipewire.defaultAudioSink?.audio ?? null
            icon: !audio || audio.muted ? "muted" : audio.volume < 0.5 ? "quiet" : "volume"
            tip: !audio ? "Sin salida de audio" : (audio.muted ? "Silenciado" : `Volumen ${Math.round(audio.volume * 100)} %`) + ", clic: mezclador"; keys: "SUPER + CTRL + A"
            onClicked: bar.tui("audio", "wiremix"); onRightClicked: Osd.volume("mute", bar.modelData.name)
            onScrolled: up => Osd.volume(up ? "raise" : "lower", bar.modelData.name); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread && on.length === 0
            readonly property var on: Bluetooth.devices.values.filter(d => d.connected)
            readonly property bool powered: Bluetooth.defaultAdapter?.enabled ?? false
            icon: on.length ? "bluetoothOn" : powered ? "bluetooth" : "bluetoothOff"; color: on.length ? Theme.pop : Theme.fg
            tip: on.length ? on.map(d => d.batteryAvailable ? `${d.name} ${Math.round(d.battery * 100)} %` : d.name).join(", ") : powered ? "Bluetooth sin dispositivos" : "Bluetooth apagado"
            keys: "SUPER + CTRL + B"; onClicked: bar.tui("bluetooth", "bluetui"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            folded: !right.spread && Notices.list.length === 0 && !Notices.silent
            icon: Notices.silent ? "silent" : "bell"; dot: Notices.list.length > 0 && !Notices.silent
            tip: (Notices.list.length ? Notices.list.length + (Notices.list.length === 1 ? " aviso" : " avisos") : "Sin avisos") + ", clic derecho: no molestar"; keys: "SUPER + N"
            onClicked: bar.toggle("avisos"); onRightClicked: Notices.silent = !Notices.silent; onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
            readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi && d.connected)?.networks.values.find(n => n.connected) ?? null
            icon: wired ? "wired" : !wifi ? "offline" : wifi.signalStrength > 0.6 ? "wifi" : wifi.signalStrength > 0.3 ? "wifi2" : "wifi1"
            tip: wired ? "Red por cable" : wifi ? `Wi-Fi: ${wifi.name}, ${Math.round(wifi.signalStrength * 100)} %` : "Sin conexión"
            keys: "SUPER + CTRL + W"; onClicked: bar.tui("wifi", "nmtui"); onHovered: (b, inside) => tooltip.hover(b, inside)
        }
        BarButton {
            readonly property UPowerDevice device: UPower.displayDevice
            readonly property int level: Math.round(device.percentage * 100)
            readonly property real remaining: device.timeToEmpty || device.timeToFull
            visible: device.isLaptopBattery
            icon: !UPower.onBattery ? "charging" : level <= 10 ? "batteryLow" : "battery" + Math.round(level / 100 * 7)
            text: level; color: UPower.onBattery && level <= 20 ? Theme.red : Theme.fg
            tip: `Batería ${level} %` + (remaining ? `, ${Math.floor(remaining / 3600)} h ${Math.floor(remaining % 3600 / 60)} min ${UPower.onBattery ? "restantes" : "para llenarse"}` : "") + (device.changeRate ? `, ${device.changeRate.toFixed(1)} W` : "")
            onHovered: (b, inside) => tooltip.hover(b, inside)
        }
    }

    // ── Etiqueta: aparece bajo el icono con el ratón encima ───
    Rectangle {
        id: tooltip
        property Item target: null
        property bool open: false
        function hover(item, inside) {   // al pasar de un icono a otro, el nuevo puede avisar antes que el anterior
            if (inside && item.tip && !bar.panel) { target = item; wait.restart() }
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
        visible: opacity > 0 && !bar.panel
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
