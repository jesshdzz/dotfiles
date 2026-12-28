#!/usr/bin/env bash
# Volumen y micrófono: volume.sh raise|lower|mute|mic
# Lo cambia y lo muestra Quickshell (Osd.qml); con la barra de respaldo, SwayOSD.
qs ipc call barra volumen "$1" >/dev/null 2>&1 && exit
systemctl --user start swayosd
case "$1" in
  mute) exec swayosd-client --output-volume mute-toggle ;;
  mic)  exec swayosd-client --input-volume mute-toggle ;;
  *)    exec swayosd-client --output-volume "$1" ;;
esac
