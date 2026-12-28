#!/usr/bin/env bash
# Elige la barra: barra.sh quickshell | waybar (con swaync para las notificaciones)
# Órdenes para la que esté puesta (atajos): ocultar y silencio, o un panel: avisos, ajustes, temas, fondos, apps, mapa, sesion, captura, portapapeles, atajos
bar() { qs ipc call barra "$@" >/dev/null 2>&1; }
old() { pgrep -x swaync >/dev/null && swaync-client "$@"; }   # sin swaync, su cliente espera para siempre
case "${1:-}" in
  quickshell)   # quickshell.service detiene swaync al arrancar
    systemctl --user disable -q waybar swaync
    systemctl --user reset-failed quickshell 2>/dev/null
    systemctl --user enable -q --now quickshell ;;
  waybar)
    systemctl --user disable -q --now quickshell
    systemctl --user unmask -q --runtime swaync
    systemctl --user enable -q --now swaync waybar ;;
  respaldo)     # lo llama barra-respaldo.service cuando Quickshell falla varias veces seguidas
    systemctl --user unmask -q --runtime swaync
    systemctl --user start swaync waybar
    notify-send -u critical "Volvió la barra anterior" "Quickshell falló varias veces seguidas. Para intentarlo otra vez: barra.sh quickshell" ;;
  ocultar)  bar alternar      || pkill -SIGUSR1 -x waybar ;;
  avisos)   bar panel avisos  || old -t -sw ;;
  ajustes)  bar panel ajustes || old -t -sw ;;
  temas)    bar panel temas   || exec "$HOME/.config/hypr/scripts/theme-menu.sh" ;;
  mapa)     bar panel mapa ;;
  apps)     bar panel apps    || exec fuzzel ;;
  sesion)   bar panel sesion  || exec "$HOME/.config/hypr/scripts/power-menu.sh" ;;
  captura)  bar panel captura || exec "$HOME/.config/hypr/scripts/capture-menu.sh" ;;
  fondos)   bar panel fondos  || exec "$HOME/.config/hypr/scripts/wallpaper-carousel.py" ;;
  atajos)   bar panel atajos  || exec "$HOME/.config/hypr/scripts/keybinds.sh" ;;
  portapapeles) bar panel portapapeles || exec "$HOME/.config/hypr/scripts/clipboard.sh" ;;
  silencio) bar silencio      || old -d -sw ;;
  *) echo "Uso: barra.sh quickshell | waybar | ocultar | silencio | <panel>" >&2; exit 1 ;;
esac
