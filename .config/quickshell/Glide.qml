// Deslizador: icono, línea y valor. El icono se puede pulsar (silenciar).
import QtQuick

Item {
    id: root
    property alias icon: glyph.name
    property real value: 0            // de 0 a 1
    property bool off: false
    property real step: 0.05
    property int pace: 350            // lo que tarda la línea en alcanzar el valor
    readonly property bool dragging: area.pressed
    property real held: 0
    readonly property real shown: dragging ? held : value
    signal moved(real to)
    signal iconClicked
    height: 36
    width: parent?.width ?? 0
    opacity: enabled ? 1 : 0.45

    Icon { id: glyph; anchors.verticalCenter: parent.verticalCenter; color: root.off ? Theme.dim : Theme.fg }
    MouseArea { width: 28; height: parent.height; cursorShape: Qt.PointingHandCursor; onClicked: root.iconClicked() }
    Rectangle {
        id: line
        anchors { left: parent.left; leftMargin: 34; right: number.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
        height: 5; radius: 3
        color: Theme.faint
        Rectangle {
            height: parent.height; radius: 3
            width: parent.width * Math.max(0, Math.min(1, root.shown))
            color: root.off ? Theme.dim : Theme.pop
            Behavior on width { enabled: !root.dragging; NumberAnimation { duration: root.pace; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
        }
    }
    Label { id: number; anchors { right: parent.right; verticalCenter: parent.verticalCenter } width: 26; horizontalAlignment: Text.AlignRight; text: Math.round(root.shown * 100); color: Theme.dim }
    MouseArea {
        id: area
        anchors { fill: line; margins: -14 }
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function at(x) { root.held = Math.max(0, Math.min(1, (x - 14) / line.width)); root.moved(root.held) }
        onPressed: event => at(event.x)
        onPositionChanged: event => at(event.x)
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + (event.angleDelta.y > 0 ? root.step : -root.step))))
    }
}
