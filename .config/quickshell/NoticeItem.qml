// Una notificación, en la lista o en la pastilla. Clic: abrir. Clic derecho: descartar.
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets

Item {
    id: root
    required property Notification notice
    property bool popup: false
    property date now: new Date()
    // Quickshell entrega las rutas como iconos (image://icon//ruta), que salen diminutos
    readonly property string picture: (notice?.image ?? "").replace(/^image:\/\/icon\/(?=\/)/, "file://") || (/^(\/|file:)/.test(notice?.appIcon ?? "") ? notice.appIcon : "")
    readonly property bool wide: photo.status === Image.Ready && photo.implicitWidth > photo.implicitHeight * 1.25
    readonly property string themed: {
        const app = notice?.desktopEntry ? DesktopEntries.heuristicLookup(notice.desktopEntry)?.icon : ""
        return Quickshell.iconPath(notice?.appIcon || app || "", true) || Quickshell.iconPath(app ?? "", true)
    }
    readonly property var buttons: {
        if (!notice) return []
        const all = [...notice.actions].filter(a => a.identifier !== "default" && a.text).map(a => ({ text: a.text, run: () => a.invoke() }))
        const code = Notices.code(notice)
        if (code) all.unshift({ text: "Copiar " + code, run: () => { Quickshell.execDetached(["wl-copy", code]); Notices.hide() } })
        return all.slice(0, 3)
    }
    implicitHeight: Math.max(38, body.implicitHeight)
    height: implicitHeight

    // Solo para saber si es apaisada (una captura) o cuadrada (la foto de un contacto)
    Image { id: photo; visible: false; asynchronous: true; source: root.picture; sourceSize.width: 800 }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => event.button === Qt.RightButton ? root.notice.dismiss() : Notices.activate(root.notice)
    }
    ClippingRectangle {
        id: chip
        width: 38; height: 38; radius: 12
        color: Theme.faint
        Icon {
            anchors.centerIn: parent
            visible: !avatar.visible && !logo.visible
            name: root.notice?.urgency === NotificationUrgency.Critical ? "batteryLow" : root.wide ? "image" : "bell"
            color: root.notice?.urgency === NotificationUrgency.Critical ? Theme.red : Theme.pop
        }
        Image { id: avatar; anchors.fill: parent; visible: root.picture && !root.wide && photo.status === Image.Ready; source: visible ? root.picture : ""; fillMode: Image.PreserveAspectCrop; sourceSize { width: 76; height: 76 } }
        IconImage { id: logo; anchors.centerIn: parent; implicitSize: 24; visible: !avatar.visible && !root.wide && root.themed; source: root.themed }
    }
    Column {
        id: body
        anchors { left: chip.right; leftMargin: 13; right: parent.right }
        spacing: 2
        Item {
            width: parent.width; height: 20
            Label { anchors { left: parent.left; right: side.left; rightMargin: 12 } text: Notices.clean(root.notice?.summary ?? ""); elide: Text.ElideRight; font.weight: Font.DemiBold; maximumLineCount: 1 }
            Item {
                id: side
                anchors.right: parent.right
                width: inline.visible ? inline.width : when.implicitWidth; height: 20
                Label { id: when; visible: !inline.visible; text: root.popup ? root.notice?.appName ?? "" : Notices.ago(root.notice, root.now); color: Theme.dim; font.weight: Font.Normal }
                Row {
                    id: inline
                    visible: !root.popup && area.containsMouse && root.buttons.length > 0
                    spacing: 14
                    Repeater {
                        model: inline.visible ? root.buttons : []
                        Label { required property var modelData; text: modelData.text; color: Theme.pop; MouseArea { anchors { fill: parent; margins: -4 } cursorShape: Qt.PointingHandCursor; onClicked: modelData.run() } }
                    }
                }
            }
        }
        Label { width: parent.width; visible: text; text: Notices.clean(root.notice?.body ?? ""); wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; font.weight: Font.Normal; opacity: 0.92 }
        Loader {
            active: root.wide
            visible: active
            width: parent.width
            height: active ? 102 : 0
            sourceComponent: Item { ClippingRectangle {
                y: 6; width: parent.width; height: 96; radius: 12
                color: Theme.faint
                Image { anchors.fill: parent; source: root.picture; fillMode: Image.PreserveAspectCrop; sourceSize.width: 800 }
            } }
        }
        Row {
            visible: root.popup && root.buttons.length > 0
            topPadding: 6
            spacing: 8
            Repeater {
                model: root.popup ? root.buttons : []
                Rectangle {
                    id: button
                    required property var modelData
                    width: word.implicitWidth + 26; height: 30; radius: 11
                    color: Theme.faint
                    Label { id: word; anchors.centerIn: parent; text: button.modelData.text; color: Theme.pop }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: button.modelData.run() }
                }
            }
        }
    }
    HoverHandler { enabled: root.popup; onHoveredChanged: Notices.hovered = hovered }
    Component.onDestruction: if (popup) Notices.hovered = false
}
