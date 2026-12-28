import QtQuick

Item {
    id: root
    property alias icon: glyph.name
    property alias size: glyph.size
    property alias color: glyph.color
    signal clicked
    width: 34; height: 34
    opacity: enabled ? 1 : 0.35
    Rectangle { anchors.fill: parent; radius: 12; color: Theme.faint; opacity: area.containsMouse ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 160 } } }
    Icon { id: glyph; anchors.centerIn: parent; size: 21 }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
