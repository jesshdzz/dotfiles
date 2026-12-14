#!/usr/bin/env bash
# Visualizador de audio para Waybar. Se oculta solo cuando no suena nada.
conf="$HOME/.config/cava/waybar.conf"
[[ -f "$conf" ]] || "$HOME/.config/hypr/scripts/theme-apps.sh"
command -v cava >/dev/null || exit 0
last=""
cava -p "$conf" | while IFS= read -r line; do
  line=${line//;/}
  if [[ "$line" =~ ^0*$ ]]; then out=""; else
    line=${line//0/▁}; line=${line//1/▂}; line=${line//2/▃}; line=${line//3/▄}
    line=${line//4/▅}; line=${line//5/▆}; line=${line//6/▇}; out=${line//7/█}
  fi
  # solo escribir cuando cambia (menos trabajo para Waybar)
  [[ "$out" != "$last" ]] && { echo "$out"; last=$out; }
done
