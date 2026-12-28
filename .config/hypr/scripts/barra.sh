#!/usr/bin/env bash
# Elige la barra: barra.sh quickshell | waybar     Mostrar u ocultar la que esté puesta: barra.sh ocultar
case "${1:-}" in
  quickshell) systemctl --user disable -q waybar; systemctl --user reset-failed quickshell 2>/dev/null; systemctl --user enable -q --now quickshell ;;
  waybar)     systemctl --user disable -q --now quickshell; systemctl --user enable -q --now waybar ;;
  ocultar)    qs ipc call barra alternar >/dev/null 2>&1 || pkill -SIGUSR1 -x waybar ;;
  *)          echo "Uso: barra.sh quickshell | waybar | ocultar" >&2; exit 1 ;;
esac
