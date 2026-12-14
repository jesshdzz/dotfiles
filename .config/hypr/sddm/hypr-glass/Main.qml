// Hypr Glass · tema de SDDM a juego con hyprlock
import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: config.bg

    // ── Colores y fuentes (theme.conf) ───────────────────────
    readonly property color cBg:      config.bg
    readonly property color cFg:      config.fg
    readonly property color cDim:     config.dim
    readonly property color cAccent:  config.accent
    readonly property color cAccent2: config.accent2
    readonly property color cRed:     config.red
    readonly property string fontUi:   "Adwaita Sans"
    readonly property string fontIcon: "CaskaydiaMono Nerd Font"
    function icon(cp) { return String.fromCodePoint(cp) }

    // ── Usuarios y sesiones ──────────────────────────────────
    ListModel { id: users }
    ListModel { id: sessions }
    Repeater {
        model: userModel
        delegate: Item { Component.onCompleted: users.append({ uname: model.name, real: model.realName || model.name }) }
    }
    Repeater {
        model: sessionModel
        delegate: Item { Component.onCompleted: sessions.append({ sname: model.name }) }
    }
    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    readonly property string userName: users.count ? users.get(userIndex).uname : ""
    readonly property string realName: users.count ? users.get(userIndex).real.split(" ")[0] : ""
    readonly property string sessionName: sessions.count ? sessions.get(sessionIndex).sname : ""

    // ── Fondo desenfocado ────────────────────────────────────
    Image {
        id: wallpaper
        anchors.fill: parent
        anchors.margins: -100
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        visible: false
    }
    MultiEffect {
        anchors.fill: wallpaper
        source: wallpaper
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 64
        blur: 1.0
        brightness: -0.12
        saturation: 0.15
    }
    Rectangle {      // degradado oscuro hacia abajo
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.10) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.55) }
        }
    }

    // ── Reloj ────────────────────────────────────────────────
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    function greeting() {
        var h = now.getHours()
        return h < 12 ? "Buenos días" : (h < 19 ? "Buenas tardes" : "Buenas noches")
    }

    Column {
        id: center
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        spacing: 0
        opacity: 0
        Component.onCompleted: { opacity = 1; anchors.verticalCenterOffset = -60 }
        Behavior on opacity { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
        Behavior on anchors.verticalCenterOffset { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.locale("es_MX").toString(root.now, "dddd · d 'de' MMMM").toUpperCase()
            color: root.cAccent
            font { family: root.fontUi; pixelSize: 20; weight: Font.Bold; letterSpacing: 1.5 }
            bottomPadding: 6
        }
        Text {
            id: hours
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH")
            color: root.cAccent
            font { family: root.fontUi; pixelSize: 210; weight: Font.Black }
            height: 175
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "mm")
            color: root.cFg
            font { family: root.fontUi; pixelSize: 210; weight: Font.Black }
            height: 175
            verticalAlignment: Text.AlignVCenter
        }
        Item { width: 1; height: 28 }

        // Saludo + selector de usuario (clic para cambiar si hay varios)
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.greeting() + ", " + root.realName
            color: Qt.rgba(root.cFg.r, root.cFg.g, root.cFg.b, 0.8)
            font { family: root.fontUi; pixelSize: 24; weight: Font.Medium }
            MouseArea {
                anchors.fill: parent
                enabled: users.count > 1
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: root.userIndex = (root.userIndex + 1) % users.count
            }
        }
        Item { width: 1; height: 22 }

        // ── Contraseña ───────────────────────────────────────
        Item {
            id: field
            anchors.horizontalCenter: parent.horizontalCenter
            width: 380; height: 58
            property bool failed: false

            Rectangle {      // borde con degradado
                anchors.fill: parent
                radius: height / 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: field.failed ? root.cRed : root.cAccent }
                    GradientStop { position: 1.0; color: field.failed ? root.cRed : root.cAccent2 }
                }
                opacity: password.activeFocus ? 1 : 0.7
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: height / 2
                color: Qt.rgba(root.cBg.r, root.cBg.g, root.cBg.b, 0.82)
            }

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 28; anchors.rightMargin: 58
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: root.cFg
                selectionColor: root.cAccent
                font { family: root.fontUi; pixelSize: 18; letterSpacing: 3 }
                focus: true
                clip: true
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
                onTextChanged: if (text.length) field.failed = false

                Text {
                    anchors.centerIn: parent
                    visible: !password.text.length
                    text: field.failed ? "Contraseña incorrecta" : (keyboard.capsLock ? "Bloq Mayús activado" : "Contraseña…")
                    color: field.failed ? root.cRed : Qt.rgba(root.cFg.r, root.cFg.g, root.cFg.b, 0.5)
                    font { family: root.fontUi; pixelSize: 17; italic: true }
                }
            }

            // Botón de entrar
            Rectangle {
                id: go
                width: 44; height: 44; radius: 22
                anchors.right: parent.right; anchors.rightMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: root.cAccent }
                    GradientStop { position: 1.0; color: root.cAccent2 }
                }
                scale: goMouse.pressed ? 0.9 : (goMouse.containsMouse ? 1.08 : 1)
                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                Text {
                    anchors.centerIn: parent
                    text: root.icon(0xF0054)          // flecha
                    color: root.cBg
                    font { family: root.fontIcon; pixelSize: 22 }
                }
                MouseArea { id: goMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.doLogin() }
            }

            // Sacudida al fallar
            SequentialAnimation {
                id: shake
                loops: 1
                PropertyAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -14; duration: 50 }
                PropertyAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 14;  duration: 70 }
                PropertyAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -9;  duration: 60 }
                PropertyAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 6;   duration: 60 }
                PropertyAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0;   duration: 50 }
            }
        }
    }

    function doLogin() {
        if (!password.text.length) return
        sddm.login(root.userName, password.text, root.sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            password.text = ""
            field.failed = true
            shake.start()
            password.forceActiveFocus()
        }
    }

    // ── Abajo a la izquierda: sesión (clic para cambiar) ─────
    Rectangle {
        id: sessionPill
        anchors { left: parent.left; bottom: parent.bottom; margins: 36 }
        height: 44; radius: 22
        width: sessionRow.implicitWidth + 36
        color: sessionMouse.containsMouse ? Qt.rgba(root.cFg.r, root.cFg.g, root.cFg.b, 0.12) : Qt.rgba(root.cBg.r, root.cBg.g, root.cBg.b, 0.55)
        Behavior on color { ColorAnimation { duration: 200 } }
        Row {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 10
            Text { text: root.icon(0xF0379); color: root.cAccent; font { family: root.fontIcon; pixelSize: 18 } anchors.verticalCenter: parent.verticalCenter }
            Text { text: root.sessionName; color: root.cFg; font { family: root.fontUi; pixelSize: 15; weight: Font.Medium } anchors.verticalCenter: parent.verticalCenter }
            Text { visible: sessions.count > 1; text: root.icon(0xF0140); color: root.cDim; font { family: root.fontIcon; pixelSize: 16 } anchors.verticalCenter: parent.verticalCenter }
        }
        MouseArea {
            id: sessionMouse
            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onClicked: { root.sessionIndex = (root.sessionIndex + 1) % sessions.count; password.forceActiveFocus() }
        }
    }

    // ── Abajo a la derecha: energía ──────────────────────────
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 36 }
        spacing: 12
        Repeater {
            model: [
                { glyph: 0xF04B2, tip: "Suspender", act: "suspend",  can: sddm.canSuspend,  col: "accent" },
                { glyph: 0xF0709, tip: "Reiniciar", act: "reboot",   can: sddm.canReboot,   col: "accent2" },
                { glyph: 0xF0425, tip: "Apagar",    act: "poweroff", can: sddm.canPowerOff, col: "red" }
            ]
            delegate: Rectangle {
                visible: modelData.can
                width: 44; height: 44; radius: 22
                color: btn.containsMouse ? Qt.rgba(root.cFg.r, root.cFg.g, root.cFg.b, 0.14) : Qt.rgba(root.cBg.r, root.cBg.g, root.cBg.b, 0.55)
                Behavior on color { ColorAnimation { duration: 200 } }
                scale: btn.pressed ? 0.9 : 1
                Behavior on scale { NumberAnimation { duration: 120 } }
                Text {
                    anchors.centerIn: parent
                    text: root.icon(modelData.glyph)
                    color: modelData.col === "red" ? root.cRed : (modelData.col === "accent2" ? root.cAccent2 : root.cAccent)
                    font { family: root.fontIcon; pixelSize: 20 }
                }
                MouseArea {
                    id: btn
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.act === "suspend") sddm.suspend()
                        else if (modelData.act === "reboot") sddm.reboot()
                        else sddm.powerOff()
                    }
                }
            }
        }
    }

    // ── Bloq Mayús ───────────────────────────────────────────
    Text {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 46 }
        visible: keyboard.capsLock
        text: root.icon(0xF0632) + "  Bloq Mayús"
        color: root.cAccent2
        font { family: root.fontIcon; pixelSize: 15 }
    }

    Component.onCompleted: password.forceActiveFocus()
}
