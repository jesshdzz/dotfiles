#!/usr/bin/env bash
# Interruptores del centro de control: toggle.sh <wifi|bluetooth|mic> [status]
# SwayNC pasa el nuevo estado en $SWAYNC_TOGGLE_STATE (true/false).
what="$1"; mode="${2:-set}"
on="${SWAYNC_TOGGLE_STATE:-false}"
case "$what:$mode" in
  wifi:status)      [[ "$(LC_ALL=C nmcli radio wifi)" == enabled ]] && echo true || echo false ;;
  wifi:set)         [[ "$on" == true ]] && nmcli radio wifi on || nmcli radio wifi off ;;
  bluetooth:status) LC_ALL=C bluetoothctl show | grep -q "Powered: yes" && echo true || echo false ;;
  bluetooth:set)    [[ "$on" == true ]] && bluetoothctl power on >/dev/null || bluetoothctl power off >/dev/null ;;
  mic:status)       wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED && echo true || echo false ;;
  mic:set)          [[ "$on" == true ]] && wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 1 || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0 ;;
esac
