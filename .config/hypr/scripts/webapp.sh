#!/usr/bin/env bash
# Abre una web como app independiente (ventana propia, sin pestañas) o la enfoca si ya está abierta.
# Usa Brave para compartir tus sesiones iniciadas. Uso: webapp.sh <url>
url="$1"
domain=$(sed -E 's#^https?://([^/]+).*#\1#' <<< "$url")
exec "$HOME/.config/hypr/scripts/launch-or-focus.sh" "${domain//./\\.}" brave-origin --app="$url"
