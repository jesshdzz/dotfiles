#!/usr/bin/env bash
# Selector de temas (SUPER + CTRL + SHIFT + SPACE)
THEMES="$HOME/.config/themes"
current=$(basename "$(readlink -f "$THEMES/current")")

list=""
for d in "$THEMES"/*/; do
  id=$(basename "$d")
  [[ "$id" == current* || ! -f "$d/colors" ]] && continue
  name=$(bash -c 'source "$1"; echo "$name"' _ "$d/colors")
  mark="  "; [[ "$id" == "$current" ]] && mark="󰄬 "
  list+="$mark$name\t$id\n"
done

choice=$(printf "%b" "$list" | cut -f1 | fuzzel --dmenu --namespace theme-menu --prompt "󰏘  Tema: " --lines 10 --width 30) || exit 0
id=$(printf "%b" "$list" | awk -F'\t' -v c="$choice" '$1 == c { print $2 }')
[[ -n "$id" ]] && exec "$HOME/.config/hypr/scripts/theme-set.sh" "$id"
