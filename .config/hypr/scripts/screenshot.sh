#!/usr/bin/env bash
# Capturas: screenshot.sh region|window|output
# Se guardan en ~/Imágenes/Capturas y se copian al portapapeles.
dir="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Imágenes")/Capturas"
mkdir -p "$dir"
file="$dir/captura-$(date +%Y%m%d-%H%M%S).png"

case "${1:-region}" in
  region) geom=$(slurp -d) || exit 1; grim -g "$geom" "$file" ;;
  window) geom=$(hyprctl -j activewindow | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"') || exit 1
          grim -g "$geom" "$file" ;;
  output) mon=$(hyprctl -j monitors | jq -r '.[] | select(.focused) | .name')
          grim -o "$mon" "$file" ;;
esac

[[ -f "$file" ]] || exit 1
wl-copy < "$file"
action=$(notify-send -i "$file" -A edit=Editar "Captura guardada" "$(basename "$file")")
[[ "$action" == edit ]] && satty --filename "$file" --output-filename "$file"
