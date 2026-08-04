#!/usr/bin/env bash
# Popup de audio al hacer clic en el modulo pulseaudio de waybar.
#
# No duplica logica: reusa ~/.config/rofi/scripts/audio.sh, que ya existia,
# ya funciona y ya tiene su tema rofi (themes/audio.rasi). Este fichero solo
# existe porque config.jsonc apunta aqui.

exec "$HOME/.config/rofi/scripts/audio.sh" "$@"
