#!/usr/bin/env bash
# Aplica el tema actual a apps externas: Neovim, VS Code, Brave/Chrome, Starship, cava e iconos.
# Lo llama theme-set.sh; también se puede ejecutar solo.
THEMES="$HOME/.config/themes"
# shellcheck disable=SC1091
source "$THEMES/current-colors"

############################
# Neovim (NvChad)
############################
# El tema es siempre lua/themes/tema.lua, que lee current-colors. Se recompila y se avisa a los Neovim abiertos.
if command -v nvim >/dev/null; then
  nvim --headless "+lua require('base46').compile()" +qa >/dev/null 2>&1
  for sock in "${XDG_RUNTIME_DIR:-/run/user/$UID}"/nvim.*; do
    [[ -S "$sock" ]] || continue
    timeout 2 nvim --server "$sock" --remote-expr \
      "execute('lua pcall(function() package.loaded[\"themes.tema\"] = nil; require(\"base46\").load_all_highlights() end)')" >/dev/null 2>&1 &
  done
fi

############################
# VS Code
############################
vsconf="$HOME/.config/Code/User/settings.json"
if [[ -f "$vsconf" && -n "${vscode_theme:-}" && ! -f "$THEMES/.no-vscode" ]]; then
  if [[ -n "${vscode_ext:-}" ]] && ! ls "$HOME/.vscode/extensions" 2>/dev/null | grep -qi "^${vscode_ext}-"; then
    code --install-extension "$vscode_ext" >/dev/null 2>&1 &
  fi
  python3 - "$vsconf" "$vscode_theme" "$THEMES/current-colors" "$(basename "$(readlink "$THEMES/current")")" <<'PY'
import json, re, sys
path, theme, palette, folder = sys.argv[1:]
c = {k: "#" + v for k, v in re.findall(r"\b(\w+)=([0-9a-f]{6})\b", open(palette, encoding="utf-8").read())}
before = t = open(path, encoding="utf-8").read()

line = f'"workbench.colorTheme": "{theme}"'
if re.search(r'"workbench\.colorTheme"\s*:\s*"[^"]*"', t):
    t = re.sub(r'"workbench\.colorTheme"\s*:\s*"[^"]*"', lambda _: line, t, count=1)
else:
    t = re.sub(r"^\s*\{", lambda _: "{\n  " + line + ",", t, count=1)

# Lo generado va entre marcas; el resto de los ajustes no se toca
START, END = "// TEMA-INICIO (generado por theme-apps.sh)", "// TEMA-FIN"
t = re.sub(r"\n[ \t]*" + re.escape(START) + r".*?" + re.escape(END), "", t, flags=re.S)

def insert(opening, key, value):
    global t
    block = f"\n  {START}\n  {json.dumps(key)}: {json.dumps(value)},\n  {END}"
    t = re.sub(opening, lambda m: m[0] + block, t, count=1)

tokens = {"comments": c["dim"]}           # los temas de VS Code suelen dejarlos demasiado apagados
if folder == "fondo":                     # sin tema propio en VS Code: se pinta entero
    tokens |= {"strings": c["c2"], "keywords": c["c5"], "functions": c["c4"], "types": c["c3"],
               "numbers": c["c3"], "variables": c["fg"]}
    ui = {}
    for value, keys in {
        c["bg"]: "editor.background editorGutter.background terminal.background panel.background tab.activeBackground "
                 "breadcrumb.background titleBar.activeBackground titleBar.inactiveBackground activityBar.background "
                 "statusBar.background statusBar.noFolderBackground editorGroupHeader.tabsBackground tab.inactiveBackground "
                 "sideBar.background sideBarSectionHeader.background activityBarBadge.foreground badge.foreground button.foreground",
        c["surface"]: "editorWidget.background quickInput.background menu.background input.background dropdown.background "
                      "notifications.background editorHoverWidget.background editorSuggestWidget.background sideBar.border "
                      "panel.border activityBar.border titleBar.border statusBar.border editorGroup.border tab.border "
                      "editorGroupHeader.tabsBorder editor.lineHighlightBackground list.hoverBackground",
        c["selection"]: "editor.selectionBackground list.activeSelectionBackground list.inactiveSelectionBackground menu.selectionBackground",
        c["fg"]: "foreground editor.foreground sideBar.foreground statusBar.foreground titleBar.activeForeground "
                 "tab.activeForeground activityBar.foreground terminal.foreground list.activeSelectionForeground editorLineNumber.activeForeground",
        c["dim"]: "tab.inactiveForeground titleBar.inactiveForeground activityBar.inactiveForeground editorLineNumber.foreground descriptionForeground",
        c["pop"]: "focusBorder tab.activeBorderTop activityBar.activeBorder activityBarBadge.background badge.background "
                  "button.background progressBar.background editorCursor.foreground panelTitle.activeBorder",
    }.items():
        ui |= dict.fromkeys(keys.split(), value)
    names = "Black Red Green Yellow Blue Magenta Cyan White".split()
    ui |= {f"terminal.ansi{'Bright' * (i > 7)}{names[i % 8]}": c[f"c{i}"] for i in range(16)}
    if '"workbench.colorCustomizations"' in t:
        insert(r'"workbench\.colorCustomizations"\s*:\s*\{', f"[{theme}]", ui)
    else:
        insert(r"^\s*\{", "workbench.colorCustomizations", {f"[{theme}]": ui})
if '"editor.tokenColorCustomizations"' not in t:   # si ya hay unos propios, mandan
    insert(r"^\s*\{", "editor.tokenColorCustomizations", tokens)
if t != before:
    open(path, "w", encoding="utf-8").write(t)
PY
fi

############################
# Brave y Chrome (color del navegador por política)
############################
policy="{\"BrowserThemeColor\": \"#$bg\"}"
for f in /etc/brave/policies/managed/hypr-theme.json /etc/opt/chrome/policies/managed/hypr-theme.json; do
  [[ -w "$f" ]] && printf '%s\n' "$policy" > "$f"
done
pgrep -f /opt/brave-origin-bin/brave >/dev/null && brave-origin --refresh-platform-policy --no-startup-window >/dev/null 2>&1 &
pgrep -f /opt/google/chrome/chrome >/dev/null && google-chrome-stable --refresh-platform-policy --no-startup-window >/dev/null 2>&1 &

############################
# Iconos (Papirus claro/oscuro)
############################
if [[ -d /usr/share/icons/Papirus-Dark ]]; then
  if [[ "$mode" == light ]]; then icons=Papirus-Light; else icons=Papirus-Dark; fi
  gsettings set org.gnome.desktop.interface icon-theme "$icons"
  sed -i "s/^icon-theme=.*/icon-theme=$icons/" "$HOME/.config/fuzzel/fuzzel.ini"
fi

############################
# Starship (prompt)
############################
mkdir -p "$HOME/.config"
python3 - "$HOME/.config/starship.toml" "$bg" "$surface" "$fg" "$dim" "$accent" "$accent2" "$red" "$yellow" "$c2" "$c6" <<'PY'
import sys
out, bg, surface, fg, dim, accent, accent2, red, yellow, green, cyan = sys.argv[1:]
L, R = chr(0xE0B6), chr(0xE0B4)          # tapas redondeadas (Nerd Font)
folder, branch, clock = chr(0xF024B), chr(0xF062C), chr(0xF0954)
arrow = chr(0x276F)                       # ❯
toml = f'''# Prompt · generado por theme-apps.sh con los colores del tema actual
"$schema" = "https://starship.rs/config-schema.json"
add_newline = true
palette = "tema"

format = """
[{L}](accent)$directory[{R}](fg:accent bg:surface)$git_branch$git_status[{R}](fg:surface)\\
$python$nodejs$rust$golang$java$c$lua\\
$fill$cmd_duration$time
$character"""

[palettes.tema]
bg = "#{bg}"
surface = "#{surface}"
fg = "#{fg}"
dim = "#{dim}"
accent = "#{accent}"
accent2 = "#{accent2}"
red = "#{red}"
yellow = "#{yellow}"
green = "#{green}"
cyan = "#{cyan}"

[fill]
symbol = " "

[directory]
style = "bold fg:bg bg:accent"
format = "[{folder} $path ]($style)[$read_only]($read_only_style)"
read_only = " 󰌾"
read_only_style = "fg:red bg:accent"
truncation_length = 3
truncation_symbol = "…/"
home_symbol = "~"

[git_branch]
symbol = "{branch}"
style = "fg:accent2 bg:surface"
format = "[ $symbol $branch]($style)"

[git_status]
style = "fg:yellow bg:surface"
format = "[( $all_status$ahead_behind) ]($style)"

[python]
format = "[ $symbol($version)]( fg:yellow)"
symbol = "󰌠 "
[nodejs]
format = "[ $symbol($version)](fg:green)"
symbol = "󰎙 "
[rust]
format = "[ $symbol($version)](fg:red)"
symbol = "󱘗 "
[golang]
format = "[ $symbol($version)](fg:cyan)"
symbol = "󰟓 "
[java]
format = "[ $symbol($version)](fg:red)"
symbol = "󰬷 "
[c]
format = "[ $symbol($version)](fg:accent)"
symbol = "{chr(0xF0671)} "
[lua]
format = "[ $symbol($version)](fg:accent)"
symbol = "󰢱 "

[cmd_duration]
min_time = 2000
format = "[ $duration ](fg:yellow)"

[time]
disabled = false
time_format = "%H:%M"
format = "[{clock} $time](fg:dim)"

[character]
success_symbol = "[{arrow}](bold fg:accent)"
error_symbol = "[{arrow}](bold fg:red)"
vimcmd_symbol = "[{chr(0x276E)}](bold fg:accent2)"
'''
open(out, "w", encoding="utf-8").write(toml)
PY

############################
# cava (visualizador de la barra)
############################
mkdir -p "$HOME/.config/cava"
cat > "$HOME/.config/cava/waybar.conf" <<CONF
# Generado por theme-apps.sh (lo usa ~/.config/waybar/scripts/cava.sh)
[general]
bars = 14
framerate = 30
sensitivity = 100
[input]
method = pipewire
source = auto
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
bar_delimiter = 59
channels = mono
[smoothing]
noise_reduction = 77
CONF
cat > "$HOME/.config/cava/config" <<CONF
# cava en la terminal · colores del tema actual (generado por theme-apps.sh)
[color]
gradient = 0
foreground = '#${pop:-$accent}'
CONF
exit 0
