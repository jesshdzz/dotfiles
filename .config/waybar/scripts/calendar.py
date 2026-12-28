#!/usr/bin/python3
# Panel con el calendario (clic en la hora de la barra). Otro clic, Esc o un clic fuera lo cierran.
# Queda cargado en segundo plano (--hidden, al iniciar sesión) para abrirse al instante.
from ctypes import CDLL
CDLL("libgtk4-layer-shell.so")  # tiene que cargarse antes que GTK
import os
import sys

import gi
gi.require_version("Gdk", "4.0")
gi.require_version("Gtk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, GLib, Gtk, Gtk4LayerShell as Layer

CSS = """
@import url("file://%s/.config/waybar/theme.css");
window { background: transparent; }
.panel {
  margin-top: 10px;
  padding: 16px;
  border: 2px solid @pop;
  border-radius: 18px;
  background: alpha(@bg, 0.88);
  backdrop-filter: blur(12px); /* sin esto GTK le dice a Hyprland que no desenfoque */
  color: @fg;
}
.today-button { padding: 8px 14px; border-radius: 12px; font-size: 20px; font-weight: 800; color: @fg; background: none; box-shadow: none; }
.today-button:hover { background: @surface; }
calendar { border: none; background: none; color: @fg; font-size: 18px; }
calendar > header { border: none; margin-bottom: 8px; }
calendar > header > button { min-width: 36px; min-height: 36px; border-radius: 10px; color: @fg; }
calendar > header > button:hover { background: @surface; }
calendar label.day-name { color: @accent; font-weight: 700; opacity: 1; }
calendar label.day-number { min-width: 54px; min-height: 46px; margin: 1px; border-radius: 12px; }
calendar label.day-number:hover { background: @surface; }
calendar label.day-number.other-month { color: @dim; }
calendar label.day-number:selected { background: @surface; color: @fg; outline: none; }
calendar label.day-number.today { background: @pop; color: @pop_fg; font-weight: 800; box-shadow: none; }
""" % os.path.expanduser("~")


class Panel:
    def __init__(self, app):
        self.provider = Gtk.CssProvider()
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), self.provider, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)

        self.calendar = Gtk.Calendar()
        self.today = Gtk.Button(tooltip_text="Volver a hoy", css_classes=["today-button"])
        self.today.connect("clicked", lambda _: self.calendar.set_date(GLib.DateTime.new_now_local()))
        panel = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10, css_classes=["panel"],
                        halign=Gtk.Align.CENTER, valign=Gtk.Align.START)
        panel.append(self.today)
        panel.append(self.calendar)

        # La ventana ocupa el monitor, transparente, para enterarse de los clics fuera del panel.
        backdrop = Gtk.CenterBox(center_widget=panel)
        click = Gtk.GestureClick()
        click.connect("pressed", lambda _g, _n, x, y: backdrop.pick(x, y, Gtk.PickFlags.DEFAULT) == backdrop and self.hide())
        backdrop.add_controller(click)

        self.window = Gtk.Window(application=app, child=backdrop)
        keys = Gtk.EventControllerKey()
        keys.connect("key-pressed", lambda _c, key, *_: key == Gdk.KEY_Escape and (self.hide() or True))
        self.window.add_controller(keys)

        Layer.init_for_window(self.window)
        Layer.set_namespace(self.window, "calendar")
        Layer.set_layer(self.window, Layer.Layer.TOP)
        Layer.set_keyboard_mode(self.window, Layer.KeyboardMode.ON_DEMAND)
        for edge in (Layer.Edge.TOP, Layer.Edge.BOTTOM, Layer.Edge.LEFT, Layer.Edge.RIGHT):
            Layer.set_anchor(self.window, edge, True)
        self.refresh()
        self.window.realize()  # prepara la GPU antes de la primera apertura

    def refresh(self):
        """En cada apertura: pueden haber cambiado el día o el tema."""
        self.provider.load_from_string(CSS)
        now = GLib.DateTime.new_now_local()
        date = now.format("%A %-d de %B de %Y")
        self.today.set_label(date[0].upper() + date[1:])
        self.calendar.set_date(now)

    def show(self):
        self.refresh()
        self.window.present()
        self.calendar.grab_focus()

    def hide(self):
        self.window.set_visible(False)


def activate(app):
    """El clic llega siempre aquí: la primera vez crea el panel; después lo muestra o lo oculta."""
    if not hasattr(app, "panel"):
        app.hold()
        app.panel = Panel(app)
        if "--hidden" in sys.argv:
            return
    if app.panel.window.get_visible():
        app.panel.hide()
    else:
        app.panel.show()


if __name__ == "__main__":
    app = Gtk.Application(application_id="local.waybar.Calendar")
    app.connect("activate", activate)
    app.run()
