// Panel de avisos: música (si hay), calendario con clima, y notificaciones
import QtQuick
import Quickshell
import Quickshell.Widgets

FocusScope {
    id: root
    property date now: new Date()
    readonly property bool music: SystemInfo.player !== null
    focus: true
    Keys.onEscapePressed: Panels.close()
    implicitWidth: columns.implicitWidth + 56
    implicitHeight: columns.implicitHeight + 46

    Row {
        id: columns
        x: 28; y: 22
        spacing: 34

        // ── Música ────────────────────────────────────────────
        Column {
            visible: root.music
            width: 220
            spacing: 4
            ClippingRectangle {
                width: 220; height: 220; radius: 20
                color: Theme.faint
                Icon { anchors.centerIn: parent; name: "music"; size: 64; color: Theme.dim }
                Image { anchors.fill: parent; source: SystemInfo.player?.trackArtUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize { width: 440; height: 440 } }
            }
            Item { width: 1; height: 4 }
            Label { width: parent.width; text: SystemInfo.player?.trackTitle || "Sin título"; elide: Text.ElideRight; font.pixelSize: 17; font.weight: Font.DemiBold }
            Label { width: parent.width; text: SystemInfo.player?.trackArtist ?? ""; elide: Text.ElideRight; color: Theme.dim; font.weight: Font.Normal }
            Item {
                width: parent.width; height: 40
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: (220 - 14 * 5) / 13
                    Repeater {
                        model: 14
                        Rectangle { required property int index; anchors.verticalCenter: parent.verticalCenter; width: 5; radius: 2.5; height: 5 + 31 * SystemInfo.wave[index]; color: Theme.pop; Behavior on height { NumberAnimation { duration: 70 } } }
                    }
                }
            }
            Rectangle {
                id: track
                readonly property bool known: (SystemInfo.player?.lengthSupported ?? false) && SystemInfo.player.length > 0
                width: parent.width; height: 5; radius: 3; color: Theme.faint
                visible: known
                Rectangle { height: parent.height; radius: 3; color: Theme.pop; width: track.known ? parent.width * Math.min(1, SystemInfo.player.position / SystemInfo.player.length) : 0 }
                MouseArea { anchors { fill: parent; margins: -8 } enabled: SystemInfo.player?.canSeek ?? false; cursorShape: Qt.PointingHandCursor; onClicked: event => SystemInfo.player.position = SystemInfo.player.length * Math.max(0, Math.min(1, (event.x - 8) / track.width)) }
                Timer { running: SystemInfo.playing; interval: 1000; repeat: true; onTriggered: SystemInfo.player.positionChanged() }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                topPadding: 4
                spacing: 16
                IconButton { icon: "previous"; size: 24; enabled: SystemInfo.player?.canGoPrevious ?? false; onClicked: SystemInfo.player.previous() }
                IconButton { icon: SystemInfo.playing ? "pause" : "play"; size: 28; enabled: SystemInfo.player?.canTogglePlaying ?? false; onClicked: SystemInfo.player.togglePlaying() }
                IconButton { icon: "next"; size: 24; enabled: SystemInfo.player?.canGoNext ?? false; onClicked: SystemInfo.player.next() }
            }
        }

        // ── Calendario y clima ────────────────────────────────
        Column {
            width: 290
            spacing: 12
            Calendar { width: parent.width; today: root.now }
            Rectangle { width: parent.width; height: 1; color: Theme.faint; visible: Weather.temp }
            Item {
                visible: Weather.temp
                width: parent.width; height: 74
                Column {
                    width: 112
                    Label { text: Weather.temp; font.pixelSize: 26 }
                    Label { width: parent.width; text: Weather.sky; elide: Text.ElideRight }
                    Label { text: Weather.city; color: Theme.dim; font.weight: Font.Normal }
                }
                Row {
                    anchors.right: parent.right
                    spacing: 14
                    Repeater {
                        model: Weather.days
                        Column {
                            required property var modelData
                            spacing: 5
                            Label { text: modelData.name; color: Theme.dim; font.weight: Font.Normal; anchors.horizontalCenter: parent.horizontalCenter }
                            Icon { name: modelData.icon; size: 22; anchors.horizontalCenter: parent.horizontalCenter }
                            Row { spacing: 4; Label { text: modelData.max + "°" } Label { text: modelData.min + "°"; color: Theme.dim; font.weight: Font.Normal } }
                        }
                    }
                }
            }
        }

        // ── Avisos ────────────────────────────────────────────
        Column {
            width: 390
            spacing: 10
            Item {
                width: parent.width; height: 34
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Avisos"; font.pixelSize: 16; font.weight: Font.DemiBold }
                Row {
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Label { anchors.verticalCenter: parent.verticalCenter; visible: Notices.list.length > 0; text: "Limpiar"; color: Theme.dim; MouseArea { anchors { fill: parent; margins: -6 } cursorShape: Qt.PointingHandCursor; onClicked: Notices.clear() } }
                    IconButton { icon: Notices.silent ? "silent" : "bell"; size: 19; color: Notices.silent ? Theme.pop : Theme.dim; onClicked: Notices.silent = !Notices.silent }
                }
            }
            Label { visible: Notices.list.length === 0; text: Notices.silent ? "Nada pendiente. No molestar está encendido." : "Nada pendiente"; color: Theme.dim; font.weight: Font.Normal }
            ListView {
                width: parent.width
                height: Math.min(contentHeight, 372)
                visible: count > 0
                clip: true
                spacing: 18
                boundsBehavior: Flickable.StopAtBounds
                model: ScriptModel { values: Notices.list }
                delegate: NoticeItem { required property var modelData; notice: modelData; width: ListView.view.width; now: root.now }
                remove: Transition { NumberAnimation { properties: "x"; to: 60; duration: 260; easing.type: Easing.InCubic } NumberAnimation { properties: "opacity"; to: 0; duration: 220 } }
                displaced: Transition { NumberAnimation { properties: "y"; duration: 450; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.silk } }
            }
        }
    }
}
