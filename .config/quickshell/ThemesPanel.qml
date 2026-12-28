// Temas y fondos. ← → cambian de tema, ↓ baja a sus fondos, Enter o clic aplican. Moverse tiñe la barra como vista previa.
import QtQuick
import Quickshell.Widgets

FocusScope {
    id: root
    property bool walls: false          // el teclado está en la fila de fondos
    property int index: Math.max(0, Themes.list.findIndex(t => t.id === Themes.current))
    property int wall: Math.max(0, theme ? theme.walls.indexOf(Themes.wallpaper) : 0)
    readonly property var theme: Themes.list[index] ?? null
    focus: true
    implicitWidth: 1160
    implicitHeight: 446
    function go(i) {
        i = Math.max(0, Math.min(Themes.list.length - 1, i))
        if (i === index) return
        index = i
        wall = Math.max(0, theme.id === Themes.current || theme.id === "fondo" ? theme.walls.indexOf(Themes.wallpaper) : 0)
        Themes.preview(theme)
    }
    function goWall(i) { wall = Math.max(0, Math.min(theme.walls.length - 1, i)) }
    function apply() { Themes.apply(theme, theme.walls[wall]) }
    Keys.onPressed: event => {
        const move = walls ? i => goWall(wall + i) : i => go(index + i)
        if (event.key === Qt.Key_Left || event.key === Qt.Key_H) move(-1)
        else if (event.key === Qt.Key_Right || event.key === Qt.Key_L) move(1)
        else if (event.key === Qt.Key_Home) move(-999)
        else if (event.key === Qt.Key_End) move(999)
        else if (event.key === Qt.Key_Down || event.key === Qt.Key_J) walls = true
        else if (event.key === Qt.Key_Up || event.key === Qt.Key_K) walls = false
        else if (event.key === Qt.Key_Tab) walls = !walls
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) apply()
        else if (event.key === Qt.Key_Escape) Panels.close()
        else return
        event.accepted = true
    }

    component Wheel: MouseArea {
        signal step(int by)
        property real turned: 0
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: event => { turned += event.angleDelta.y; if (Math.abs(turned) >= 120) { step(turned > 0 ? -1 : 1); turned = 0 } }
    }
    component Picture: Image {
        property string file: ""
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 720
        source: file ? Themes.thumb(file) : ""
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 220 } }
    }

    // Temas: tarjetas inclinadas, la elegida se abre
    Item {
        x: 16; y: 16
        width: parent.width - 32; height: 256
        clip: true
        Row {
            id: strip
            readonly property int narrow: 66
            readonly property int wide: 440
            height: parent.height
            spacing: 10
            x: (parent.width - wide) / 2 - root.index * (narrow + spacing)
            Behavior on x { NumberAnimation { duration: 480; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
            Repeater {
                model: Themes.list
                Item {
                    id: card
                    required property var modelData
                    required property int index
                    readonly property bool selected: root.index === index
                    width: selected ? strip.wide : strip.narrow
                    height: strip.height
                    Behavior on width { NumberAnimation { duration: 480; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.14, 0, card.height * 0.07, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    ClippingRectangle {
                        anchors.fill: parent
                        radius: 16
                        color: "#" + card.modelData.colors.bg
                        Picture {   // se endereza y sobra lo justo para llenar las esquinas inclinadas
                            anchors.centerIn: parent
                            width: strip.wide + 40; height: Math.max(parent.height, width * 9 / 16)
                            transform: Matrix4x4 { matrix: Qt.matrix4x4(1, 0.14, 0, -height * 0.07, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                            file: (card.selected ? card.modelData.walls[root.wall] : card.modelData.walls[card.modelData.id === "fondo" ? Math.max(0, card.modelData.walls.indexOf(Themes.wallpaper)) : 0]) ?? ""
                        }
                        Rectangle { anchors.fill: parent; color: "black"; opacity: card.selected ? 0 : over.containsMouse ? 0.12 : 0.4; Behavior on opacity { NumberAnimation { duration: 250 } } }
                    }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.walls = false; card.selected ? root.apply() : root.go(card.index) } }
                }
            }
        }
        Wheel { onStep: by => root.go(root.index + by) }
    }

    // Nombre, paleta y estado
    Item {
        x: 28; y: 286
        width: parent.width - 56; height: 26
        Label { id: name; height: parent.height; text: root.theme?.colors.name ?? ""; font.pixelSize: 17 }
        Icon { anchors { left: name.right; leftMargin: 8; verticalCenter: parent.verticalCenter } visible: root.theme?.id === Themes.current; name: "check"; size: 18; color: Theme.pop }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 7
            Repeater {
                model: root.theme ? [root.theme.colors.pop ?? root.theme.colors.accent, root.theme.colors.c5, root.theme.colors.c4, root.theme.colors.c2, root.theme.colors.c3] : []
                Rectangle { required property string modelData; width: 14; height: 14; radius: 7; color: "#" + modelData }
            }
        }
    }

    // Fondos del tema elegido
    ListView {
        id: row
        x: 16; y: 324
        width: parent.width - 32; height: 106
        orientation: ListView.Horizontal
        spacing: 10
        clip: true
        interactive: false
        model: root.theme?.walls ?? []
        currentIndex: root.wall
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: width / 2 - 90
        preferredHighlightEnd: width / 2 + 90
        highlightMoveDuration: 350
        delegate: Item {
            id: small
            required property string modelData
            required property int index
            readonly property bool selected: root.wall === index
            width: 176; height: ListView.view.height
            ClippingRectangle {
                anchors { fill: parent; margins: 3 }
                radius: 13
                color: Theme.faint
                Picture { anchors.fill: parent; sourceSize.width: 360; file: small.modelData }
                Rectangle { anchors.fill: parent; color: "black"; opacity: small.selected || area.containsMouse ? 0 : 0.35; Behavior on opacity { NumberAnimation { duration: 200 } } }
            }
            Rectangle { anchors.fill: parent; radius: 16; color: "transparent"; border { width: 2; color: small.selected ? (root.walls ? Theme.pop : Theme.dim) : "transparent" } }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.walls = true; if (small.selected) root.apply(); else root.goWall(small.index) } }
        }
        Wheel { onStep: by => { root.walls = true; root.goWall(root.wall + by) } }
    }
}
