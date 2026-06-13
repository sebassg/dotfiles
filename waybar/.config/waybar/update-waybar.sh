#!/bin/bash

WAYBAR_PID=$(pidof waybar)

while inotifywait -r -e modify,create,delete ~/.config/waybar; do
    echo "Recargando Waybar..."
    kill -USR2 "$WAYBAR_PID"
done
