#!/usr/bin/env bash
# Fondos del tema actual:
#   theme-bg.sh first    → primer fondo del tema (al cambiar de tema)
#   theme-bg.sh next     → siguiente fondo del tema (SUPER + CTRL + SPACE)
#   theme-bg.sh restore  → vuelve a poner el fondo guardado (al iniciar sesión)
# Para añadir fondos, copia imágenes a ~/.config/themes/<tema>/backgrounds/
set -uo pipefail

THEMES="$HOME/.config/themes"
link="$THEMES/current-background"
dir="$THEMES/current/backgrounds"

mapfile -t bgs < <(find -L "$dir" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | sort)

pick=""
case "${1:-restore}" in
  first)
    pick="${bgs[0]:-}" ;;
  next)
    cur=$(readlink -f "$link" 2>/dev/null || true)
    for i in "${!bgs[@]}"; do
      if [[ "$(readlink -f "${bgs[$i]}")" == "$cur" ]]; then
        pick="${bgs[$(( (i + 1) % ${#bgs[@]} ))]}"; break
      fi
    done
    pick="${pick:-${bgs[0]:-}}" ;;
  restore)
    [[ -e "$link" ]] && pick=$(readlink -f "$link") || pick="${bgs[0]:-}" ;;
esac

# shellcheck disable=SC1091
source "$THEMES/current/colors"

if [[ -n "$pick" ]]; then
  real=$(readlink -f "$pick")
  ln -sfn "$real" "$link"
  bgcmd=(swaybg -m fill -i "$real")
else
  rm -f "$link"; real=""
  bgcmd=(swaybg -c "#$bg")          # sin imágenes: color sólido del tema
fi

# Colores y fondo de la pantalla de bloqueo
cat > "$HOME/.config/hypr/hyprlock-theme.conf" <<EOF
# Generado por theme-bg.sh
\$wallpaper = ${real:-}
\$bg_color = rgba(${bg}ff)
\$text = rgba(${fg}ff)
\$text_dim = rgba(${dim}ff)
\$inner = rgba(${bg}b3)
\$text_soft = rgba(${fg}bb)
\$accent = rgba(${accent}ee)
\$accent2 = rgba(${accent2}ee)
\$fail = rgba(${red}ee)
\$pop = rgba(${pop:-$accent}ee)
EOF

############################
# Poner el fondo: awww (con transición) o swaybg si awww no está instalado
############################
if command -v awww >/dev/null; then
  if ! awww query >/dev/null 2>&1; then
    pkill -x swaybg
    setsid -f awww-daemon >/dev/null 2>&1
    for _ in $(seq 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done
  fi
  # Transición según la acción:
  #   cambio de tema  → círculo que crece desde el centro
  #   siguiente fondo → al azar entre barrido, ola y círculo desde una esquina
  #   inicio de sesión → fundido suave
  case "${1:-restore}" in
    first) trans=(--transition-type grow --transition-pos center --transition-duration 1.4) ;;
    next)
      case $((RANDOM % 3)) in
        0) trans=(--transition-type wipe --transition-angle 30 --transition-duration 1.2) ;;
        1) trans=(--transition-type wave --transition-angle 30 --transition-wave 30,30 --transition-duration 1.4) ;;
        2) trans=(--transition-type grow --transition-pos top-right --transition-duration 1.4) ;;
      esac ;;
    *) trans=(--transition-type fade --transition-duration 0.8) ;;
  esac
  trans+=(--transition-fps 60 --transition-step 90)
  if [[ -n "$real" ]]; then
    awww img "$real" --resize crop "${trans[@]}" >/dev/null 2>&1
  else
    awww clear "$bg" >/dev/null 2>&1
  fi
else
  pkill -x swaybg
  setsid -f "${bgcmd[@]}" >/dev/null 2>&1
fi
