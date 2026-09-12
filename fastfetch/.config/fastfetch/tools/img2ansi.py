#!/usr/bin/env python3
"""Convierte una imagen en arte ANSI de medios bloques para el logo de fastfetch.

Misma tecnica que el dashboard de nvim: cada celda son dos pixeles verticales
("▀" con el de arriba en fg y el de abajo en bg), asi que el logo del fetch y el
del dashboard salen identicos. Para no duplicar el algoritmo se reutilizan las
funciones de ~/.config/nvim/tools/img2lua.py, que es el original.

Uso:
    python3 tools/img2ansi.py ~/.config/nvim/assets/majora.png \
        --width 40 --colors 48 --bg-tolerance 60 --out majora.txt
"""

import argparse
import importlib.util
import sys
from pathlib import Path

IMG2LUA = Path.home() / ".config/nvim/tools/img2lua.py"

RESET = "\033[0m"


def load_img2lua():
    """Carga img2lua.py como modulo; ahi vive el pipeline de imagen."""
    if not IMG2LUA.exists():
        sys.exit("No esta %s: el logo se genera con las funciones de ese script." % IMG2LUA)
    spec = importlib.util.spec_from_file_location("img2lua", IMG2LUA)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def ansi(rgb, layer):
    """Secuencia de color verdadero. layer 38 = primer plano, 48 = fondo."""
    return "\033[%d;2;%d;%d;%dm" % (layer, *rgb)


def emit(lines, width):
    """Pinta las celdas cambiando de color solo cuando hace falta.

    El fondo transparente se deja en el color por defecto del terminal (49) en
    vez de pintarlo, para que el logo se apoye sobre el fondo real igual que en
    nvim. Cada linea termina en reset por si fastfetch escribe algo detras.
    """
    out = []
    for line in lines:
        cur_fg = cur_bg = None
        row = []
        for char, fg, bg in line:
            if fg and fg != cur_fg:
                row.append(ansi(fg, 38))
                cur_fg = fg
            if bg != cur_bg:
                row.append(ansi(bg, 48) if bg else "\033[49m")
                cur_bg = bg
            row.append(char)
        out.append("".join(row) + RESET)
    return "\n".join(out) + "\n"


def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("image", type=Path, help="imagen de origen (PNG con transparencia idealmente)")
    parser.add_argument("--width", type=int, default=40, help="ancho en celdas de terminal (por defecto: 40)")
    parser.add_argument("--colors", type=int, default=48, help="colores tras cuantizar (por defecto: 48)")
    parser.add_argument(
        "--bg-tolerance",
        type=int,
        default=None,
        help="tolerancia del flood fill que borra el fondo desde las esquinas",
    )
    parser.add_argument("--tint", nargs="+", metavar="HEX", help="recolorea la silueta (uno o dos hex)")
    parser.add_argument(
        "--cell-ratio",
        type=float,
        default=2.0,
        help="alto/ancho de una celda de la fuente (por defecto: 2.0)",
    )
    parser.add_argument("--out", type=Path, help="fichero de salida (por defecto: stdout)")
    args = parser.parse_args()

    img2lua = load_img2lua()
    rgb, alpha, rows = img2lua.load(
        args.image,
        args.width,
        args.colors,
        bg_tolerance=args.bg_tolerance,
        tint_colors=args.tint,
        cell_ratio=args.cell_ratio,
    )
    text = emit(list(img2lua.cells(rgb, alpha, rows, args.width)), args.width)

    if args.out:
        args.out.write_text(text, encoding="utf-8")
        # fastfetch no sabe medir un logo con escapes: hay que ponerle estas
        # medidas en la clave `logo` del config.
        print("%s: %d columnas x %d filas" % (args.out, args.width, rows), file=sys.stderr)
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main()
