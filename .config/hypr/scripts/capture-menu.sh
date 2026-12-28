#!/usr/bin/env bash
# Menú de captura y grabación (SUPER + C o el icono de la barra)
S="$HOME/.config/hypr/scripts"

options=("󰆞  Capturar región" "󰖯  Capturar ventana" "󰍹  Capturar monitor")
if [[ "$("$S/screenrecord.sh" status)" == *recording* ]]; then
  options=("󰓛  Detener grabación" "${options[@]}")
else
  options+=("󰑊  Grabar región" "󰑊  Grabar ventana" "󰑊  Grabar monitor")
fi
options+=("󰈊  Copiar un color")

choice=$(printf '%s\n' "${options[@]}" |
  flock -n "$XDG_RUNTIME_DIR/capture.lock" fuzzel --dmenu --namespace capture-menu --prompt "󰄀  " --lines "${#options[@]}" --width 26)

case "$choice" in
  *"Capturar región")   exec "$S/screenshot.sh" region ;;
  *"Capturar ventana")  exec "$S/screenshot.sh" window ;;
  *"Capturar monitor")  exec "$S/screenshot.sh" output ;;
  *"Detener grabación") exec "$S/screenrecord.sh" ;;
  *"Grabar región")     exec "$S/screenrecord.sh" region ;;
  *"Grabar ventana")    exec "$S/screenrecord.sh" window ;;
  *"Grabar monitor")    exec "$S/screenrecord.sh" output ;;
  *"Copiar un color")   exec hyprpicker -a ;;
esac
