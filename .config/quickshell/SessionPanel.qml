// Sesión: las que cierran todo piden confirmar
Cards {
    required property var host
    actions: [
        { icon: "lock", text: "Bloquear", run: () => host.run("loginctl", "lock-session") },
        { icon: "moon", text: "Suspender", run: () => host.run("systemctl", "suspend") },
        { icon: "logout", text: "Salir", sure: true, run: () => host.run("hyprctl", "dispatch", "hl.dsp.exit()") },
        { icon: "restart", text: "Reiniciar", sure: true, run: () => host.run("systemctl", "reboot") },
        { icon: "power", text: "Apagar", sure: true, run: () => host.run("systemctl", "poweroff") }
    ]
}
