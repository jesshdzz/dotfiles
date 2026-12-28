// Inicio de sesión como tarjeta de título de Evangelion, a juego con hyprlock.conf
import QtQuick

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "black"
    readonly property color paper: "#f1ede4"
    readonly property color red: "#e3261c"
    readonly property color amber: "#f6920a"
    readonly property real unit: height / 1080      // las medidas están pensadas para 1080p

    // ── Usuarios y sesiones ──
    ListModel { id: users }
    ListModel { id: sessions }
    Repeater { model: userModel; delegate: Item { Component.onCompleted: users.append({ uname: model.name, real: model.realName || model.name }) } }
    Repeater { model: sessionModel; delegate: Item { Component.onCompleted: sessions.append({ sname: model.name }) } }
    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)

    // ── Fecha con letras ──
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    readonly property var numbers: ["", "primero", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez", "once", "doce", "trece", "catorce", "quince", "dieciséis", "diecisiete", "dieciocho", "diecinueve",
        "veinte", "veintiuno", "veintidós", "veintitrés", "veinticuatro", "veinticinco", "veintiséis", "veintisiete", "veintiocho", "veintinueve", "treinta", "treinta y uno"]
    readonly property string weekday: { const d = Qt.locale("es_MX").toString(now, "dddd"); return d[0].toUpperCase() + d.slice(1) }
    readonly property int episode: Math.round((Date.UTC(now.getFullYear(), now.getMonth(), now.getDate()) - Date.UTC(now.getFullYear(), 0, 0)) / 86400000)

    // La misma letra del bloqueo: Noto Serif CJK Black estrechada
    component Title: Text {
        property real size
        property bool fromRight: false
        color: root.paper
        renderType: Text.CurveRendering      // a este tamaño, la normal deja aristas en las curvas
        font { family: "Noto Serif CJK JP"; weight: Font.Black; pixelSize: size * root.unit }
        transform: Scale { xScale: 0.62; origin.x: fromRight ? width : 0 }
    }
    Title { x: 110 * root.unit; y: 11 * root.unit; size: 266; text: root.weekday }
    Title { x: 110 * root.unit; y: 332 * root.unit; size: 149; text: root.numbers[root.now.getDate()] }
    Title { x: 110 * root.unit; y: 492 * root.unit; size: 149; text: Qt.locale("es_MX").toString(root.now, "'de' MMMM") }
    Title { fromRight: true; anchors { right: parent.right; rightMargin: 110 * root.unit } y: 546 * root.unit; size: 400; text: Qt.formatTime(root.now, "HH:mm") }
    Title { x: 114 * root.unit; y: 880 * root.unit; size: 44; text: "Episodio " + root.episode + (users.count > 1 ? "     " + users.get(root.userIndex).real : "") }

    // ── Contraseña ──
    component Small: Text { color: root.red; font { family: "Open Sans Condensed ExtraBold"; weight: Font.ExtraBold; pixelSize: 21 * root.unit } }
    Rectangle {
        id: field
        property bool failed: false
        property bool checking: false
        x: 114 * root.unit; y: 952 * root.unit
        width: 474 * root.unit; height: 58 * root.unit
        color: "black"
        border { width: 2; color: checking || keyboard.capsLock ? root.amber : root.red }
        TextInput {
            id: password
            anchors { fill: parent; leftMargin: 18 * root.unit; rightMargin: 18 * root.unit }
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            passwordCharacter: "■"
            color: root.red
            selectionColor: root.amber
            font { family: "Noto Sans CJK JP"; pixelSize: 26 * root.unit }
            focus: true
            clip: true
            readOnly: field.checking
            cursorDelegate: Item {}
            onTextChanged: if (text) field.failed = false
            Keys.onReturnPressed: root.login()
            Keys.onEnterPressed: root.login()
        }
        Small {
            anchors { left: parent.left; leftMargin: 28 * root.unit; verticalCenter: parent.verticalCenter }
            visible: !password.text
            text: field.failed ? "Contraseña incorrecta" : keyboard.capsLock ? "Bloq Mayús activado" : "Contraseña █"
        }
    }
    function login() {
        if (!password.text || field.checking) return
        field.checking = true
        sddm.login(users.get(userIndex).uname, password.text, sessionIndex)
    }
    Connections {
        target: sddm
        function onLoginFailed() { field.checking = false; password.text = ""; field.failed = true; password.forceActiveFocus() }
    }

    Timer { running: field.checking; interval: 15000; onTriggered: field.checking = false }   // si nadie contesta, se puede volver a intentar

    // ── Sesión y energía ──
    Row {
        anchors { right: parent.right; rightMargin: 110 * root.unit; top: parent.top; topMargin: 74 * root.unit }
        spacing: 34 * root.unit
        component Link: Small {
            signal activated
            color: area.containsMouse ? root.red : root.paper
            MouseArea { id: area; anchors { fill: parent; margins: -10 } hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { parent.activated(); password.forceActiveFocus() } }
        }
        Link { visible: users.count > 1; text: "Cambiar usuario"; onActivated: root.userIndex = (root.userIndex + 1) % users.count }
        Link { visible: sessions.count > 1; text: sessions.count ? sessions.get(root.sessionIndex).sname : ""; onActivated: root.sessionIndex = (root.sessionIndex + 1) % sessions.count }
        Link { visible: sddm.canSuspend; text: "Suspender"; onActivated: sddm.suspend() }
        Link { visible: sddm.canReboot; text: "Reiniciar"; onActivated: sddm.reboot() }
        Link { visible: sddm.canPowerOff; text: "Apagar"; onActivated: sddm.powerOff() }
    }
}
