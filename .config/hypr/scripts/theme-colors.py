#!/usr/bin/python3
"""Colores de los temas (lo usa theme-set.sh):
  theme-colors.py fondo <imagen>     paleta sacada de la imagen, con el formato de themes/<tema>/colors
  theme-colors.py legible <carpeta> [imagen]  colores del tema que hay que corregir para leerlos sobre el vidrio,
                                     con todos sus fondos o solo con esa imagen
"""
import math
import re
import sys
from pathlib import Path

import gi
gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf, GLib

TYPES = {".png", ".jpg", ".jpeg", ".webp"}
GLASS = 0.84                 # opacidad de partida de la terminal; sube si el texto no se lee
TEXT, CODE = 7.0, 4.5        # contraste mínimo del texto normal y de los colores del código
BLUR_CONTRAST = 0.8916       # lo que Hyprland le hace al fondo al desenfocarlo (decoration.blur en hyprland.lua)
BLUR_BRIGHTNESS = {"dark": 0.82, "light": 1.0}
FIXED = ["dim", "red", "yellow", "c8"] + [f"c{i}" for i in (*range(1, 7), *range(9, 15))]


def rgb(hex_color):
    return tuple(int(hex_color[i:i + 2], 16) / 255 for i in (0, 2, 4))


def to_hex(color):
    return "".join(f"{round(max(0, min(1, c)) * 255):02x}" for c in color)


def linear(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def luminance(color):
    return sum(w * linear(c) for w, c in zip((0.2126, 0.7152, 0.0722), color))


def contrast(a, b):
    a, b = sorted((luminance(a), luminance(b)))
    return (b + 0.05) / (a + 0.05)


def mix(a, b, amount):
    return tuple(x * (1 - amount) + y * amount for x, y in zip(a, b))


# OKLCH: luz, viveza y tono separados tal como los percibe el ojo
def oklch(color):
    r, g, b = map(linear, color)
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    a = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s
    b = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s
    return 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s, math.hypot(a, b), math.degrees(math.atan2(b, a)) % 360


def from_oklch(light, chroma, hue):
    """Si la pantalla no puede mostrar un color tan vivo, baja la viveza y respeta luz y tono."""
    while True:
        a, b = chroma * math.cos(math.radians(hue)), chroma * math.sin(math.radians(hue))
        l = (light + 0.3963377774 * a + 0.2158037573 * b) ** 3
        m = (light - 0.1055613458 * a - 0.0638541728 * b) ** 3
        s = (light - 0.0894841775 * a - 1.291485548 * b) ** 3
        out = (4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
               -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
               -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s)
        if chroma <= 0 or all(-0.001 <= c <= 1.001 for c in out):
            return to_hex(12.92 * c if c <= 0.0031308 else 1.055 * max(c, 0) ** (1 / 2.4) - 0.055 for c in out)
        chroma = max(0, chroma - 0.004)


def pixels(path, width, height):
    pixbuf = GdkPixbuf.Pixbuf.new_from_file_at_scale(str(path), width, height, False)
    data, step, stride = pixbuf.get_pixels(), pixbuf.get_n_channels(), pixbuf.get_rowstride()
    return [tuple(data[y * stride + x * step + k] / 255 for k in range(3)) for y in range(height) for x in range(width)]


def distance(a, b):
    return abs((a - b + 180) % 360 - 180)


def main_colors(path):
    """(tono, viveza) dominante de la imagen y el de su color de contraste."""
    colors = [oklch(p) for p in pixels(path, 96, 54)]
    area, vivid = [0.0] * 36, [0.0] * 36     # el círculo de tonos en 36 porciones
    for _, chroma, hue in colors:
        if chroma > 0.02:
            area[int(hue // 10) % 36] += 1 / len(colors)
            vivid[int(hue // 10) % 36] += chroma / len(colors)

    def around(values, i, reach):
        return sum(values[(i + k) % 36] for k in range(-reach, reach + 1))

    if sum(area) < 0.12:                     # casi sin color: tinta, fotos en blanco y negro
        return (90, 0.004), (90, 0.006)
    main = max(range(36), key=lambda i: around(vivid, i, 2))
    hue = main * 10 + 5
    tint = around(vivid, main, 2) / around(area, main, 2)
    # El contraste: el tono más vivo que quede lejos del dominante y ocupe algo de espacio
    others = [i for i in range(36) if distance(i * 10 + 5, hue) >= 60 and around(area, i, 1) > 0.012]
    if not others:
        return (hue, min(tint, 0.11)), (hue, min(tint, 0.09))
    pop = max(others, key=lambda i: around(vivid, i, 1))
    return (hue, min(tint, 0.11)), (pop * 10 + 5, 0.09)


def from_image(path):
    (hue, tint), (pop_hue, pop) = main_colors(path)
    gray = tint < 0.02
    code = 0.075 if gray else 0.115          # el código siempre lleva tonos separados, aunque la imagen no tenga color

    def syntax(light):
        return [from_oklch(l + light, c, h) for l, c, h in
                ((0.74, 0.15, 22), (0.86, code, 145), (0.85, code, 75), (0.82, code, 245), (0.80, code, 305), (0.85, code * 0.8, 200))]

    normal, bright = syntax(0), syntax(0.04)
    base = {
        "bg": from_oklch(0.18, tint * 0.4, hue),
        "surface": from_oklch(0.235, tint * 0.42, hue),
        "fg": from_oklch(0.95, tint * 0.1, hue),
        "dim": from_oklch(0.77, min(0.03, tint * 0.3), hue),
        "accent": from_oklch(0.82, tint * 0.8, hue),
        "accent2": from_oklch(0.88, tint * 0.45, hue),
        "red": normal[0],
        "yellow": normal[2],
        "selection": from_oklch(0.33, tint * 0.5, hue),
        "inactive": from_oklch(0.36, tint * 0.4, hue),
        "pop": from_oklch(0.84, pop, pop_hue),
    }
    base["c0"] = base["surface"]
    base.update({f"c{i}": c for i, c in enumerate(normal, 1)})
    base["c7"] = from_oklch(0.88, tint * 0.1, hue)
    base["c8"] = base["dim"]
    base.update({f"c{i}": c for i, c in enumerate(bright, 9)})
    base["c15"] = from_oklch(0.98, tint * 0.05, hue)
    return base


def read(folder):
    return {key: quoted or plain for key, quoted, plain in
            re.findall(r'\b(\w+)=(?:"([^"]*)"|(\S+))', (folder / "colors").read_text())}


def worst_background(colors, images, opacity):
    """El punto de la ventana donde peor se lee, con el fondo de pantalla desenfocado detrás."""
    bg = rgb(colors["bg"])
    worst = min if colors["mode"] == "light" else max
    blurred = (tuple(((c - 0.5) * BLUR_CONTRAST + 0.5) * BLUR_BRIGHTNESS[colors["mode"]] for c in p) for p in images)
    return worst((mix(p, bg, opacity) for p in blurred), key=luminance, default=bg)


def readable(color, background, light):
    """Aclara u oscurece lo justo, sin cambiar el tono."""
    end, color = (0, 0, 0) if light else (1, 1, 1), rgb(color)
    for step in range(51):
        out = to_hex(mix(color, end, step / 50))
        if contrast(rgb(out), background) >= CODE:
            break
    return out


def legible(folder, image=None):
    colors = read(folder)
    images = []
    walls = folder / "backgrounds"
    for path in [image] if image else sorted(walls.iterdir()) if walls.is_dir() else []:
        if path.suffix.lower() in TYPES:
            try:
                images += pixels(path, 48, 27)   # reducida así equivale al desenfoque de Hyprland
            except GLib.Error as error:
                print(f"{path}: {error.message}", file=sys.stderr)
    return fit(colors, images)


def text_goal(colors):
    """Los temas suaves (Latte, Everforest) no llegan a TEXT con holgura: se les pide conservar el 85 % del suyo."""
    return min(TEXT, 0.85 * contrast(rgb(colors["fg"]), rgb(colors["bg"])))


def fit(colors, images):
    opacity, fg = GLASS, rgb(colors["fg"])
    while opacity < 1 and contrast(fg, worst_background(colors, images, opacity)) < text_goal(colors):
        opacity = round(opacity + 0.02, 2)
    background = worst_background(colors, images, opacity)
    out = {key: readable(colors[key], background, colors["mode"] == "light") for key in FIXED}
    return {"opacity": f"{opacity:.2f}", **out}


if __name__ == "__main__":
    if len(sys.argv) not in (3, 4) or sys.argv[1] not in ("fondo", "legible"):
        sys.exit(__doc__)
    command, target = sys.argv[1], Path(sys.argv[2])
    if command == "legible":
        print("\n".join(f"{key}={value}" for key, value in legible(target, *map(Path, sys.argv[3:])).items()))
    else:
        try:
            colors = from_image(target)
        except GLib.Error as error:
            sys.exit(f"{target}: {error.message}")
        print("# Generado por theme-colors.py a partir del fondo; se rehace al cambiarlo.")
        print('name="Del fondo"\nmode=dark')
        print("\n".join(f"{key}={value}" for key, value in colors.items()))
        print('vscode_theme="Dark Modern"')
