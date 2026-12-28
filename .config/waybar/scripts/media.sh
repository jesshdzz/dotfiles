#!/usr/bin/env bash
# Música para Waybar. Se oculta si no hay nada sonando ni en pausa (el módulo mpris deja la cápsula vacía).
# El título va al final: si trae saltos de línea, solo se usa la primera y el resto se descarta.
playerctl --follow metadata --format $'{{status}}\x1f{{playerName}}\x1f{{artist}}\x1f{{title}}' 2>/dev/null |
  jq --unbuffered -Rc '
    select(. == "" or contains("\u001f"))
    | (. / "\u001f") as [$status, $player, $artist, $title]
    | if ($title // "") == "" or $status == "Stopped" then { text: "" }
      else ([$title, $artist] | map(select(. != "")) | join(" - ")) as $song
        | { text: ((if $status == "Playing" then "󰏤" else "󰐊" end) + "  "
              + ($song | if length > 32 then .[:31] + "…" else . end | @html)),
            tooltip: ("\($player): \($song)" | @html),
            class: ($status | ascii_downcase) }
      end'
