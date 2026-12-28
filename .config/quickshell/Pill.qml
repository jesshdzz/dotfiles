// Pastilla de vidrio. El desenfoque lo pone Hyprland (layer «barra» en hyprland.lua) siguiendo su forma.
import QtQuick

Rectangle {
    id: root
    default property alias content: row.data
    property alias spacing: row.spacing
    property real padding: 15
    height: 36
    radius: 18
    color: Theme.glass
    clip: true
    width: row.implicitWidth + padding * 2
    Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }

    Row {
        id: row
        x: root.padding
        height: parent.height
        spacing: 14
    }
}
