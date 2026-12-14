// Hypr Glass · tema de SDDM a juego con hyprlock (estilo editorial)
import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: config.bg

    // ── Colores y fuentes (theme.conf) ───────────────────────
    readonly property color cBg:   config.bg
    readonly property color cFg:   config.fg
    readonly property color cPop:  config.pop || config.accent
    readonly property color cRed:  config.red
    readonly property color cSoft: Qt.rgba(cFg.r, cFg.g, cFg.b, 0.75)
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

    // ── Fondo con difuminado ligero ──────────────────────────
    Image {
        id: wallpaper
        anchors.fill: parent
        anchors.margins: -60
        source: config.background
        fillMode: Image.PreserveAspectCrop
        visible: false
    }
    MultiEffect {
        anchors.fill: wallpaper
        source: wallpaper
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 48
        blur: 0.7
        brightness: -0.1
    }

    // ── Reloj ────────────────────────────────────────────────
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    // ── Abajo a la izquierda: hora, fecha y contraseña ───────
    Column {
        id: block
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 96; bottomMargin: 80 }
        spacing: 0
        opacity: 0
        Component.onCompleted: { opacity = 1; anchors.bottomMargin = 90 }
        Behavior on opacity { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }

        Text {
            text: Qt.formatTime(root.now, "HH:mm")
            color: root.cFg
            font { family: root.fontUi; pixelSize: 176; weight: Font.ExtraLight }
            height: 168
            verticalAlignment: Text.AlignBottom
            leftPadding: -8
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 0.5; shadowColor: "#99000000"; shadowVerticalOffset: 2 }
        }
        Text {
            text: Qt.locale("es_MX").toString(root.now, "dddd d 'de' MMMM")
            color: root.cSoft
            font { family: root.fontUi; pixelSize: 29 }
            topPadding: 6
            bottomPadding: 28
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 0.4; shadowColor: "#99000000"; shadowVerticalOffset: 2 }
        }

        // Campo de contraseña discreto
        Item {
            id: field
            width: 340; height: 48
            property bool failed: false

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Qt.rgba(0, 0, 0, 0.25)
                border.width: password.activeFocus ? 1.5 : 1
                border.color: field.failed ? root.cRed : (password.text.length ? root.cPop : root.cSoft)
                Behavior on border.color { ColorAnimation { duration: 200 } }
            }

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 22; anchors.rightMargin: 22
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: root.cFg
                selectionColor: root.cPop
                font { family: root.fontUi; pixelSize: 15; letterSpacing: 3 }
                focus: true
                clip: true
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
                onTextChanged: if (text.length) field.failed = false

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !password.text.length
                    text: field.failed ? "Contraseña incorrecta"
                          : (keyboard.capsLock ? "Bloq Mayús activado" : "Contraseña de " + root.realName)
                    color: field.failed ? root.cRed : Qt.rgba(root.cFg.r, root.cFg.g, root.cFg.b, 0.55)
                    font { family: root.fontUi; pixelSize: 15 }
                }
            }

            // Sacudida al fallar
            SequentialAnimation {
                id: shake
                PropertyAnimation { target: field; property: "x"; to: -12; duration: 50 }
                PropertyAnimation { target: field; property: "x"; to: 12;  duration: 70 }
                PropertyAnimation { target: field; property: "x"; to: -7;  duration: 60 }
                PropertyAnimation { target: field; property: "x"; to: 4;   duration: 60 }
                PropertyAnimation { target: field; property: "x"; to: 0;   duration: 50 }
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

    // ── Abajo a la derecha: usuario, sesión y energía (discreto) ─
    Row {
        anchors { right: parent.right; bottom: parent.bottom; rightMargin: 60; bottomMargin: 58 }
        spacing: 26

        component Link: Text {
            id: link
            property alias area: ma
            signal activated()
            color: ma.containsMouse ? root.cPop : root.cSoft
            font { family: root.fontUi; pixelSize: 15 }
            Behavior on color { ColorAnimation { duration: 150 } }
            MouseArea { id: ma; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: link.activated() }
        }

        Link {
            visible: users.count > 1
            text: root.icon(0xF0004) + "  " + root.realName
            font.family: root.fontIcon
            onActivated: root.userIndex = (root.userIndex + 1) % users.count
        }
        Link {
            text: root.icon(0xF0379) + "  " + root.sessionName
            font.family: root.fontIcon
            onActivated: { root.sessionIndex = (root.sessionIndex + 1) % sessions.count; password.forceActiveFocus() }
        }
        Link { visible: sddm.canSuspend;  text: root.icon(0xF04B2); font { family: root.fontIcon; pixelSize: 18 } onActivated: sddm.suspend() }
        Link { visible: sddm.canReboot;   text: root.icon(0xF0709); font { family: root.fontIcon; pixelSize: 18 } onActivated: sddm.reboot() }
        Link { visible: sddm.canPowerOff; text: root.icon(0xF0425); font { family: root.fontIcon; pixelSize: 18 } onActivated: sddm.powerOff() }
    }

    Component.onCompleted: password.forceActiveFocus()
}
