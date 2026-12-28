// Pastilla de vidrio que se transforma en lo que contenga «panel» cuando está abierta.
// El desenfoque lo pone Hyprland (layer «barra» en hyprland.lua) siguiendo su forma.
import QtQuick

Rectangle {
    id: root
    default property alias content: row.data
    property alias spacing: row.spacing
    property real padding: 15
    property Component panel: null               // null: cerrada
    readonly property bool open: panel !== null
    readonly property bool busy: open || shrink.running
    property bool alignRight: false
    property bool follow: false                  // cerrada, sigue a su contenido sin animación propia (ya la llevan los iconos)

    height: open && loader.item ? loader.item.implicitHeight : 36
    width: open && loader.item ? loader.item.implicitWidth : row.implicitWidth + padding * 2
    radius: open ? 26 : 18
    color: Theme.glass
    clip: true
    onPanelChanged: if (panel) { shrink.stop(); loader.sourceComponent = panel; loader.forceActiveFocus() } else shrink.restart()
    Behavior on width { enabled: !root.follow || root.busy; NumberAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
    Behavior on height { NumberAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
    Behavior on radius { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
    Timer { id: shrink; interval: 720; onTriggered: loader.sourceComponent = null }

    MouseArea { anchors.fill: parent; enabled: root.open; acceptedButtons: Qt.AllButtons; onWheel: event => event.accepted = true }

    Row {
        id: row
        x: root.alignRight ? root.width - width - root.padding : root.open ? (root.width - width) / 2 : root.padding
        height: 36
        spacing: 14
        opacity: root.open ? 0 : 1
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: root.open ? 140 : 320 } }
    }
    Loader {
        id: loader
        x: root.alignRight ? root.width - width : (root.width - width) / 2
        opacity: root.open ? 1 : 0
        enabled: root.open
        Behavior on opacity { NumberAnimation { duration: root.open ? 380 : 160 } }
    }
}
