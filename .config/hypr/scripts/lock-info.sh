#!/usr/bin/env bash
# Datos para la pantalla de bloqueo: lock-info.sh weekday|day|month|episode   (y battery, para hyprlock-anterior.conf)
export LC_ALL=es_MX.UTF-8
case "$1" in
  weekday) date +%A | sed 's/./\U&/' ;;
  day)   # el número con letras
    n=(_ primero dos tres cuatro cinco seis siete ocho nueve diez once doce trece catorce quince dieciséis diecisiete dieciocho diecinueve
       veinte veintiuno veintidós veintitrés veinticuatro veinticinco veintiséis veintisiete veintiocho veintinueve treinta "treinta y uno")
    echo "${n[$((10#$(date +%d)))]}" ;;
  month) date +"de %B" ;;
  episode)   # un episodio por día del año
    text="Episodio $((10#$(date +%j)))"
    bat=/sys/class/power_supply/BAT0
    [[ -d $bat ]] && text+="     Energía interna $(<"$bat/capacity")"
    echo "$text" ;;
  battery)
    bat=/sys/class/power_supply/BAT0
    [[ -d $bat ]] || exit 0
    cap=$(<"$bat/capacity"); st=$(<"$bat/status")
    icons=(󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
    if [[ $st == Charging ]]; then icon=󰂄; else icon=${icons[$((cap / 10))]}; fi
    echo "$icon  $cap%" ;;
esac
