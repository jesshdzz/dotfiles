// Fila que se enciende y se apaga: icono, nombre y estado
import QtQuick

Item {
    id: root
    property alias icon: glyph.name
    property alias text: label.text
    property alias detail: detail.text
    property bool on: false
    signal clicked
    signal rightClicked
    height: 38
    width: parent?.width ?? 0
    Rectangle { anchors { fill: parent; leftMargin: -10; rightMargin: -10 } radius: 12; color: Theme.faint; opacity: area.containsMouse ? 0.6 : 0; Behavior on opacity { NumberAnimation { duration: 160 } } }
    Icon { id: glyph; anchors.verticalCenter: parent.verticalCenter; color: root.on ? Theme.pop : Theme.dim }
    Label { id: label; x: 34; anchors.verticalCenter: parent.verticalCenter }
    Label { id: detail; anchors { right: parent.right; verticalCenter: parent.verticalCenter } width: Math.min(implicitWidth, root.width - label.x - label.width - 14); elide: Text.ElideRight; color: Theme.dim; font.weight: Font.Normal }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }
}
