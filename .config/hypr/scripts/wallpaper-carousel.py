#!/usr/bin/python3
# Carrusel para elegir el fondo. Al elegir uno de otro tema se cambia el tema completo.
# ← → o la rueda mueven, Enter o clic aplican, Esc o un clic fuera cierran.
# Queda cargado en segundo plano (--hidden, al iniciar sesión) para abrirse al instante.
from ctypes import CDLL
CDLL("libgtk4-layer-shell.so")  # tiene que cargarse antes que GTK
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import gi
gi.require_version("Gdk", "4.0")
gi.require_version("Gtk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, GdkPixbuf, GLib, Gtk, Gtk4LayerShell as Layer

HOME = Path.home()
THEMES = HOME / ".config/themes"
SCRIPTS = HOME / ".config/hypr/scripts"
CACHE = HOME / ".cache/wallpaper-carousel"
TYPES = {".png", ".jpg", ".jpeg", ".webp"}
WIDE, NARROW, HEIGHT, GAP = 600, 110, 340, 14
DURATION = 280  # ms
DOTS = ("pop", "accent", "accent2", "c2")  # colores de cada tema que se muestran en su etiqueta

CSS = f"""
@import url("file://{HOME}/.config/waybar/theme.css");
/* sin backdrop-filter, GTK le dice a Hyprland que no desenfoque */
window {{ background: alpha(@bg, 0.62); backdrop-filter: blur(12px); }}
@keyframes enter {{
  from {{ opacity: 0; transform: translateY(70px) skewX(-8deg) scale(0.9); }}
  to   {{ opacity: 1; transform: translateY(0) skewX(-8deg) scale(1); }}
}}
@keyframes appear {{ from {{ opacity: 0; }} to {{ opacity: 1; }} }}
.card {{
  min-width: {NARROW}px; min-height: {HEIGHT}px; padding: 0;
  border: 2px solid alpha(@fg, 0.14); border-radius: 16px; background: @surface; box-shadow: none;
  transform: skewX(-8deg);
  filter: brightness(0.55);
  transition: min-width {DURATION}ms cubic-bezier(0.22, 1, 0.36, 1), filter {DURATION}ms ease;
  animation: enter 360ms cubic-bezier(0.22, 1, 0.36, 1) both;
}}
.card:hover {{ filter: brightness(0.85); }}
.card.selected {{ min-width: {WIDE}px; filter: none; }}
/* La imagen se endereza y se amplía lo justo para llenar las esquinas inclinadas */
.card picture {{ transform: skewX(8deg) scale(1.5); transition: transform {DURATION}ms cubic-bezier(0.22, 1, 0.36, 1); }}
.card.selected picture {{ transform: skewX(8deg) scale(1.1); }}
.text {{ animation: appear 300ms ease 120ms both; }}
.name {{ font-size: 19px; font-weight: 700; color: @fg; }}
/* Etiqueta del tema, pintada con la paleta de ese tema */
.chip {{ padding: 7px 16px; border: 1px solid; border-radius: 999px; font-size: 14px; font-weight: 600;
         transition: background-color {DURATION}ms ease, color {DURATION}ms ease, border-color {DURATION}ms ease; }}
.dot {{ min-width: 11px; min-height: 11px; border-radius: 999px; transition: background-color {DURATION}ms ease; }}
.badge {{ padding: 1px 9px; border-radius: 999px; font-size: 11px; font-weight: 800; }}
.help {{ font-size: 13px; color: alpha(@fg, 0.5); }}
""" + "".join(f".delay-{i} {{ animation-delay: {i * 35}ms; }}\n" for i in range(1, 7))  # entran del centro hacia fuera


def read_themes():
    """{carpeta: (colores, fondos)}, con el tema actual primero y «Del fondo», que usa todas las imágenes, al final."""
    current = (THEMES / "current").resolve().name
    themes = {}
    folders = [d for d in THEMES.iterdir() if d.is_dir() and not d.is_symlink()]
    for folder in sorted(folders, key=lambda d: (d.name != current, d.name == "fondo", d.name)):
        colors = {key: quoted or plain for key, quoted, plain in
                  re.findall(r'(\w+)=(?:"([^"]*)"|(\S+))', (folder / "colors").read_text())}
        images = [p.resolve() for p in sorted((folder / "backgrounds").iterdir()) if p.suffix.lower() in TYPES and p.exists()]
        colors.setdefault("pop", colors["accent"])
        colors.setdefault("pop_fg", colors["fg" if colors["mode"] == "light" else "bg"])
        themes[folder.name] = (colors, images)
    return current, themes


def thumbnail(path):
    thumb = CACHE / f"{path.name}-{int(path.stat().st_mtime)}.jpg"
    if not thumb.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        pixbuf = GdkPixbuf.Pixbuf.new_from_file_at_scale(str(path), 720, 405, True)
        tmp = thumb.with_suffix(".tmp")  # con rename no queda una miniatura a medias si se cierra antes
        pixbuf.savev(str(tmp), "jpeg", ["quality"], ["85"])
        tmp.rename(thumb)
    return Gdk.Texture.new_from_filename(str(thumb))


class Carousel:
    def __init__(self, app):
        self.textures = {}
        self.pool = ThreadPoolExecutor(4)
        self.tick = 0
        self.provider = Gtk.CssProvider()
        Gtk.StyleContext.add_provider_for_display(Gdk.Display.get_default(), self.provider, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)

        self.scroller = Gtk.ScrolledWindow(hscrollbar_policy=Gtk.PolicyType.EXTERNAL, vscrollbar_policy=Gtk.PolicyType.NEVER,
                                           propagate_natural_height=True, overflow=Gtk.Overflow.VISIBLE)
        self.name = Gtk.Label(css_classes=["name"])
        self.chip = Gtk.Box(spacing=7, halign=Gtk.Align.CENTER)
        for key in DOTS:
            self.chip.append(Gtk.Box(css_classes=["dot", f"dot-{key}"], valign=Gtk.Align.CENTER))
        self.theme = Gtk.Label(margin_start=4)
        self.badge = Gtk.Label(label="ACTUAL", css_classes=["badge"], valign=Gtk.Align.CENTER, margin_start=4)
        self.chip.append(self.theme)
        self.chip.append(self.badge)
        help_text = Gtk.Label(label="← →  mover     Enter  aplicar     Esc  salir", css_classes=["help"])
        self.text = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        for widget in (self.name, self.chip, help_text):
            self.text.append(widget)
        column = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=14, valign=Gtk.Align.CENTER)
        column.append(self.scroller)
        column.append(self.text)

        self.window = Gtk.Window(application=app, child=column)
        click = Gtk.GestureClick()
        click.connect("released", lambda *_: self.hide())  # los clics en una miniatura no llegan aquí
        self.window.add_controller(click)
        keys = Gtk.EventControllerKey(propagation_phase=Gtk.PropagationPhase.CAPTURE)
        keys.connect("key-pressed", self.on_key)
        self.window.add_controller(keys)
        wheel = Gtk.EventControllerScroll(propagation_phase=Gtk.PropagationPhase.CAPTURE,
                                          flags=Gtk.EventControllerScrollFlags.BOTH_AXES | Gtk.EventControllerScrollFlags.DISCRETE)
        wheel.connect("scroll", lambda _, dx, dy: self.move(1 if dx + dy > 0 else -1) or True)
        self.window.add_controller(wheel)

        Layer.init_for_window(self.window)
        Layer.set_namespace(self.window, "wallpaper-carousel")
        Layer.set_layer(self.window, Layer.Layer.OVERLAY)
        Layer.set_keyboard_mode(self.window, Layer.KeyboardMode.EXCLUSIVE)
        Layer.set_exclusive_zone(self.window, -1)
        for edge in (Layer.Edge.TOP, Layer.Edge.BOTTOM, Layer.Edge.LEFT, Layer.Edge.RIGHT):
            Layer.set_anchor(self.window, edge, True)
        self.build()
        self.window.realize()  # prepara la GPU antes de la primera apertura

    def build(self):
        """Se rehace en cada apertura: el tema, el fondo actual o las carpetas pueden haber cambiado."""
        self.current, self.themes = read_themes()
        items = {}
        for theme, (_, images) in self.themes.items():
            for path in images:
                items.setdefault(path, theme)  # si está en varios temas, gana el actual
        paths = list(items)
        wallpaper = (THEMES / "current-background").resolve()
        start = paths.index(wallpaper) if wallpaper in items else 0
        self.index = len(paths) // 2  # se gira la lista para abrir en el centro, con fondos a ambos lados
        turn = start - self.index
        self.items = [(path, items[path]) for path in paths[turn:] + paths[:turn]]

        # El borde de la elegida y la etiqueta llevan los colores de su tema
        palettes = "".join(
            f".card.selected.theme-{theme} {{ border-color: #{c['pop']}; }}\n"
            f".chip.theme-{theme} {{ background-color: #{c['bg']}; color: #{c['fg']}; border-color: alpha(#{c['pop']}, 0.55); }}\n"
            f".theme-{theme} .badge {{ background: #{c['pop']}; color: #{c['pop_fg']}; }}\n"
            + "".join(f".theme-{theme} .dot-{key} {{ background-color: #{c[key]}; }}\n" for key in DOTS)
            for theme, (c, _) in self.themes.items())
        self.provider.load_from_string(CSS + palettes)

        self.row = Gtk.Box(spacing=GAP, valign=Gtk.Align.CENTER)
        self.cards = []
        for i, (path, theme) in enumerate(self.items):
            picture = Gtk.Picture(content_fit=Gtk.ContentFit.COVER)
            # Dentro de un Overlay la imagen no cuenta para el tamaño: el ancho lo decide el CSS.
            content = Gtk.Overlay(child=Gtk.Box())
            content.add_overlay(picture)
            delay = min(abs(i - self.index), 6)
            card = Gtk.Button(child=content, css_classes=["card", f"theme-{theme}", f"delay-{delay}"],
                              overflow=Gtk.Overflow.HIDDEN, focusable=False)
            card.connect("clicked", lambda _, i=i: self.apply(i))
            self.row.append(card)
            self.cards.append(card)
            if path in self.textures:
                picture.set_paintable(self.textures[path])
            else:
                self.pool.submit(self.load, path, picture)
        self.scroller.set_child(self.row)
        self.select(self.index)

    def load(self, path, picture):
        try:
            texture = thumbnail(path)
        except GLib.Error as error:
            print(f"{path}: {error.message}", flush=True)
            return
        self.textures[path] = texture
        GLib.idle_add(picture.set_paintable, texture)

    def show(self):
        self.build()
        self.text.remove_css_class("text")
        self.text.add_css_class("text")
        self.row.add_tick_callback(self.first_layout)
        self.window.present()

    def hide(self):
        self.window.set_visible(False)

    def first_layout(self, row, _clock):
        width = self.scroller.get_width()
        if not width:
            return GLib.SOURCE_CONTINUE
        if row.get_margin_start() != width // 2:  # hueco para poder centrar la primera y la última
            row.set_margin_start(width // 2)
            row.set_margin_end(width // 2)
            return GLib.SOURCE_CONTINUE
        self.scroller.get_hadjustment().set_value(self.target())
        return GLib.SOURCE_REMOVE

    def target(self):
        return self.index * (NARROW + 4 + GAP) + (WIDE + 4) / 2  # 4 = bordes; el margen ya compensa media pantalla

    def select(self, i):
        self.cards[self.index].remove_css_class("selected")
        self.index = i
        self.cards[i].add_css_class("selected")
        path, theme = self.items[i]
        self.name.set_label(path.stem)
        self.theme.set_label(self.themes[theme][0]["name"])
        self.chip.set_css_classes(["chip", f"theme-{theme}"])
        self.badge.set_visible(theme == self.current)

    def move(self, step):
        i = max(0, min(len(self.items) - 1, self.index + step))
        if i == self.index:
            return
        self.select(i)
        adjustment = self.scroller.get_hadjustment()
        start, end, t0 = adjustment.get_value(), self.target(), GLib.get_monotonic_time()

        def frame(_row, _clock):
            t = min(1, (GLib.get_monotonic_time() - t0) / 1000 / DURATION)
            adjustment.set_value(start + (end - start) * (1 - (1 - t) ** 4))
            if t < 1:
                return GLib.SOURCE_CONTINUE
            self.tick = 0
            return GLib.SOURCE_REMOVE
        if self.tick:
            self.row.remove_tick_callback(self.tick)
        self.tick = self.row.add_tick_callback(frame)

    def apply(self, i):
        path, theme = self.items[i]
        if theme == self.current:
            command = [SCRIPTS / "theme-bg.sh", "set", path]
        else:
            command = [SCRIPTS / "theme-set.sh", theme, path]
        subprocess.Popen(command, start_new_session=True)
        self.hide()

    def on_key(self, _controller, key, *_):
        if key == Gdk.KEY_Escape:
            self.hide()
        elif key in (Gdk.KEY_Left, Gdk.KEY_h):
            self.move(-1)
        elif key in (Gdk.KEY_Right, Gdk.KEY_l):
            self.move(1)
        elif key in (Gdk.KEY_Return, Gdk.KEY_KP_Enter):
            self.apply(self.index)
        else:
            return False
        return True


def activate(app):
    """El atajo llega siempre aquí: la primera vez crea el carrusel; después lo muestra o lo oculta."""
    if not hasattr(app, "carousel"):
        app.hold()
        app.carousel = Carousel(app)
        if "--hidden" in sys.argv:
            return
    if app.carousel.window.get_visible():
        app.carousel.hide()
    else:
        app.carousel.show()


if __name__ == "__main__":
    app = Gtk.Application(application_id="local.hypr.WallpaperCarousel")
    app.connect("activate", activate)
    app.run()
