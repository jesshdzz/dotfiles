#!/usr/bin/env bash
# Avisos de batería baja (se inicia con Hyprland). Avisa una vez por nivel mientras se descarga.
bat=/sys/class/power_supply/BAT0
[[ -d $bat ]] || exit 0
warned=100
while true; do
  cap=$(<"$bat/capacity"); st=$(<"$bat/status")
  if [[ "$st" == Discharging ]]; then
    if   (( cap <= 5  && warned > 5  )); then
      notify-send -u critical -i battery-empty "Batería crítica: ${cap}%" "Conecta el cargador ya. El equipo se apagará pronto."; warned=5
    elif (( cap <= 10 && warned > 10 )); then
      notify-send -u critical -i battery-caution "Batería muy baja: ${cap}%" "Conecta el cargador."; warned=10
    elif (( cap <= 20 && warned > 20 )); then
      notify-send -u normal -i battery-low "Batería baja: ${cap}%" "Considera conectar el cargador."; warned=20
    fi
  else
    warned=100   # al cargar se reinician los avisos
  fi
  sleep 60
done
