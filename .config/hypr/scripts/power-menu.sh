#!/usr/bin/env bash
# Menú de sesión (SUPER + ESC)
choice=$(printf '%s\n' \
  "󰌾  Bloquear" \
  "󰤄  Suspender" \
  "󰜉  Reiniciar" \
  "󰐥  Apagar" \
  "󰍃  Cerrar sesión" |
  fuzzel --dmenu --namespace power-menu --prompt "󰐥  " --lines 5 --width 22)

case "$choice" in
  *Bloquear)      loginctl lock-session ;;
  *Suspender)     systemctl suspend ;;
  *Reiniciar)     systemctl reboot ;;
  *Apagar)        systemctl poweroff ;;
  *"Cerrar sesión") hyprctl dispatch 'hl.dsp.exit()' ;;
esac
