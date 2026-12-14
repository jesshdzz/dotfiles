#!/usr/bin/env bash
# Enciende/apaga las pantallas: dpms.sh on|off
# Prueba las dos formas que acepta el dispatcher Lua de Hyprland 0.57.
state="${1:-on}"
out=$(hyprctl dispatch "hl.dsp.dpms({ action = \"$state\" })" 2>&1)
[[ "$out" == ok* ]] || hyprctl dispatch "hl.dsp.dpms(\"$state\")"
