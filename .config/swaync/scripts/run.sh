#!/usr/bin/env bash
# Cierra el centro de control y ejecuta la acción: run.sh <comando> [args...]
swaync-client -cp >/dev/null 2>&1
sleep 0.25
cmd="$1"; shift
[[ "$cmd" == */* ]] || cmd="$HOME/.config/hypr/scripts/$cmd"
exec "$cmd" "$@"
