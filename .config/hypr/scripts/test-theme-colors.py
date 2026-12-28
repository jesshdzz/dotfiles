#!/usr/bin/python3
"""Comprueba que el código se lee en todos los temas: test-theme-colors.py"""
import importlib.util
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("tc", HERE / "theme-colors.py")
tc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tc)
THEMES, WALLPAPERS = Path.home() / ".config/themes", Path.home() / "Imágenes/Wallpapers"


def check(name, colors, images):
    out = tc.fit(colors, images)
    back = tc.worst_background(colors, images, float(out["opacity"]))
    text = tc.contrast(tc.rgb(colors["fg"]), back)
    code = min(tc.contrast(tc.rgb(out[k]), back) for k in tc.FIXED)
    assert text >= tc.text_goal(colors) and text >= 6, f"{name}: texto {text:.1f}"
    assert code >= tc.CODE, f"{name}: código {code:.1f}"
    assert tc.GLASS <= float(out["opacity"]) <= 1, name
    for key in tc.FIXED:                       # corregir no cambia el tono (salvo en grises, que casi no tienen)
        _, before, h1 = tc.oklch(tc.rgb(colors[key]))
        _, after, h2 = tc.oklch(tc.rgb(out[key]))
        assert before < 0.03 or after < 0.03 or tc.distance(h1, h2) < 25, f"{name}: {key} cambió de tono"
    comment = tc.contrast(tc.rgb(out["dim"]), back)
    assert text / comment >= 1.25, f"{name}: los comentarios se confunden con el texto ({text:.1f} y {comment:.1f})"
    return out["opacity"], text, code


def blur(path):
    return tc.pixels(path, 48, 27)


for folder in sorted(d for d in THEMES.iterdir() if d.is_dir() and not d.is_symlink() and d.name != "fondo"):
    images = [p for path in (folder / "backgrounds").iterdir() for p in blur(path)]
    print(f"{folder.name:18} opacidad {{}} · texto {{:.1f}} · código {{:.1f}}".format(*check(folder.name, tc.read(folder), images)))

walls = [p for p in sorted(WALLPAPERS.iterdir()) if p.suffix.lower() in tc.TYPES]
results = [check(p.name, {**tc.from_image(p), "mode": "dark"}, blur(p)) for p in walls]
print(f"Del fondo          {len(walls)} imágenes · opacidad máx. {max(r[0] for r in results)} · código mín. {min(r[2] for r in results):.1f}")

# Una imagen en blanco y negro no inventa color
gray = tc.from_image(WALLPAPERS / "wallpaperflare.com_wallpaper3.jpg")
assert all(tc.oklch(tc.rgb(gray[k]))[1] < 0.02 for k in ("bg", "fg", "accent", "pop")), gray
# Una pared blanca detrás de un tema oscuro
check("blanco", {**gray, "mode": "dark"}, [(1, 1, 1)])

with tempfile.TemporaryDirectory() as tmp:     # imagen dañada o inexistente: error claro y nada en la salida
    broken = Path(tmp) / "Año 1. rota.png"
    broken.write_bytes(b"no soy una imagen")
    for path in (broken, Path(tmp) / "no existe.png"):
        run = subprocess.run([HERE / "theme-colors.py", "fondo", path], capture_output=True, text=True)
        assert run.returncode != 0 and not run.stdout and path.name in run.stderr, run
print("Todo bien")
