pragma Singleton
// Recibe las notificaciones de todas las apps (reemplaza a swaync)
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    property bool silent: false
    property Notification current: null          // la que se muestra en la pastilla del centro
    property Notification waiting: null          // una urgente que otra tapó: vuelve después
    property bool hovered: false                 // con el ratón encima no se va
    property var times: ({})                     // hora de llegada por id
    readonly property var list: [...server.trackedNotifications.values].reverse()

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true
            root.times = Object.assign({}, root.times, { [n.id]: new Date() })
            if (n.lastGeneration) return         // ya se había mostrado antes de recargar la configuración
            if (root.silent && n.urgency !== NotificationUrgency.Critical) return
            const old = root.current
            root.current = n
            if (old !== n) { if (old?.urgency === NotificationUrgency.Critical) root.waiting = old; root.forget(old) }
            timer.interval = n.expireTimeout > 0 ? n.expireTimeout : n.urgency === NotificationUrgency.Low ? 4000 : 6000
            n.urgency === NotificationUrgency.Critical && n.expireTimeout <= 0 ? timer.stop() : timer.restart()
        }
    }
    Timer { id: timer; onTriggered: root.hovered ? restart() : root.hide() }
    Connections { target: root.current; function onClosed() { root.current = root.waiting; root.waiting = null } }

    function hide() { const n = current; current = waiting; waiting = null; forget(n) }
    // Las que piden durar un momento («Tema aplicado») no se guardan en la lista
    function forget(n) { if (n && (n.transient || n.expireTimeout > 0)) n.expire() }
    function clear() { for (const n of list) n.dismiss() }
    function activate(n) {
        const action = n.actions.find(a => a.identifier === "default")
        if (action) action.invoke()
        if (n && !n.resident) n.dismiss()
    }

    function clean(text) {   // algunas apps mandan HTML aunque no se anuncie que se admite
        return text.replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]+>/g, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&").trim()
    }
    function code(n) {       // código de verificación, para poder copiarlo
        const text = clean(n.summary + " " + n.body)
        return /c[oó]digo|code|verifica|otp/i.test(text) ? (/(?:^|[^\d.,-])(\d{4,8})(?![\d.,-]\d|\d)/.exec(text)?.[1] ?? "") : ""
    }
    function ago(n, now) {
        const minutes = Math.floor((now - (times[n?.id] ?? now)) / 60000)
        return minutes < 1 ? "ahora" : minutes < 60 ? `hace ${minutes} min` : minutes < 1440 ? `hace ${Math.floor(minutes / 60)} h` : `hace ${Math.floor(minutes / 1440)} d`
    }
}
