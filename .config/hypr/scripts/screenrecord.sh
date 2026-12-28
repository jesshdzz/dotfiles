#!/usr/bin/env bash
# Grabación de pantalla (gpu-screen-recorder). Volver a ejecutarlo detiene la grabación.
#   screenrecord.sh region   → eliges una zona con el ratón   (SUPER + ALT + C)
#   screenrecord.sh window   → la zona que ocupa una ventana (no la sigue si se mueve)
#   screenrecord.sh output   → un monitor completo
#   screenrecord.sh status   → texto para la barra
dir="$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Vídeos")/Grabaciones"
state="${XDG_RUNTIME_DIR:-/tmp}/screenrecord"

tell_bar() { pkill -RTMIN+9 -x waybar; qs ipc call barra grabando >/dev/null 2>&1; }   # la que esté puesta
running() { pgrep -x gpu-screen-reco >/dev/null || pgrep -f '^gpu-screen-recorder' >/dev/null; }

if [[ "${1:-}" == status ]]; then
  if running && [[ -f "$state" ]]; then
    start=$(stat -c %Y "$state"); s=$(( $(date +%s) - start ))
    printf '{"text":"󰑊  %02d:%02d","tooltip":"Grabando · clic para detener","class":"recording"}\n' $((s/60)) $((s%60))
  else
    echo '{"text":""}'
  fi
  exit 0
fi

if running; then
  pkill -SIGINT -f '^gpu-screen-recorder'
  file=$(cat "$state" 2>/dev/null); rm -f "$state"
  tell_bar
  sleep 1
  action=$(notify-send -A open=Abrir -A folder="Abrir carpeta" "Grabación guardada" "$(basename "$file")")
  case "$action" in
    open) xdg-open "$file" ;;
    folder) xdg-open "$dir" ;;
  esac
  exit 0
fi

command -v gpu-screen-recorder >/dev/null || { notify-send -u critical "Grabación" "Falta instalar gpu-screen-recorder"; exit 1; }
mkdir -p "$dir"
file="$dir/grabacion-$(date +%Y%m%d-%H%M%S).mp4"

pick="$HOME/.config/hypr/scripts/capture-pick.sh"
case "${1:-region}" in
  output)
    mon=$("$pick" output %o) || exit 1
    target=(-w "$mon") ;;
  *)
    geom=$("$pick" "${1:-region}" '%wx%h+%x+%y') || exit 1
    target=(-w region -region "$geom") ;;
esac

echo "$file" > "$state"
setsid -f gpu-screen-recorder "${target[@]}" -f 60 -a default_output -ac aac -o "$file" >/dev/null 2>&1
sleep 0.5
if running; then
  notify-send -t 2000 "Grabando" "Pulsa el mismo atajo o el indicador de la barra para detener"
else
  rm -f "$state"; notify-send -u critical "Grabación" "No se pudo iniciar la grabación"
fi
tell_bar
