#!/usr/bin/env bash
# Enfoca la ventana si ya existe; si no, abre la app.
# Uso: launch-or-focus.sh <regex de clase o título> <comando...>
pattern="$1"; shift
addr=$(hyprctl clients -j | jq -r --arg p "$pattern" \
  '[.[] | select((.class | test($p; "i")) or (.initialClass | test($p; "i")))] | sort_by(.focusHistoryID) | .[0].address // empty')
if [[ -n "$addr" ]]; then
  hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
else
  setsid -f "$@" >/dev/null 2>&1
fi
