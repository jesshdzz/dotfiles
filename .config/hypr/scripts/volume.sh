#!/usr/bin/env bash
# Volumen y micrófono: volume.sh raise|lower|mute|mic
# El indicador lo dibuja Quickshell; con la barra de respaldo, SwayOSD.
if ! systemctl --user is-active -q quickshell; then
  systemctl --user start swayosd
  case "$1" in
    mute) exec swayosd-client --output-volume mute-toggle ;;
    mic)  exec swayosd-client --input-volume mute-toggle ;;
    *)    exec swayosd-client --output-volume "$1" ;;
  esac
fi
sink=@DEFAULT_AUDIO_SINK@
case "$1" in
  raise) wpctl set-mute "$sink" 0; wpctl set-volume -l 1 "$sink" 5%+ ;;
  lower) wpctl set-volume "$sink" 5%- ;;
  mute)  wpctl set-mute "$sink" toggle ;;
  mic)   wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
  *) echo "Uso: volume.sh raise|lower|mute|mic" >&2; exit 1 ;;
esac
[[ "$1" == mic ]] && what=microfono || what=volumen
qs ipc call barra indicador "$what" 0 >/dev/null 2>&1
