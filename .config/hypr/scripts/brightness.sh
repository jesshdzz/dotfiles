#!/usr/bin/env bash
# Brillo del monitor con el foco: brightness.sh raise|lower
# Portátil: brightnessctl. Externo: DDC/CI con ddcutil (si no está instalado, se ajusta el portátil).
# El indicador lo dibuja Quickshell; con la barra de respaldo, SwayOSD.
show() {
  systemctl --user is-active -q quickshell && exec qs ipc call barra indicador brillo "$1" >/dev/null 2>&1
  systemctl --user start swayosd
  exec swayosd-client --monitor "$mon" --custom-icon display-brightness-symbolic \
    --custom-progress "$(LC_ALL=C awk "BEGIN { print $1 / 100 }")" --custom-progress-text "$1%"
}
mon=$(hyprctl -j monitors | jq -r '.[] | select(.focused) | .name')
if [[ "$mon" == eDP-* ]] || ! command -v ddcutil >/dev/null; then
  [[ "$1" == raise ]] && step=5%+ || step=5%-
  show "$(brightnessctl -m -c backlight -n655 set "$step" | cut -d, -f4 | tr -d %)"   # -n: nunca se apaga del todo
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
show $((100 * cur / max))
