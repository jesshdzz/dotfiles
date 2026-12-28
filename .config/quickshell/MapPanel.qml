// Mapa de workspaces con las ventanas en vivo. Arrastrar una ventana la cambia de workspace; clic, Enter o su número van allí.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

FocusScope {
    id: root
    readonly property int columns: 5
    readonly property real cellWidth: 214
    readonly property real cellHeight: 120
    readonly property int gap: 10
    readonly property int current: (Hyprland.focusedWorkspace?.id ?? 1) - 1
    property int index: Math.max(0, Math.min(9, current))
    property int over: -1            // donde caería la ventana que se arrastra
    focus: true
    implicitWidth: columns * (cellWidth + gap) - gap + 36
    implicitHeight: 2 * (cellHeight + gap) - gap + 36
    function cellX(i) { return 18 + i % columns * (cellWidth + gap) }
    function cellY(i) { return 18 + Math.floor(i / columns) * (cellHeight + gap) }
    function cellAt(p) {
        const c = Math.floor((p.x - 18) / (cellWidth + gap)), r = Math.floor((p.y - 18) / (cellHeight + gap))
        return c >= 0 && c < columns && r >= 0 && r < 2 ? r * columns + c : -1
    }
    function go(i) {
        const same = i === current        // pedir el actual llevaría al anterior (workspace_back_and_forth)
        Panels.close()
        if (!same) Hyprland.dispatch(`hl.dsp.focus({ workspace = ${i + 1} })`)
    }
    Keys.onPressed: event => {
        const digit = event.key - Qt.Key_0
        const to = { [Qt.Key_Left]: Math.max(0, index - 1), [Qt.Key_Right]: Math.min(9, index + 1), [Qt.Key_Tab]: (index + 1) % 10, [Qt.Key_Backtab]: (index + 9) % 10,
                     [Qt.Key_Up]: index % columns, [Qt.Key_Down]: index % columns + columns }[event.key]
        if (to !== undefined) index = to
        else if (digit >= 0 && digit <= 9) go((digit + 9) % 10)
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) go(index)
        else if (event.key === Qt.Key_Escape) Panels.close()
        else return
        event.accepted = true
    }

    // Quickshell no vuelve a leer posiciones por sí solo
    Component.onCompleted: Hyprland.refreshToplevels()
    Connections { target: Hyprland; function onRawEvent(event) { if (/window|floating|fullscreen/.test(event.name)) reread.restart() } }
    Timer { id: reread; interval: 80; onTriggered: Hyprland.refreshToplevels() }

    Repeater {
        model: 10
        ClippingRectangle {
            id: cell
            required property int index
            readonly property HyprlandWorkspace workspace: Hyprland.workspaces.values.find(w => w.id === index + 1) ?? null
            readonly property bool marked: root.over >= 0 ? root.over === index : root.index === index
            x: root.cellX(index); y: root.cellY(index)
            width: root.cellWidth; height: root.cellHeight
            radius: 14
            color: Theme.bg
            border { width: 2; color: marked ? Theme.pop : "transparent" }
            Image { anchors.fill: parent; source: Themes.wallpaper ? Themes.thumb(Themes.wallpaper) : ""; sourceSize.width: 430; fillMode: Image.PreserveAspectCrop; asynchronous: true }
            Rectangle { anchors.fill: parent; color: Theme.bg; opacity: cell.marked ? 0.45 : 0.65; Behavior on opacity { NumberAnimation { duration: 180 } } }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: event => { if (Panels.moved(this, event)) root.index = cell.index } onClicked: root.go(cell.index) }
        }
    }

    Repeater {   // los números, por encima de las ventanas
        model: 10
        Rectangle {
            id: tag
            required property int index
            readonly property HyprlandWorkspace workspace: Hyprland.workspaces.values.find(w => w.id === index + 1) ?? null
            x: root.cellX(index) + 7; y: root.cellY(index) + 7; z: 5
            width: Math.max(height, number.implicitWidth + 12); height: 22; radius: 8
            color: workspace?.active ? Theme.pop : Qt.alpha(Theme.bg, 0.8)
            Label { id: number; anchors.centerIn: parent; text: tag.index + 1; font.pixelSize: 13; color: tag.workspace?.active ? Theme.onPop : Theme.fg }
        }
    }

    Repeater {
        model: ScriptModel { values: Hyprland.toplevels.values.filter(t => t.workspace?.id >= 1 && t.workspace.id <= 10 && t.lastIpcObject?.size && !t.lastIpcObject.hidden) }
        Item {
            id: win
            required property HyprlandToplevel modelData
            readonly property var ipc: modelData.lastIpcObject
            readonly property HyprlandMonitor screen: modelData.workspace?.monitor ?? null
            readonly property int cell: (modelData.workspace?.id ?? 1) - 1
            readonly property real ratio: screen ? root.cellWidth / (screen.width / screen.scale) : 0
            property real dx: 0
            property real dy: 0
            onCellChanged: dx = dy = 0
            x: root.cellX(cell) + (screen ? (ipc.at[0] - screen.x) * ratio : 0) + dx
            y: root.cellY(cell) + (screen ? (ipc.at[1] - screen.y) * ratio : 0) + dy
            width: ipc.size[0] * ratio; height: ipc.size[1] * ratio
            z: area.pressed ? 10 : ipc.floating ? 2 : 1
            scale: area.dragging ? 0.8 : 1
            Behavior on x { enabled: !area.pressed; NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
            Behavior on y { enabled: !area.pressed; NumberAnimation { duration: 320; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
            Behavior on scale { NumberAnimation { duration: 180 } }
            ClippingRectangle {
                anchors { fill: parent; margins: 1 }
                radius: 8
                color: Theme.bg
                border { width: 1; color: area.containsMouse || area.pressed ? Theme.pop : Theme.dim }
                ScreencopyView { anchors.fill: parent; captureSource: win.modelData.wayland; live: true; layer { enabled: true; smooth: true; mipmap: true } }
            }
            IconImage { anchors.centerIn: parent; implicitSize: Math.min(28, parent.height - 6); source: Apps.iconFor(win.ipc.class) }
            Timer { id: back; interval: 500; onTriggered: win.dx = win.dy = 0 }   // si Hyprland no la movió, vuelve a su sitio
            MouseArea {
                id: area
                property point start
                property bool dragging: false
                anchors.fill: parent
                hoverEnabled: true
                preventStealing: true
                cursorShape: dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                onPressed: event => { start = mapToItem(root, event.x, event.y); dragging = false }
                onPositionChanged: event => {
                    if (!pressed) { if (Panels.moved(area, event)) root.index = win.cell; return }
                    const p = mapToItem(root, event.x, event.y)
                    if (!dragging && Math.hypot(p.x - start.x, p.y - start.y) < 6) return
                    dragging = true
                    win.dx = p.x - start.x; win.dy = p.y - start.y
                    root.over = root.cellAt(p)
                }
                onReleased: {
                    const address = "address:0x" + win.modelData.address
                    if (!dragging) { Panels.close(); Hyprland.dispatch(`hl.dsp.focus({ window = "${address}" })`); return }
                    if (root.over >= 0 && root.over !== win.cell) { Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${root.over + 1}, follow = false, window = "${address}" })`); back.restart() }
                    else win.dx = win.dy = 0
                    dragging = false
                    root.over = -1
                }
                onCanceled: { dragging = false; root.over = -1; win.dx = win.dy = 0 }
            }
        }
    }
}
