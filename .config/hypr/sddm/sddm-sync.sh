#!/usr/bin/env bash
# Sincroniza el tema de SDDM (pantalla de inicio de sesión) con el tema actual de Hyprland.
#   sddm-sync.sh          → genera colores + fondo e instala (pide contraseña de sudo)
#   sddm-sync.sh preview  → solo genera y lo muestra en una ventana de prueba
set -euo pipefail

SRC="$HOME/.config/hypr/sddm/hypr-glass"
THEMES="$HOME/.config/themes"
# shellcheck disable=SC1091
source "$THEMES/current/colors"

# Fondo: el actual del tema (SDDM no puede leer tu carpeta personal, por eso se copia)
rm -f "$SRC"/background.*
bgfile=""
if [[ -e "$THEMES/current-background" ]]; then
  real=$(readlink -f "$THEMES/current-background")
  ext="${real##*.}"
  cp "$real" "$SRC/background.$ext"
  bgfile="background.$ext"
fi

cat > "$SRC/theme.conf" <<CONF
# Generado por sddm-sync.sh · tema: $name
[General]
background=$bgfile
bg=#$bg
fg=#$fg
dim=#$dim
accent=#$accent
accent2=#$accent2
red=#$red
pop=#${pop:-$accent}
CONF

if [[ "${1:-}" == preview ]]; then
  exec sddm-greeter-qt6 --test-mode --theme "$SRC"
fi

sudo rm -rf /usr/share/sddm/themes/hypr-glass
sudo cp -r "$SRC" /usr/share/sddm/themes/hypr-glass
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=hypr-glass\nCursorTheme=capitaine-cursors\n' | sudo tee /etc/sddm.conf.d/10-theme.conf >/dev/null
echo "Tema de SDDM actualizado ($name). Se verá al cerrar sesión o al reiniciar."
