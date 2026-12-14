#!/usr/bin/env bash
# Clima para Waybar desde wttr.in (ubicación por IP).
# Para fijar tu ciudad: CITY="Ciudad de México" (usa + o %20 en lugar de espacios)
CITY="Oaxaca"
data=$(curl -sf --max-time 8 "https://wttr.in/${CITY// /+}?format=%c|%t|%C|%h|%w|%l&lang=es&m") || {
  echo '{"text":"","tooltip":"Clima no disponible","class":"offline"}'; exit 0; }
IFS='|' read -r icon temp desc hum wind loc <<< "$data"
temp=${temp#+}
printf '{"text":"%s %s","tooltip":"%s\\n%s · Humedad %s · Viento %s"}\n' \
  "$(echo "$icon" | xargs)" "$temp" "$loc" "$desc" "$hum" "$wind"
