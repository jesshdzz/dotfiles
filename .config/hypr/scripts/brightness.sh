#!/usr/bin/env bash
# Brillo del monitor con el foco: brightness.sh raise|lower
# Lo cambia y lo muestra Quickshell (Brightness.qml). Lo de abajo es para la barra de respaldo:
# portátil con SwayOSD y externo con ddcutil (si no está instalado, se ajusta el portátil).
qs ipc call barra brillo "$1" >/dev/null 2>&1 && exit
systemctl --user start swayosd
mon=$(hyprctl -j monitors | jq -r '.[] | select(.focused) | .name')
if [[ "$mon" == eDP-* ]] || ! command -v ddcutil >/dev/null; then
  exec swayosd-client --brightness "$1"
fi

# DDC es lento: con la tecla mantenida se descartan las pulsaciones que lleguen antes de terminar.
exec 9>"$XDG_RUNTIME_DIR/brightness.lock"
flock -n 9 || exit 0
[[ "$1" == raise ]] && sign=+ || sign=-
ddcutil setvcp 10 "$sign" 10 >/dev/null 2>&1
# Salida de --terse: «VCP 10 C <actual> <máximo>»
read -r _ _ _ cur max < <(ddcutil --terse getvcp 10 2>/dev/null)
if [[ -z "$max" ]]; then
  notify-send "Brillo de $mon" "El monitor no responde por DDC/CI. Revisa que esté activado en su menú."
  exit 1
fi
swayosd-client --monitor "$mon" --custom-icon display-brightness-symbolic \
  --custom-progress "$(LC_ALL=C awk "BEGIN { print $cur / $max }")" --custom-progress-text "$((100 * cur / max))%"
