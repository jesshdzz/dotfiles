// Mes a la vista. Las flechas simples cambian de mes y las dobles de año; pulsar el título vuelve a hoy.
import QtQuick

Column {
    id: root
    property date today: new Date()
    property date month: new Date(today.getFullYear(), today.getMonth(), 1)
    readonly property bool now: month.getFullYear() === today.getFullYear() && month.getMonth() === today.getMonth()
    function go(months) { month = new Date(month.getFullYear(), month.getMonth() + months, 1) }
    spacing: 4

    Item {
        width: parent.width; height: 34
        Row {
            anchors.verticalCenter: parent.verticalCenter
            IconButton { icon: "first"; size: 18; width: 28; onClicked: root.go(-12) }
            IconButton { icon: "left"; size: 18; width: 28; onClicked: root.go(-1) }
        }
        Label {
            anchors.centerIn: parent
            text: { const t = Qt.locale("es_MX").toString(root.month, "MMMM yyyy"); return t[0].toUpperCase() + t.slice(1) }
            font.pixelSize: 15; font.weight: Font.DemiBold
            color: root.now ? Theme.fg : Theme.pop
            MouseArea { anchors { fill: parent; margins: -6 } cursorShape: Qt.PointingHandCursor; onClicked: root.month = new Date(root.today.getFullYear(), root.today.getMonth(), 1) }
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            IconButton { icon: "right"; size: 18; width: 28; onClicked: root.go(1) }
            IconButton { icon: "last"; size: 18; width: 28; onClicked: root.go(12) }
        }
    }
    Item {
        width: parent.width; height: days.implicitHeight
        MouseArea {   // la rueda cambia de mes
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            property real turned: 0
            onWheel: event => { turned += event.angleDelta.y; if (Math.abs(turned) >= 120) { root.go(turned > 0 ? -1 : 1); turned = 0 } }
        }
        Grid {
            id: days
            columns: 7
            Repeater {
                model: ["L", "M", "M", "J", "V", "S", "D"]
                Label { required property string modelData; text: modelData; width: root.width / 7; height: 28; horizontalAlignment: Text.AlignHCenter; color: Theme.dim; font.weight: Font.Normal }
            }
            Repeater {
                model: 42                            // siempre seis semanas: el panel no cambia de alto entre meses
                Item {
                    id: day
                    required property int index
                    readonly property date date: new Date(root.month.getFullYear(), root.month.getMonth(), 1 - (root.month.getDay() + 6) % 7 + index)
                    readonly property bool isToday: date.toDateString() === root.today.toDateString()
                    width: root.width / 7; height: 32
                    Rectangle { anchors.centerIn: parent; width: 34; height: 30; radius: 11; color: Theme.pop; visible: day.isToday }
                    Label {
                        anchors.centerIn: parent
                        text: day.date.getDate()
                        color: day.isToday ? Theme.onPop : Theme.fg
                        opacity: day.isToday || day.date.getMonth() === root.month.getMonth() ? 1 : 0.35
                        font.weight: day.isToday ? Font.DemiBold : Font.Medium
                    }
                }
            }
        }
    }
}
