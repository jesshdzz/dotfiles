// Tarjetas con icono: las flechas mueven, Enter o clic eligen. Las que llevan «sure» piden confirmar.
import QtQuick

FocusScope {
    id: root
    property var actions: []         // { icon, text, sure, run: función }
    property int columns: 5
    property int index: 0
    property int asking: -1          // la que espera confirmación
    focus: true
    implicitWidth: columns * 122 + 26
    implicitHeight: Math.ceil(actions.length / columns) * 126 + 26
    onIndexChanged: asking = -1
    function choose(i) {
        index = i
        if (actions[i].sure && asking !== i) { asking = i; return }
        Panels.close()
        actions[i].run()
    }
    Timer { running: root.asking >= 0; interval: 4000; onTriggered: root.asking = -1 }
    Keys.onPressed: event => {
        const n = actions.length
        const to = { [Qt.Key_Right]: (index + 1) % n, [Qt.Key_Tab]: (index + 1) % n, [Qt.Key_Left]: (index + n - 1) % n, [Qt.Key_Backtab]: (index + n - 1) % n,
                     [Qt.Key_Down]: Math.min(n - 1, index + columns), [Qt.Key_Up]: index < columns ? index : index - columns }[event.key]
        if (to !== undefined) index = to
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) choose(index)
        else if (event.key === Qt.Key_Escape) Panels.close()
        else return
        event.accepted = true
    }

    Grid {
        x: 18; y: 18
        columns: root.columns
        spacing: 10
        Repeater {
            model: root.actions
            Rectangle {
                id: card
                required property var modelData
                required property int index
                readonly property bool selected: root.index === index
                readonly property bool asking: root.asking === index
                width: 112; height: 116; radius: 18
                color: asking ? Theme.red : selected ? Theme.pop : Theme.faint
                Behavior on color { ColorAnimation { duration: 180 } }
                readonly property color ink: selected || asking ? Theme.onPop : modelData.color ?? Theme.fg
                Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 26; name: card.modelData.icon; size: 32; color: card.ink }
                Label { anchors.horizontalCenter: parent.horizontalCenter; y: 74; text: card.asking ? "¿Seguro?" : card.modelData.text; color: card.ink }
                MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: event => { if (Panels.moved(this, event) && root.index !== card.index) root.index = card.index } onClicked: root.choose(card.index) }
            }
        }
    }
}
