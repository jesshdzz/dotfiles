#!/usr/bin/env bash
# Instalación única (pide sudo): paquetes + archivos de política para que Brave/Chrome tomen el color del tema.
set -euo pipefail
sudo pacman -S --needed starship cava gpu-screen-recorder papirus-icon-theme

# Archivo de política propiedad de tu usuario: así el selector de temas puede cambiar el color sin sudo.
for d in /etc/brave/policies/managed /etc/opt/chrome/policies/managed; do
  sudo mkdir -p "$d"
  sudo install -m 644 -o "$USER" -g "$USER" /dev/null "$d/hypr-theme.json"
done

~/.config/hypr/scripts/theme-apps.sh
systemctl --user try-restart waybar   # solo si es la barra puesta: arrancarla apagaría Quickshell
echo "Listo. Abre una terminal nueva para ver el prompt de Starship."
