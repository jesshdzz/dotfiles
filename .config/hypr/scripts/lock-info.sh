#!/usr/bin/env bash
# Datos para la pantalla de bloqueo: lock-info.sh date|battery|media
export LC_ALL=es_MX.UTF-8
case "$1" in
  greet)
    name=$(getent passwd "$USER" | cut -d: -f5 | cut -d' ' -f1)
    h=$(date +%H)
    if   (( 10#$h < 12 )); then s="Buenos días"
    elif (( 10#$h < 19 )); then s="Buenas tardes"
    else s="Buenas noches"; fi
    echo "$s, ${name:-$USER}" ;;
  date)
    date +"%A · %d de %B" | sed 's/.*/\U&/' ;;
  battery)
    bat=/sys/class/power_supply/BAT0
    [[ -d $bat ]] || exit 0
    cap=$(<"$bat/capacity"); st=$(<"$bat/status")
    icons=(󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
    if [[ $st == Charging ]]; then icon=󰂄; else icon=${icons[$((cap / 10))]}; fi
    echo "$icon  $cap%" ;;
  media)
    playerctl metadata --format '{{status}}|{{title}}|{{artist}}' 2>/dev/null | {
      IFS='|' read -r status title artist || exit 0
      [[ -z $title ]] && exit 0
      icon=󰎆; [[ $status == Paused ]] && icon=󰏤
      text="$title"; [[ -n $artist ]] && text="$title — $artist"
      (( ${#text} > 50 )) && text="${text:0:49}…"
      echo "$icon  $text"
    } ;;
esac
