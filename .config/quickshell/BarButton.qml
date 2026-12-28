// Icono de la barra: clic, clic derecho y rueda. Al pasar el ratón dice qué hace y su atajo.
import QtQuick

Item {
    id: root
    property alias icon: glyph.name
    property alias text: label.text
    property color color: Theme.fg
    property bool dot: false
    property bool folded: false      // plegado: no ocupa sitio hasta que se despliega la pastilla
    property string tip
    property string keys
    signal clicked
    signal rightClicked
    signal scrolled(bool up)
    signal hovered(Item button, bool inside)

    height: parent.height
    implicitWidth: row.implicitWidth + 12
    width: folded ? 0 : implicitWidth
    visible: width > 0
    opacity: folded ? 0 : 1
    clip: folded || spread.running
    Behavior on width { NumberAnimation { id: spread; duration: 420; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
    Behavior on opacity { NumberAnimation { duration: 220 } }

    Rectangle {
        anchors.centerIn: parent
        width: parent.width
        height: 26
        radius: 10
        color: Theme.faint
        opacity: mouse.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Icon { id: glyph; visible: name; color: root.color; anchors.verticalCenter: parent.verticalCenter }
        Label { id: label; visible: text; color: root.color; anchors.verticalCenter: parent.verticalCenter }
    }
    Rectangle {
        visible: root.dot
        width: 6; height: 6; radius: 3
        color: Theme.pop
        x: parent.width - 11
        y: 8
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property real turned: 0
        onClicked: event => event.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onContainsMouseChanged: root.hovered(root, containsMouse)
        onWheel: event => {   // el panel táctil manda muchos pasos pequeños: se suman hasta uno entero
            turned += event.angleDelta.y
            if (Math.abs(turned) >= 120) { root.scrolled(turned > 0); turned = 0 }
        }
    }
}
