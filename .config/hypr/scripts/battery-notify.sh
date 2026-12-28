#!/usr/bin/env bash
# Vigilante de batería (se inicia con Hyprland): avisa una vez por nivel mientras se descarga
# y cambia el perfil de energía al conectar o desconectar el cargador.
bat=/sys/class/power_supply/BAT0
[[ -d $bat ]] || exit 0
warned=100
plugged=""
while true; do
  # Solo al cambiar: si eliges otro perfil a mano, se respeta hasta el siguiente cambio de cargador.
  ac=$(</sys/class/power_supply/ACAD/online)
  if [[ "$ac" != "$plugged" ]]; then
    if (( ac )); then powerprofilesctl set performance; else powerprofilesctl set balanced; fi
    plugged=$ac
  fi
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
  sleep 10
done
