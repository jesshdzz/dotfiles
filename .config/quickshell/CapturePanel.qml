// Capturas arriba y grabaciones abajo
Cards {
    id: root
    required property var host
    columns: 4
    // El selector espera a que el panel termine de cerrarse: si no, saldría en la imagen
    function later(command) { host.run("sh", "-c", 'sleep 0.75; exec "$0" "$@"', ...command) }
    readonly property var stop: ({ icon: "stop", text: "Detener", color: Theme.red, run: () => host.script("screenrecord.sh") })
    readonly property var record: [["crop", "Región", "region"], ["window", "Ventana", "window"], ["monitor", "Monitor", "output"]]
    actions: [
        ...record.map(([icon, text, what]) => ({ icon, text, run: () => later([Theme.scripts + "/screenshot.sh", what]) })),
        { icon: "colorize", text: "Copiar color", run: () => later(["hyprpicker", "-a"]) },
        ...(SystemInfo.recording ? [stop] : record.map(([icon, text, what]) => ({ icon: "record", text: "Grabar " + text.toLowerCase(), run: () => later([Theme.scripts + "/screenrecord.sh", what]) })))
    ]
}
