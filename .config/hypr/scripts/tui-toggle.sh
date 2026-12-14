#!/usr/bin/env bash
# Abre o cierra una app de terminal flotante: tui-toggle.sh <nombre> <comando...>
# Ejemplo: tui-toggle.sh audio wiremix
name="$1"; shift
class="tui-$name"
pid=$(hyprctl clients -j | jq -r --arg c "$class" '.[] | select(.class == $c) | .pid' | head -1)
if [[ -n "$pid" ]]; then
  kill "$pid"            # ya estaba abierta: cerrarla
else
  exec alacritty --class "$class" --title "$name" -e "$@"
fi
