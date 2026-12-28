#!/usr/bin/env bash
# Aplica un tema: theme-set.sh <tema> [fondo]   (sin fondo, el primero del tema)
# El tema «fondo» saca sus colores de la imagen; sin fondo, usa la que ya esté puesta.
# Los temas viven en ~/.config/themes/<tema>/ (archivo «colors» + carpeta «backgrounds»).
set -euo pipefail

THEMES="$HOME/.config/themes"
theme="${1:-}"
if [[ -z "$theme" || ! -f "$THEMES/$theme/colors" ]]; then
  echo "Uso: theme-set.sh <tema>   Temas: $(ls "$THEMES" | grep -v '^current' | tr '\n' ' ')" >&2
  exit 1
fi

# En una instalación nueva varias de estas carpetas todavía no existen
mkdir -p "$HOME"/.config/{alacritty,btop/themes,fuzzel,gtk-3.0,gtk-4.0,swaync,swayosd,waybar}

scripts="$HOME/.config/hypr/scripts"
wall="${2:-}"
only=()   # imágenes que cuentan para el contraste: todas las del tema o, en «Del fondo», solo la suya
if [[ "$theme" == fondo ]]; then
  [[ -f "$wall" ]] || wall=$(readlink -e "$THEMES/current-background") || wall=$(find -L "$THEMES/fondo/backgrounds" -type f -iname '*.jpg' | sort | head -1)
  if ! palette=$("$scripts/theme-colors.py" fondo "$wall"); then   # imagen dañada: no se toca nada
    notify-send "No pude leer esa imagen" "$(basename "$wall")"
    exit 1
  fi
  printf '%s\n' "$palette" > "$THEMES/fondo/colors"
  only=("$wall")
fi

# current-colors: la paleta del tema con los colores corregidos para leerse sobre el vidrio. De ahí leen las apps.
{ cat "$THEMES/$theme/colors"; "$scripts/theme-colors.py" legible "$THEMES/$theme" "${only[@]}"; } > "$THEMES/current-colors.tmp"
mv "$THEMES/current-colors.tmp" "$THEMES/current-colors"
# shellcheck disable=SC1091
source "$THEMES/current-colors"
ln -sfn "$THEMES/$theme" "$THEMES/current"
if [[ "$mode" == light ]]; then light=true; else light=false; fi

# Color de contraste (si el tema no lo define, se usa el acento)
pop="${pop:-$accent}"
if [[ -z "${pop_fg:-}" ]]; then
  if [[ "$mode" == light ]]; then pop_fg="$fg"; else pop_fg="$bg"; fi
fi

# Colores en formato rgb para los CSS con transparencia
rgb() { printf '%d, %d, %d' "0x${1:0:2}" "0x${1:2:2}" "0x${1:4:2}"; }

############################
# Hyprland (bordes)
############################
hypr="$HOME/.config/hypr/hyprland.lua"
block=$(cat <<EOF
-- THEME-START (generado por theme-set.sh, no editar a mano)
local c = { bg = "$bg", fg = "$fg", accent = "$accent", accent2 = "$accent2", inactive = "$inactive", pop = "$pop", light = $light }
-- THEME-END
EOF
)
awk -v block="$block" '
  /^-- THEME-START/ { print block; skip=1; next }
  /^-- THEME-END/   { skip=0; next }
  !skip
' "$hypr" > "$hypr.tmp" && mv "$hypr.tmp" "$hypr"

############################
# Waybar
############################
cat > "$HOME/.config/waybar/theme.css" <<EOF
@define-color bg      #$bg;
@define-color surface #$surface;
@define-color fg      #$fg;
@define-color dim     #$dim;
@define-color accent  #$accent;
@define-color accent2 #$accent2;
@define-color blue    #$c4;
@define-color red     #$red;
@define-color yellow  #$yellow;
@define-color green   #$c2;
@define-color cyan    #$c6;
@define-color magenta #$c5;
@define-color pop     #$pop;
@define-color pop_fg  #$pop_fg;
EOF
# Letra propia para la hora, si el tema la define
[[ -z "${clock_css:-}" ]] || echo "#clock { $clock_css }" >> "$HOME/.config/waybar/theme.css"

############################
# Alacritty
############################
cat > "$HOME/.config/alacritty/theme.toml" <<EOF
# $name (generado por theme-set.sh)
[window]
opacity = $opacity

[colors.primary]
background = "#$bg"
foreground = "#$fg"

[colors.cursor]
text = "#$bg"
cursor = "#$fg"

[colors.selection]
text = "#$fg"
background = "#$selection"

[colors.normal]
black = "#$c0"
red = "#$c1"
green = "#$c2"
yellow = "#$c3"
blue = "#$c4"
magenta = "#$c5"
cyan = "#$c6"
white = "#$c7"

[colors.bright]
black = "#$c8"
red = "#$c9"
green = "#$c10"
yellow = "#$c11"
blue = "#$c12"
magenta = "#$c13"
cyan = "#$c14"
white = "#$c15"
EOF

############################
# SwayNC (centro de notificaciones)
############################
cat > "$HOME/.config/swaync/theme.css" <<CSS
/* $name (generado por theme-set.sh) */
:root {
  --cc-bg: rgba($(rgb "$bg"), 0.88);
  --noti-border-color: rgba($(rgb "$pop"), 0.3);
  --noti-bg: $(rgb "$surface");
  --noti-bg-alpha: 0.95;
  --noti-bg-darker: #$bg;
  --noti-bg-hover: #$selection;
  --noti-bg-focus: rgba($(rgb "$selection"), 0.7);
  --noti-close-bg: #$inactive;
  --noti-close-bg-hover: #$red;
  --text-color: #$fg;
  --text-color-disabled: #$dim;
  --bg-selected: #$accent;
  --border-radius: 14px;
}
@define-color cc-bg rgba($(rgb "$bg"), 0.88);
@define-color noti-border-color rgba($(rgb "$pop"), 0.3);
@define-color noti-bg rgba($(rgb "$surface"), 0.95);
@define-color noti-bg-opaque #$surface;
@define-color noti-bg-darker #$bg;
@define-color noti-bg-hover #$selection;
@define-color noti-bg-hover-opaque #$selection;
@define-color noti-bg-focus rgba($(rgb "$selection"), 0.7);
@define-color noti-close-bg #$inactive;
@define-color noti-close-bg-hover #$red;
@define-color text-color #$fg;
@define-color text-color-disabled #$dim;
@define-color bg-selected #$accent;
@define-color accent2 #$accent2;
@define-color urgent #$red;
@define-color pop #$pop;
@define-color pop-fg #$pop_fg;
CSS

############################
# fuzzel
############################
icon_theme=Adwaita
cat > "$HOME/.config/fuzzel/fuzzel.ini" <<EOF
# Lanzador · $name (generado por theme-set.sh)
[main]
font=CaskaydiaMono Nerd Font:size=13
prompt="󰍉  "
icon-theme=$icon_theme
terminal=alacritty -e
layer=overlay
width=45
lines=10
horizontal-pad=20
vertical-pad=16
inner-pad=10
line-height=22
fields=name,generic,keywords,categories,exec
show-actions=no

[colors]
background=${bg}f2
text=${fg}cc
prompt=${accent}ff
input=${fg}ff
match=${accent2}ff
selection=${selection}ff
selection-text=${fg}ff
selection-match=${accent2}ff
border=${pop}ff
placeholder=${dim}ff

[border]
width=2
radius=16
selection-radius=10
EOF

############################
# SwayOSD
############################
cat > "$HOME/.config/swayosd/style.css" <<EOF
/* SwayOSD · $name (generado por theme-set.sh) */
window#osd {
  border-radius: 18px;
  border: 2px solid #$pop;
  background: rgba($(rgb "$bg"), 0.95);
  padding: 12px 18px;
}
#container { margin: 4px; }
image, label { color: #$fg; }
progressbar:disabled, image:disabled { opacity: 0.5; }
progressbar { min-height: 8px; border-radius: 8px; }
progressbar trough { background: #$inactive; border-radius: 8px; min-height: 8px; }
progressbar progress { background: #$pop; border-radius: 8px; min-height: 8px; }
EOF

############################
# btop
############################
cat > "$HOME/.config/btop/themes/current.theme" <<EOF
# $name (generado por theme-set.sh)
theme[main_bg]="#$bg"
theme[main_fg]="#$fg"
theme[title]="#$fg"
theme[hi_fg]="#$accent"
theme[selected_bg]="#$selection"
theme[selected_fg]="#$fg"
theme[inactive_fg]="#$dim"
theme[graph_text]="#$fg"
theme[meter_bg]="#$inactive"
theme[proc_misc]="#$accent2"
theme[cpu_box]="#$inactive"
theme[mem_box]="#$inactive"
theme[net_box]="#$inactive"
theme[proc_box]="#$inactive"
theme[div_line]="#$inactive"
theme[temp_start]="#$c2"
theme[temp_mid]="#$c3"
theme[temp_end]="#$c1"
theme[cpu_start]="#$c2"
theme[cpu_mid]="#$c3"
theme[cpu_end]="#$c1"
theme[free_start]="#$c2"
theme[free_mid]="#$c6"
theme[free_end]="#$c4"
theme[cached_start]="#$c4"
theme[cached_mid]="#$c6"
theme[cached_end]="#$c5"
theme[available_start]="#$c3"
theme[available_mid]="#$c2"
theme[available_end]="#$c6"
theme[used_start]="#$c5"
theme[used_mid]="#$c1"
theme[used_end]="#$c9"
theme[download_start]="#$c4"
theme[download_mid]="#$c6"
theme[download_end]="#$accent"
theme[upload_start]="#$c5"
theme[upload_mid]="#$accent2"
theme[upload_end]="#$c1"
theme[process_start]="#$c2"
theme[process_mid]="#$c3"
theme[process_end]="#$c1"
EOF
btopconf="$HOME/.config/btop/btop.conf"
[[ -f "$btopconf" ]] && sed -i 's|^color_theme = .*|color_theme = "current"|' "$btopconf"

############################
# GTK (colores + modo claro/oscuro)
############################
# adw-gtk3 (GTK3) y libadwaita (GTK4) usan los mismos nombres. Las apps abiertas lo toman al reabrirse.
tee "$HOME/.config/gtk-3.0/gtk.css" > "$HOME/.config/gtk-4.0/gtk.css" <<EOF
/* $name (generado por theme-set.sh) */
@define-color accent_bg_color #$accent;
@define-color accent_fg_color #$bg;
@define-color window_bg_color #$bg;
@define-color window_fg_color #$fg;
@define-color view_bg_color #$bg;
@define-color view_fg_color #$fg;
@define-color headerbar_bg_color #$bg;
@define-color headerbar_fg_color #$fg;
@define-color sidebar_bg_color #$surface;
@define-color sidebar_fg_color #$fg;
@define-color sidebar_backdrop_color #$surface;
@define-color secondary_sidebar_bg_color #$surface;
@define-color secondary_sidebar_fg_color #$fg;
@define-color secondary_sidebar_backdrop_color #$surface;
@define-color card_bg_color #$surface;
@define-color card_fg_color #$fg;
@define-color dialog_bg_color #$surface;
@define-color dialog_fg_color #$fg;
@define-color popover_bg_color #$surface;
@define-color popover_fg_color #$fg;
EOF
if [[ "$mode" == light ]]; then
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
  gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3'
else
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
  gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark'
fi

############################
# Fondo + hyprlock
############################
export THEME_SET=1   # theme-bg.sh no debe volver a llamar a este script
if [[ -n "$wall" ]]; then
  "$scripts/theme-bg.sh" set "$wall"
else
  "$scripts/theme-bg.sh" first
fi

############################
# Apps externas (Neovim, VS Code, navegadores, Starship, cava, iconos)
############################
"$scripts/theme-apps.sh"

############################
# Recargar todo
############################
hyprctl reload >/dev/null 2>&1 || true
pkill -SIGUSR2 -x waybar || true
pgrep -x swaync >/dev/null && swaync-client -rs >/dev/null 2>&1 || true   # sin swaync, su cliente espera para siempre
systemctl --user restart swayosd || true
touch "$HOME/.config/alacritty/alacritty.toml"   # Alacritty recarga los colores al instante

[[ -n "${THEME_QUIET:-}" ]] || notify-send -t 2500 "Tema aplicado" "$name"
