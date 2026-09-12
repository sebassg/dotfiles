#!/usr/bin/env bash
# Regenera bg-blur.jpg a partir del wallpaper que este puesto ahora mismo.
# El desenfoque se pre-genera aqui en vez de hacerlo en QML: el wallpaper es un
# PNG de 18 MB a 2560x1440 y un blur por shader dentro de la WlSessionLock sobre
# NVIDIA es caro y, si falla, deja la pantalla de bloqueo negra.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

WALL="$(awww query 2>/dev/null | sed -n 's/.*image: //p' | head -1)"
if [ -z "${WALL:-}" ] || [ ! -f "$WALL" ]; then
    WALL="$HOME/Imágenes/fondos/wallsn.png"
fi

# -modulate baja la saturacion al 55%: sin esto, los focos calidos del wallpaper
# (naranjas, cremas) se pelean con el tinte #1a1b26 que pone el QML encima y el
# reloj pierde contraste justo en el centro.
magick "$WALL" -resize 1280x720^ -gravity center -extent 1280x720 \
    -blur 0x28 -modulate 92,55 -quality 88 "$DIR/bg-blur.jpg"

echo "bg-blur.jpg regenerado desde: $WALL"
