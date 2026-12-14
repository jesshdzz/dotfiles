#!/usr/bin/env bash
# Historial del portapapeles (SUPER + CTRL + V)
cliphist list | fuzzel --dmenu --namespace clipboard --prompt "󰅌  " --width 70 | cliphist decode | wl-copy
