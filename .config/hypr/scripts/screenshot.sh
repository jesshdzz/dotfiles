#!/usr/bin/env bash
# Capturas: screenshot.sh region|window|output
# Se guardan en ~/Imágenes/Capturas y se copian al portapapeles.
dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Imágenes")/Capturas"
mkdir -p "$dir"
file="$dir/captura-$(date +%Y%m%d-%H%M%S).png"

geom=$("$HOME/.config/hypr/scripts/capture-pick.sh" "${1:-region}") || exit 1
grim -g "$geom" "$file"

[[ -f "$file" ]] || exit 1
wl-copy < "$file"
action=$(notify-send -i "$file" -A edit=Editar "Captura guardada" "$(basename "$file")")
[[ "$action" == edit ]] && satty --filename "$file" --output-filename "$file"
