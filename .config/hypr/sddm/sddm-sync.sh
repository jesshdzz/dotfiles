#!/usr/bin/env bash
# Pantalla de inicio de sesión (SDDM), a juego con el bloqueo. Es igual con todos los temas: basta instalarla una vez.
#   sddm-sync.sh          → la instala (pide contraseña de sudo)
#   sddm-sync.sh preview  → la muestra en una ventana por monitor; se cierra con SUPER + W
set -euo pipefail
src="$HOME/.config/hypr/sddm/titulo"

[[ "${1:-}" == preview ]] && exec sddm-greeter-qt6 --test-mode --theme "$src"

sudo rm -rf /usr/share/sddm/themes/titulo
sudo cp -r --no-preserve=ownership "$src" /usr/share/sddm/themes/titulo
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=titulo\nCursorTheme=capitaine-cursors\n' | sudo tee /etc/sddm.conf.d/10-theme.conf >/dev/null
echo "Lista. Se verá al cerrar sesión o al reiniciar."
[[ -d /usr/share/sddm/themes/hypr-glass ]] && echo "Para volver a la anterior: sudo sed -i 's/titulo/hypr-glass/' /etc/sddm.conf.d/10-theme.conf"
