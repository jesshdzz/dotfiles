// Lista con buscador: escribir filtra, ↑ ↓ mueven, Enter o clic eligen, Esc o un clic fuera cierran
import QtQuick
import Quickshell
import Quickshell.Widgets

FocusScope {
    id: root
    property string hint: "Buscar"
    property string empty: "Nada coincide"
    property var find: text => []        // filas: { id, name, detail, image (ruta) o icon (de Icon.qml), keys }
    property int rowHeight: 54
    property int visibleRows: 7
    signal chosen(var row)
    readonly property var results: find(input.text)
    focus: true
    implicitWidth: 600
    implicitHeight: 90 + Math.max(1, Math.min(visibleRows, results.length)) * rowHeight

    Icon { x: 24; y: 25; name: "search"; size: 22; color: Theme.dim }
    TextInput {
        id: input
        x: 60; y: 0; width: parent.width - 84; height: 72
        focus: true
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.fg
        selectionColor: Theme.pop
        selectedTextColor: Theme.onPop
        font.family: Theme.font
        font.pixelSize: 18
        clip: true
        cursorDelegate: Rectangle { width: 2; radius: 1; color: Theme.pop; visible: input.cursorVisible }
        onAccepted: if (list.currentItem) root.chosen(list.currentItem.modelData)
        Keys.onPressed: event => {
            const page = root.visibleRows
            const step = { [Qt.Key_Down]: 1, [Qt.Key_Tab]: 1, [Qt.Key_Up]: -1, [Qt.Key_Backtab]: -1, [Qt.Key_PageDown]: page, [Qt.Key_PageUp]: -page }[event.key]
            if (step) list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + step))
            else if (event.key === Qt.Key_Escape) Panels.close()
            else return
            event.accepted = true
        }
        Label { anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: root.hint; font.pixelSize: 18; font.weight: Font.Normal; color: Theme.dim }
    }
    Rectangle { x: 22; y: 70; width: parent.width - 44; height: 1; color: Theme.faint }
    Label { visible: list.count === 0; x: 24; y: 88; text: root.empty; color: Theme.dim; font.weight: Font.Normal }

    ListView {
        id: list
        x: 12; y: 78
        width: parent.width - 24; height: parent.height - 90
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.results
        onModelChanged: { currentIndex = 0; positionViewAtBeginning() }   // tras cada letra, la primera
        highlightMoveDuration: 180
        highlightResizeDuration: 0
        highlight: Rectangle { radius: 15; color: Theme.faint }
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            width: ListView.view.width; height: root.rowHeight
            IconImage { id: logo; x: 12; visible: row.modelData.image !== undefined; anchors.verticalCenter: parent.verticalCenter; implicitSize: 32; source: row.modelData.image ?? "" }
            Icon { id: symbol; x: 16; visible: name; anchors.verticalCenter: parent.verticalCenter; name: row.modelData.icon ?? ""; size: 24; color: Theme.pop }
            Column {
                anchors { left: parent.left; leftMargin: logo.visible || symbol.visible ? 58 : 14; right: keys.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                spacing: 1
                Label { width: parent.width; text: row.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; font { pixelSize: 15; features: ({}) } }
                Label { width: parent.width; visible: text; text: row.modelData.detail ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; font { pixelSize: 12; weight: Font.Normal; features: ({}) } color: Theme.dim }
            }
            Label { id: keys; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } text: row.modelData.keys ?? ""; color: Theme.dim }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: event => { if (Panels.moved(this, event)) list.currentIndex = row.index }
                onClicked: root.chosen(row.modelData)
            }
        }
    }
}
