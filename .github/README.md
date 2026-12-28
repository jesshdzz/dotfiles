# Dotfiles · Hyprland en CachyOS

Un escritorio que toma sus colores del fondo de pantalla: barra de pastillas que se transforman en paneles (Quickshell), ventanas de vidrio, 12 temas y un bloqueo como las tarjetas de título de Evangelion.

![Escritorio con el tema Tokyo Night: terminal, btop y código sobre un café de noche](capturas/escritorio.jpg)

| Temas y sus fondos | Mapa de workspaces |
|---|---|
| ![Selector de temas con un fondo representativo de cada uno](capturas/temas.jpg) | ![Los diez workspaces en miniatura con sus ventanas](capturas/mapa.jpg) |
| **Avisos, calendario, clima y música** | **Ajustes rápidos** |
| ![Panel de avisos con música y calendario](capturas/avisos.jpg) | ![Panel de ajustes con volumen, brillo y estado del equipo](capturas/ajustes.jpg) |
| **Buscador** | **Bloqueo** |
| ![Buscador de aplicaciones y acciones](capturas/buscador.jpg) | ![Pantalla de bloqueo como tarjeta de título de Evangelion](capturas/bloqueo.jpg) |

Cada tema cambia la barra, las ventanas, la terminal y las aplicaciones:

| Catppuccin | Catppuccin Latte |
|---|---|
| ![El mismo escritorio con Catppuccin](capturas/tema-catppuccin.jpg) | ![El mismo escritorio con Catppuccin Latte](capturas/tema-latte.jpg) |
| **Gruvbox** | **Nothing** |
| ![El mismo escritorio con Gruvbox](capturas/tema-gruvbox.jpg) | ![El mismo escritorio con Nothing](capturas/tema-nothing.jpg) |

## Atajos

| Atajo | Qué abre |
|---|---|
| `SUPER + ESPACIO` | Buscar aplicaciones, ventanas y acciones, o calcular |
| `SUPER + D` | Mapa de workspaces: arrastra ventanas entre ellos |
| `SUPER + N` | Avisos, calendario, clima y música |
| `SUPER + A` | Ajustes rápidos y estado del equipo |
| `SUPER + CTRL + SHIFT + ESPACIO` | Temas y sus fondos |
| `SUPER + ALT + ESPACIO` | Lo mismo, empezando por los fondos |
| `SUPER + C` | Capturar o grabar |
| `SUPER + ESC` | Bloquear, suspender, apagar… |
| `SUPER + CTRL + ESPACIO` | Siguiente fondo |
| `SUPER + K` | Todos los atajos |

## Cómo se maneja el repositorio


Es un repositorio *bare* en `~/.dotfiles`: los archivos se quedan en su sitio dentro de `~`.
Se maneja con el comando `dots`, igual que `git`:

```fish
dots status                 # qué cambió
dots add ~/.config/...      # añadir un archivo nuevo
dots commit -am "mensaje"   # guardar los cambios de lo que ya se sigue
dots log --oneline          # historial
dots diff                   # ver cambios
dots restore <archivo>      # deshacer cambios de un archivo
```

`dots status` solo muestra archivos que ya se siguen (los demás de `~` se ignoran).

## Qué contiene

| Carpeta | Qué es |
|---|---|
| `.config/hypr/` | Hyprland (Lua), hyprlock, hypridle, scripts (temas, carrusel de fondos, capturas, grabación, menús…) y el tema de SDDM |
| `.config/themes/` | Paletas de los 12 temas y enlaces a sus fondos. «Del fondo» saca la suya de la imagen (`theme-colors.py`). Tras cambiar una paleta, `test-theme-colors.py` comprueba que el código se lea |
| `Imágenes/Wallpapers/` | Fondos de pantalla (unos 130 MB). Parte viene de [rose-pine/wallpapers](https://github.com/rose-pine/wallpapers), [nordic-wallpapers](https://github.com/linuxdotexe/nordic-wallpapers), [catppuccin-wallpapers](https://github.com/zhichaoh/catppuccin-wallpapers) y [tokyo-night/wallpapers](https://github.com/tokyo-night/wallpapers) |
| `.local/share/fonts/`, `.config/fontconfig/` | Rubik, la letra de la barra, y Doto, la de la hora del tema Nothing (ambas con licencia OFL) |
| `.config/quickshell/` | Barra de pastillas, paneles y notificaciones. `barra.sh waybar` vuelve a lo anterior; si Quickshell falla varias veces seguidas, vuelve solo |
| `.config/waybar/` | Barra de respaldo y sus scripts (clima, música, visualizador, calendario) |
| `.config/swaync/` | Centro de notificaciones de respaldo |
| `.config/alacritty/`, `.config/fish/`, `.config/nvim/`, `.config/btop/` | Terminal, shell, Neovim (NvChad) y btop |
| `.config/systemd/user/` | Servicios de la sesión (barra, notificaciones, reposo, luz nocturna y OSD): se reinician si fallan |
| `.config/dotfiles/` | Lista de paquetes (`paquetes.txt`) |
| `.github/` | Este README |

No se guardan los archivos que genera el selector de temas (colores de cada app): se recrean al aplicar un tema.

## Restaurar en una instalación nueva de CachyOS

```bash
# 1. Paquetes
sudo pacman -S --needed git
git clone --bare https://github.com/jesshdzz/dotfiles.git ~/.dotfiles
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dots checkout            # si se queja de archivos existentes, muévelos y repite
dots config status.showUntrackedFiles no
sudo pacman -S --needed - < ~/.config/dotfiles/paquetes.txt   # los de AUR fallarán: instálalos con paru

# 2. Generar los colores de todas las apps con un tema y activar la barra (ya dentro de Hyprland)
~/.config/hypr/scripts/theme-set.sh tokyo-night
systemctl --user daemon-reload
~/.config/hypr/scripts/barra.sh quickshell

# 3. Extras que necesitan sudo (políticas de Brave/Chrome)
~/.config/hypr/scripts/instalar-extras.sh

# 4. Pantalla de inicio de sesión
~/.config/hypr/sddm/sddm-sync.sh

# 5. Suspender al cerrar la tapa aunque haya un monitor externo
sudo mkdir -p /etc/systemd/logind.conf.d
printf '[Login]\nHandleLidSwitchDocked=suspend\n' | sudo tee /etc/systemd/logind.conf.d/lid.conf
sudo systemctl reload systemd-logind
```
