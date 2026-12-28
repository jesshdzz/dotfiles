#!/usr/bin/env bash
# Selector con el ratón para capturas y grabaciones: capture-pick.sh region|window|output [formato de slurp]
source "$HOME/.config/themes/current/colors"
format="${2:-%x,%y %wx%h}"

# El candado deja un solo selector abierto: sin él, cada pulsación apila otro velo sobre la pantalla.
pick() {
  flock -n "$XDG_RUNTIME_DIR/capture.lock" slurp -d -w 3 -F "CaskaydiaMono Nerd Font" \
    -b 00000080 -B 00000080 -s 00000000 -c "${pop:-$accent}ff" -f "$format" "$@"
}

case "$1" in
  region) pick </dev/null ;;
  output) pick -r -o </dev/null ;;
  window) # Solo ventanas a la vista: el scratchpad tapa a su workspace y la pantalla completa a las demás
    visible=$(hyprctl -j monitors | jq -c '[.[] | if .specialWorkspace.name != "" then .specialWorkspace.name else .activeWorkspace.name end]')
    hyprctl -j clients | jq -r --argjson visible "$visible" '
      map(select(.mapped and (.hidden | not) and (.workspace.name | IN($visible[]))))
      | group_by(.workspace.name)[]
      | if any(.fullscreen > 0) then map(select(.fullscreen > 0)) else . end
      | .[] | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' | pick -r ;;
esac
