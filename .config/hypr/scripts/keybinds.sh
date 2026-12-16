#!/usr/bin/env bash
# Lista de atajos (SUPER + K)
fuzzel --dmenu --namespace keybinds --prompt "󰌌  " --width 60 --lines 20 <<'LIST' >/dev/null
SUPER + ENTER          Terminal
SUPER + SPACE          Lanzador de apps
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
SUPER + N              Centro de notificaciones
SUPER + CTRL + N       No molestar
SUPER + CTRL + L       Bloquear
SUPER + CTRL + V       Portapapeles
SUPER + SHIFT + SPACE  Ocultar barra
SUPER + SHIFT + R      Recargar config
SUPER + CTRL + SHIFT + SPACE  Selector de temas
SUPER + CTRL + SPACE   Siguiente fondo
IMPR                   Captura de región
SHIFT + IMPR           Captura de ventana
CTRL + IMPR            Captura de pantalla
SUPER + IMPR           Selector de color
ALT + IMPR             Grabar región (otra vez: detener)
ALT + SHIFT + IMPR     Grabar pantalla (otra vez: detener)
ALTGR + A/E/I/O/U/N    á é í ó ú ñ  (SHIFT: mayúsculas)
ALTGR + Y  /  ALTGR + /  ü  ¿
LIST
