# Dotfiles · Hyprland estilo Omarchy (CachyOS)

Repositorio *bare* en `~/.dotfiles`: los archivos se quedan en su sitio dentro de `~`.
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
| `.config/hypr/` | Hyprland (Lua), hyprlock, hypridle, scripts (temas, capturas, grabación, menús…) y el tema de SDDM |
| `.config/themes/` | Paletas de los 9 temas y enlaces a sus fondos |
| `.config/waybar/` | Barra superior y sus scripts (clima, visualizador) |
| `.config/swaync/` | Centro de notificaciones |
| `.config/alacritty/`, `.config/fish/`, `.config/nvim/`, `.config/btop/` | Terminal, shell, Neovim (NvChad) y btop |
| `.config/systemd/user/` | Servicios de la sesión (barra, notificaciones, reposo, luz nocturna y OSD): se reinician si fallan |
| `.config/dotfiles/` | Lista de paquetes (`paquetes.txt`) |
| `.github/` | Este README |

No se guardan los archivos que genera el selector de temas (colores de cada app): se recrean al aplicar un tema.
Tampoco los fondos de pantalla (`~/Imágenes/Wallpapers`), solo los enlaces que los asignan a cada tema.

## Restaurar en una instalación nueva de CachyOS

```bash
# 1. Paquetes
sudo pacman -S --needed git
git clone --bare https://github.com/jesshdzz/dotfiles.git ~/.dotfiles
alias dots='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dots checkout            # si se queja de archivos existentes, muévelos y repite
dots config status.showUntrackedFiles no
sudo pacman -S --needed - < ~/.config/dotfiles/paquetes.txt   # los de AUR fallarán: instálalos con paru

# 2. Generar los colores de todas las apps con un tema
~/.config/hypr/scripts/theme-set.sh tokyo-night

# 3. Extras que necesitan sudo (políticas de Brave/Chrome)
~/.config/hypr/scripts/instalar-extras.sh

# 4. Pantalla de inicio de sesión
~/.config/hypr/sddm/sddm-sync.sh

# 5. Suspender al cerrar la tapa aunque haya un monitor externo
sudo mkdir -p /etc/systemd/logind.conf.d
printf '[Login]\nHandleLidSwitchDocked=suspend\n' | sudo tee /etc/systemd/logind.conf.d/lid.conf
sudo systemctl reload systemd-logind
```

Copia también tus fondos a `~/Imágenes/Wallpapers` para que los temas los encuentren.
