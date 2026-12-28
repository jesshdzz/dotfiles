#!/usr/bin/env bash
# Lista de atajos (SUPER + K). Con «lista» solo la escribe: así la lee la barra.
show() { if [[ "${1:-}" == lista ]]; then cat; else fuzzel --dmenu --namespace keybinds --prompt "󰌌  " --width 60 --lines 20 >/dev/null; fi; }
show "$@" <<'LIST'
SUPER + ENTER          Terminal
SUPER + SPACE          Buscar aplicaciones, ventanas y acciones, o calcular
SUPER + D              Mapa de workspaces
SUPER + B              Navegador
SUPER + E              Archivos
SUPER + SHIFT + E      VS Code
SUPER + SHIFT + B      Brave privado
SUPER + SHIFT + M      Spotify
SUPER + SHIFT + C      Chrome
SUPER + SHIFT + F      Firefox
SUPER + SHIFT + O      OnlyOffice
SUPER + SHIFT + N      Neovim
SUPER + SHIFT + T      btop (monitor)
SUPER + SHIFT + W      WhatsApp
SUPER + SHIFT + Y      YouTube
SUPER + SHIFT + A      Claude
SUPER + SHIFT + G      GitHub
SUPER + SHIFT + D      Google Drive
SUPER + SHIFT + L      Classroom
SUPER + W              Cerrar ventana
SUPER + F              Pantalla completa
SUPER + M              Maximizar
SUPER + T              Flotante / mosaico
SUPER + J              Cambiar división
SUPER + G              Agrupar en pestañas
SUPER + Flechas        Mover el foco
SUPER + SHIFT + Flechas  Intercambiar ventanas
SUPER + - / =          Ancho  (SHIFT: alto)
SUPER + 1..0           Ir a workspace
SUPER + SHIFT + 1..0   Mover ventana a workspace
SUPER + TAB            Siguiente workspace
SUPER + S              Scratchpad
SUPER + ESC            Menú de sesión
SUPER + N              Avisos, calendario y música
SUPER + A              Ajustes rápidos
SUPER + CTRL + N       No molestar
SUPER + CTRL + L       Bloquear
SUPER + CTRL + V       Portapapeles
SUPER + CTRL + W       Wi-Fi
SUPER + CTRL + B       Bluetooth
SUPER + CTRL + A       Mezclador de audio
SUPER + SHIFT + SPACE  Ocultar barra
SUPER + SHIFT + R      Recargar config
SUPER + CTRL + SHIFT + SPACE  Temas y fondos
SUPER + CTRL + SPACE   Siguiente fondo
SUPER + ALT + SPACE    Elegir fondo
SUPER + C              Menú de captura y grabación
SUPER + CTRL + C       Captura de región (también IMPR)
SUPER + ALT + C        Grabar región (otra vez: detener)
ALTGR + A/E/I/O/U/N    á é í ó ú ñ  (SHIFT: mayúsculas)
ALTGR + Y              ü
ALTGR + /              ¿
LIST
