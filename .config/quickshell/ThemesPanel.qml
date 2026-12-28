// Selector de temas: moverse tiñe la barra como vista previa; Enter o clic aplican
import QtQuick

FocusScope {
    id: root
    focus: true
    implicitWidth: 1160
    implicitHeight: 152
    Keys.onPressed: event => {
        const last = view.count - 1, i = view.currentIndex
        const to = { [Qt.Key_Left]: i - 1, [Qt.Key_H]: i - 1, [Qt.Key_Right]: i + 1, [Qt.Key_L]: i + 1, [Qt.Key_Home]: 0, [Qt.Key_End]: last }[event.key]
        if (to !== undefined) view.go(to)
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) Themes.apply(Themes.list[i])
        else if (event.key === Qt.Key_Escape) Panels.close()
        else return
        event.accepted = true
    }

    ListView {
        id: view
        anchors { fill: parent; margins: 16 }
        orientation: ListView.Horizontal
        spacing: 2
        clip: true
        interactive: false
        model: Themes.list
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: width / 2 - 93
        preferredHighlightEnd: width / 2 + 93
        highlightMoveDuration: 420
        Component.onCompleted: { currentIndex = Math.max(0, Themes.list.findIndex(t => t.id === Themes.current)); positionViewAtIndex(currentIndex, ListView.Center) }
        // Al releer los temas la lista se rehace: se vuelve al que estaba elegido
        property string chosen: Themes.current
        onModelChanged: { const i = Themes.list.findIndex(t => t.id === chosen); if (i >= 0) { currentIndex = i; positionViewAtIndex(i, ListView.Center) } }
        function go(i) {
            currentIndex = Math.max(0, Math.min(count - 1, i))
            chosen = Themes.list[currentIndex].id
            Themes.preview(Themes.list[currentIndex])
        }

        delegate: Rectangle {
            id: card
            required property var modelData
            required property int index
            readonly property var c: modelData.colors
            readonly property bool selected: ListView.isCurrentItem
            width: 186; height: ListView.view.height
            radius: 17
            color: "#" + c.bg
            border { width: 2; color: selected ? "#" + (c.pop ?? c.accent) : "transparent" }
            scale: selected ? 1 : over.containsMouse ? 0.96 : 0.91
            Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
            Label { x: 16; y: 14; width: parent.width - 32 - (check.visible ? 24 : 0); text: card.modelData.name; elide: Text.ElideRight; color: "#" + card.c.fg }
            Icon { id: check; visible: card.modelData.id === Themes.current; name: "check"; size: 18; color: "#" + (card.c.pop ?? card.c.accent); anchors { right: parent.right; rightMargin: 13; top: parent.top; topMargin: 14 } }
            Row {
                anchors { left: parent.left; leftMargin: 16; bottom: parent.bottom; bottomMargin: 16 }
                spacing: 7
                Repeater {
                    model: [card.c.pop ?? card.c.accent, card.c.c5, card.c.c4, card.c.c2, card.c.c3]
                    Rectangle { required property string modelData; width: 13; height: 13; radius: 7; color: "#" + modelData }
                }
            }
            MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Themes.apply(card.modelData) }
        }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        property real turned: 0
        onWheel: event => { turned += event.angleDelta.y; if (Math.abs(turned) >= 120) { view.go(view.currentIndex + (turned > 0 ? -1 : 1)); turned = 0 } }
    }
}
