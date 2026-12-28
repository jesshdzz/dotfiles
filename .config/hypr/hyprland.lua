-- ╭──────────────────────────────────────────────────────────╮
-- │  Hyprland 0.57+ (config en Lua) · estilo Omarchy          │
-- │  Tema: Tokyo Night                                        │
-- │  Wiki: https://wiki.hypr.land/configuring/                │
-- ╰──────────────────────────────────────────────────────────╯

------------------
---- PROGRAMAS ----
------------------
local terminal    = "alacritty"
local browser     = "brave-origin"
local fileManager = "nautilus"
local editor      = "code"
local menu        = "fuzzel"
local scripts     = os.getenv("HOME") .. "/.config/hypr/scripts"

-- Colores del tema actual (los reescribe ~/.config/hypr/scripts/theme-set.sh)
-- THEME-START (generado por theme-set.sh, no editar a mano)
local c = { bg = "222436", fg = "c8d3f5", accent = "82aaff", accent2 = "c099ff", inactive = "3b4261", pop = "ff966c", light = false }
-- THEME-END

------------------
---- MONITORES ----
------------------
-- Pantalla del portátil
hl.monitor({ output = "eDP-1",    mode = "1920x1080@144", position = "0x0",    scale = 1 })
-- Monitor externo por HDMI (a la derecha del portátil)
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@144", position = "auto-right", scale = 1 })
-- Cualquier otro monitor
hl.monitor({ output = "",         mode = "preferred",     position = "auto",   scale = 1 })

-- Principal: HDMI (workspaces 2-10). Secundaria: portátil (solo el 1).
-- Sin HDMI conectado, todos se abren en el portátil.
for i = 1, 10 do
    hl.workspace_rule({ workspace = tostring(i), monitor = i == 1 and "eDP-1" or "HDMI-A-1" })
end

-------------------------------
---- VARIABLES DE ENTORNO ----
-------------------------------
hl.env("XCURSOR_THEME", "capitaine-cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3") -- Qt toma los colores del tema desde GTK (gtk.css)
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-------------------
---- AUTOINICIO ----
-------------------
hl.on("hyprland.start", function()
    -- quickshell (la barra), hypridle y hyprsunset son servicios habilitados de systemd (se reinician si fallan).
    -- Se les pasa el entorno para que las apps abiertas desde la barra hereden cursor, Qt, etc.
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE XDG_SESSION_TYPE XDG_SESSION_DESKTOP XCURSOR_THEME XCURSOR_SIZE HYPRCURSOR_SIZE QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME QT_WAYLAND_DISABLE_WINDOWDECORATION ELECTRON_OZONE_PLATFORM_HINT MOZ_ENABLE_WAYLAND SSH_AUTH_SOCK")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("systemctl --user start swayosd")
    hl.exec_cmd(scripts .. "/theme-bg.sh restore")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd(scripts .. "/battery-notify.sh")
    -- El carrusel queda cargado para abrirse al instante
    hl.exec_cmd(scripts .. "/wallpaper-carousel.py --hidden")
end)

---------------------
---- APARIENCIA ----
---------------------
hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = 12,
        border_size = 1,
        col = {
            active_border   = "rgba(" .. (c.pop or c.accent) .. "88)",   -- color de contraste del tema
            inactive_border = "rgba(" .. c.fg .. "14)",
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 14,
        rounding_power = 2.5, -- curva más suave (tipo "squircle")

        active_opacity   = 1.0,
        inactive_opacity = 1.0, -- sin foco también se lee igual (el código suele quedar en el otro monitor)

        dim_special = 0.5, -- oscurece el fondo con el scratchpad abierto

        shadow = {
            enabled      = true,
            range        = 32,
            render_power = 3,
            offset       = "0 8",
            color        = 0x55000000,
        },

        blur = {
            enabled  = true,
            size     = 6,
            passes   = 3,
            vibrancy = 0.25,
            -- Si cambias estos dos, cámbialos también en theme-colors.py: de ellos depende el contraste del código
            contrast   = 0.8916,
            brightness = c.light and 1.0 or 0.82,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        focus_on_activate       = true,
        vrr                     = 2, -- frecuencia variable solo en pantalla completa (la admite el MSI)
    },

    binds = {
        workspace_back_and_forth = true,
    },

    cursor = {
        hide_on_key_press = true,
        default_monitor   = "HDMI-A-1", -- el cursor (y el foco) arranca en la principal
    },

    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})

-- Animaciones: arrancan al instante y frenan despacio, sin rebote
hl.curve("silk",   { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("leave",  { type = "bezier", points = { {0.5, 0},  {0.9, 0.4} } })
hl.curve("gentle", { type = "bezier", points = { {0.4, 0},  {0.2, 1} } })

hl.animation({ leaf = "global",        enabled = true, speed = 6,   bezier = "silk" })
hl.animation({ leaf = "border",        enabled = true, speed = 8,   bezier = "gentle" })
hl.animation({ leaf = "windows",       enabled = true, speed = 6.5, bezier = "silk" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 7,   bezier = "silk",   style = "popin 82%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 2.6, bezier = "leave",  style = "popin 88%" })
hl.animation({ leaf = "fade",          enabled = true, speed = 4,   bezier = "gentle" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 4,   bezier = "gentle" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 2.6, bezier = "gentle" })
hl.animation({ leaf = "layers",        enabled = true, speed = 6,   bezier = "silk" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 6,   bezier = "silk",   style = "popin 90%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 2.2, bezier = "leave",  style = "fade" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 6.5, bezier = "silk",   style = "slidefade 25%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6, bezier = "silk",  style = "slidevert" })

-----------------
---- ENTRADA ----
-----------------
hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "altgr-intl",           -- AltGr + a e i o u n → á é í ó ú ñ
        numlock_by_default = true,

        follow_mouse = 1,
        sensitivity  = 0,
        repeat_rate  = 40,
        repeat_delay = 300,

        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

-- Deslizar 3 dedos en horizontal para cambiar de workspace
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-----------------
---- ATAJOS ----
-----------------
local mod = "SUPER"
local function bind(keys, dsp, opts) hl.bind(keys, dsp, opts) end
local function run(cmd) return hl.dsp.exec_cmd(cmd) end

-- Aplicaciones
bind(mod .. " + RETURN",         run(terminal))
bind(mod .. " + SPACE",          run(menu))
bind(mod .. " + B",              run(browser))
bind(mod .. " + E",              run(fileManager))
bind(mod .. " + SHIFT + E",      run(editor))

-- Apps (SUPER + SHIFT + letra). Si ya están abiertas, se enfocan en lugar de abrir otra.
local function app(key, class, cmd) bind(mod .. " + SHIFT + " .. key, run(scripts .. "/launch-or-focus.sh '" .. class .. "' " .. cmd)) end
app("M", "^spotify$",         "spotify-launcher")              -- Música
app("C", "^google-chrome$",   "google-chrome-stable")          -- Chrome
app("F", "^firefox$",         "firefox")                       -- Firefox
app("O", "onlyoffice",        "onlyoffice-desktopeditors")     -- Office
bind(mod .. " + SHIFT + B",      run(browser .. " --incognito"))                   -- Brave privado
bind(mod .. " + SHIFT + N",      run(terminal .. " -e nvim"))                     -- Neovim
bind(mod .. " + SHIFT + T",      run(scripts .. "/tui-toggle.sh monitor btop"))   -- Monitor del sistema

-- Web apps: ventana propia sin pestañas, con tus sesiones de Brave
local function web(key, url) bind(mod .. " + SHIFT + " .. key, run(scripts .. "/webapp.sh " .. url)) end
web("W", "https://web.whatsapp.com")         -- WhatsApp
web("Y", "https://youtube.com")              -- YouTube
web("A", "https://claude.ai")                -- Claude
web("G", "https://github.com")               -- GitHub
web("D", "https://drive.google.com")         -- Google Drive
web("L", "https://classroom.google.com")     -- Classroom

-- Sistema
bind(mod .. " + ESCAPE",         run(scripts .. "/power-menu.sh"))
bind(mod .. " + CTRL + L",       run("loginctl lock-session"))
bind(mod .. " + ALT + L",        run("loginctl lock-session"))
bind(mod .. " + SHIFT + SPACE",  run(scripts .. "/barra.sh ocultar"))    -- mostrar/ocultar barra
bind(mod .. " + CTRL + W",       run(scripts .. "/tui-toggle.sh wifi nmtui"))          -- Wi-Fi
bind(mod .. " + CTRL + B",       run(scripts .. "/tui-toggle.sh bluetooth bluetui"))   -- Bluetooth
bind(mod .. " + CTRL + A",       run(scripts .. "/tui-toggle.sh audio wiremix"))       -- mezclador de audio
bind(mod .. " + CTRL + V",       run(scripts .. "/clipboard.sh"))       -- historial del portapapeles
bind(mod .. " + SHIFT + R",      hl.dsp.reload_config())
bind(mod .. " + K",              run(scripts .. "/keybinds.sh"))        -- ver atajos
bind(mod .. " + N",              run(scripts .. "/barra.sh avisos"))     -- notificaciones, calendario y música
bind(mod .. " + A",              run(scripts .. "/barra.sh ajustes"))    -- volumen, brillo, conexiones y energía
bind(mod .. " + CTRL + N",       run(scripts .. "/barra.sh silencio"))   -- no molestar
bind(mod .. " + CTRL + SHIFT + SPACE", run(scripts .. "/barra.sh temas")) -- selector de temas
bind(mod .. " + CTRL + SPACE",   run(scripts .. "/theme-bg.sh next"))   -- siguiente fondo
bind(mod .. " + ALT + SPACE",    run("busctl --user call local.hypr.WallpaperCarousel /local/hypr/WallpaperCarousel org.freedesktop.Application Activate 'a{sv}' 0 || " .. scripts .. "/wallpaper-carousel.py")) -- elegir fondo (ya está cargado; si no, se inicia)

-- Ventanas
bind(mod .. " + W",              hl.dsp.window.close())
bind(mod .. " + F",              hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
bind(mod .. " + M",              hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))
bind(mod .. " + T",              hl.dsp.window.float({ action = "toggle" }))
bind(mod .. " + P",              hl.dsp.window.pseudo())
bind(mod .. " + J",              hl.dsp.layout("togglesplit"))
bind(mod .. " + G",              hl.dsp.group.toggle())
bind(mod .. " + ALT + TAB",      hl.dsp.group.next())

-- Mover el foco
bind(mod .. " + LEFT",           hl.dsp.focus({ direction = "left" }))
bind(mod .. " + RIGHT",          hl.dsp.focus({ direction = "right" }))
bind(mod .. " + UP",             hl.dsp.focus({ direction = "up" }))
bind(mod .. " + DOWN",           hl.dsp.focus({ direction = "down" }))

-- Intercambiar ventanas
bind(mod .. " + SHIFT + LEFT",   hl.dsp.window.swap({ direction = "left" }))
bind(mod .. " + SHIFT + RIGHT",  hl.dsp.window.swap({ direction = "right" }))
bind(mod .. " + SHIFT + UP",     hl.dsp.window.swap({ direction = "up" }))
bind(mod .. " + SHIFT + DOWN",   hl.dsp.window.swap({ direction = "down" }))

-- Redimensionar
bind(mod .. " + MINUS",          hl.dsp.window.resize({ x = -100, y = 0,    relative = true }), { repeating = true })
bind(mod .. " + EQUAL",          hl.dsp.window.resize({ x = 100,  y = 0,    relative = true }), { repeating = true })
bind(mod .. " + SHIFT + MINUS",  hl.dsp.window.resize({ x = 0,    y = -100, relative = true }), { repeating = true })
bind(mod .. " + SHIFT + EQUAL",  hl.dsp.window.resize({ x = 0,    y = 100,  relative = true }), { repeating = true })

-- Workspaces 1-10 (SUPER + 1..0) y mover ventana (SUPER + SHIFT + 1..0)
for i = 1, 10 do
    local key = i % 10
    bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
bind(mod .. " + TAB",            hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + SHIFT + TAB",    hl.dsp.focus({ workspace = "e-1" }))
bind(mod .. " + mouse_down",     hl.dsp.focus({ workspace = "e+1" }))
bind(mod .. " + mouse_up",       hl.dsp.focus({ workspace = "e-1" }))

-- Scratchpad
bind(mod .. " + S",              hl.dsp.workspace.toggle_special("scratchpad"))
bind(mod .. " + SHIFT + S",      hl.dsp.window.move({ workspace = "special:scratchpad" }))

-- Mover/redimensionar con el ratón
bind(mod .. " + mouse:272",      hl.dsp.window.drag(),   { mouse = true })
bind(mod .. " + mouse:273",      hl.dsp.window.resize(), { mouse = true })

-- Capturas y grabación
bind(mod .. " + C",              run(scripts .. "/capture-menu.sh"))        -- menú: región, ventana, monitor, grabar, color
bind(mod .. " + CTRL + C",       run(scripts .. "/screenshot.sh region"))
bind("PRINT",                    run(scripts .. "/screenshot.sh region"))   -- teclado del portátil
bind(mod .. " + ALT + C",        run(scripts .. "/screenrecord.sh region")) -- el mismo atajo la detiene

-- Volumen y brillo (con indicador en pantalla de SwayOSD)
bind("XF86AudioRaiseVolume",  run("swayosd-client --output-volume raise"),       { locked = true, repeating = true })
bind("XF86AudioLowerVolume",  run("swayosd-client --output-volume lower"),       { locked = true, repeating = true })
bind("XF86AudioMute",         run("swayosd-client --output-volume mute-toggle"), { locked = true })
bind("XF86AudioMicMute",      run("swayosd-client --input-volume mute-toggle"),  { locked = true })
bind("XF86MonBrightnessUp",   run(scripts .. "/brightness.sh raise"),          { locked = true, repeating = true })
bind("XF86MonBrightnessDown", run(scripts .. "/brightness.sh lower"),          { locked = true, repeating = true })

-- Multimedia
bind("XF86AudioNext",  run("playerctl next"),       { locked = true })
bind("XF86AudioPrev",  run("playerctl previous"),   { locked = true })
bind("XF86AudioPlay",  run("playerctl play-pause"), { locked = true })
bind("XF86AudioPause", run("playerctl play-pause"), { locked = true })

-----------------------------
---- REGLAS DE VENTANAS ----
-----------------------------
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Diálogos y utilidades que se ven mejor flotando
hl.window_rule({
    name  = "float-utilities",
    match = { class = "^(nm-connection-editor|org.gnome.Calculator|xdg-desktop-portal-gtk|hyprland-share-picker)$" },
    float = true,
    size  = "900 600",
})

-- Apps de terminal que se abren desde la barra (tui-toggle.sh): flotantes y centradas
hl.window_rule({
    name  = "float-tui",
    match = { class = "^tui-.*$" },
    float = true,
    size  = "1000 640",
})

-- Scratchpad: márgenes amplios, para que se vea encima de lo demás
hl.workspace_rule({
    workspace = "special:scratchpad",
    gaps_out  = { top = 60, right = 100, bottom = 60, left = 100 },
})
-- Scratchpad: borde grueso en el color secundario del tema, para distinguirlo del resto
hl.window_rule({
    name  = "scratchpad-active",
    match = { workspace = "special:scratchpad", focus = true },
    border_color = "rgba(" .. c.accent2 .. "ff)",
    border_size  = 4,
})
hl.window_rule({
    name  = "scratchpad-inactive",
    match = { workspace = "special:scratchpad", focus = false },
    border_color = "rgba(" .. c.accent2 .. "77)",
    border_size  = 4,
})

-- El vídeo en pantalla completa no debe apagar la pantalla
hl.window_rule({
    name  = "idle-inhibit-fullscreen",
    match = { class = ".*" },
    idle_inhibit = "fullscreen",
})

-- ── Capas: barra, menús y notificaciones ──────────────────────────────
-- Estilos posibles: "slide top|bottom|left|right", "popin 80%", "fade"
local function layer(name, ns, anim, extra)
    local spec = { name = name, match = { namespace = ns }, blur = true, ignore_alpha = 0.2, animation = anim }
    for k, v in pairs(extra or {}) do spec[k] = v end
    hl.layer_rule(spec)
end
layer("waybar",        "^waybar$",        "slide top",   { ignore_alpha = 0.6 })  -- desenfoque solo dentro de las cápsulas
layer("barra",         "^barra$",         "fade",        { ignore_alpha = 0.3, no_anim = true, xray = true })  -- Quickshell. xray: usa el fondo ya desenfocado; sin eso, una ventana tan alta gasta mucha gráfica
layer("launcher",      "^launcher$",      "popin 85%",   { dim_around = true })  -- SUPER + SPACE
layer("power-menu",    "^power-menu$",    "slide top",   { dim_around = true })  -- SUPER + ESC
layer("theme-menu",    "^theme-menu$",    "slide left",  { dim_around = true })  -- SUPER + CTRL + SHIFT + SPACE
layer("clipboard",     "^clipboard$",     "popin 90%",   { dim_around = true })  -- SUPER + CTRL + V
layer("capture-menu",  "^capture-menu$",  "slide top",   { dim_around = true })  -- SUPER + C
layer("keybinds",      "^keybinds$",      "fade",        { dim_around = true })  -- SUPER + K
layer("swaync-cc",     "^swaync-control-center$",     "slide right", { ignore_alpha = 0.6 })  -- SUPER + N
layer("calendar",      "^calendar$",      "slide top",   { ignore_alpha = 0.6 })  -- calendario de la barra de respaldo (Waybar)
layer("wallpapers",    "^wallpaper-carousel$", "fade")  -- SUPER + ALT + SPACE
layer("swaync-popups", "^swaync-notification-window$", "slide right", { ignore_alpha = 0.6 })
layer("swayosd",       "^swayosd$",       "popin 90%")
-- Selector de capturas: sin animación, para que su velo no salga en la imagen
hl.layer_rule({ name = "capture-pick", match = { namespace = "^selection$" }, no_anim = true })
