#!/usr/bin/env bash
# DarkShadow look for Cinnamon. Stays in Cinnamon, keeps animations, adds no background programs.
#   bash rice-cinnamon.sh          apply (backs up your current settings first)
#   bash rice-cinnamon.sh --undo   put back the settings from the last backup
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BKROOT="$HOME/.config/darkshadow-cinnamon-backup"
SPICES="$HOME/.config/cinnamon/spices"
MARK_BEGIN="# >>> darkshadow >>>"; MARK_END="# <<< darkshadow <<<"

strip_block() { [ -f "$1" ] && sed -i '/darkshadow >>>/,/darkshadow <<</d' "$1" || true; }

if [ "${1:-}" = "--undo" ]; then
  last=$(ls -d "$BKROOT"/* 2>/dev/null | tail -1 || true)
  [ -n "$last" ] || { echo "No backup found."; exit 1; }
  dconf load /org/cinnamon/ <"$last/cinnamon.ini"
  dconf reset -f /org/gnome/terminal/ && dconf load /org/gnome/terminal/ <"$last/terminal.ini"
  [ -f "$last/nemo.ini" ] && dconf load /org/nemo/ <"$last/nemo.ini"
  [ -f "$last/gnome-interface.ini" ] && dconf load /org/gnome/desktop/interface/ <"$last/gnome-interface.ini"
  [ -d "$last/spices" ] && cp -a "$last/spices/." "$SPICES/"
  strip_block "$HOME/.bashrc"; strip_block "$HOME/.config/gtk-3.0/gtk.css"
  echo "Restored settings from $last. Press Ctrl+Alt+Esc if the panels look odd."; exit 0
fi

# ---------- 0. backup
BK="$BKROOT/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$BK"
dconf dump /org/cinnamon/ >"$BK/cinnamon.ini"
dconf dump /org/gnome/terminal/ >"$BK/terminal.ini"
dconf dump /org/nemo/ >"$BK/nemo.ini"
dconf dump /org/gnome/desktop/interface/ >"$BK/gnome-interface.ini"
mkdir -p "$BK/spices"; cp -a "$SPICES/." "$BK/spices/" 2>/dev/null || true
cp -a "$HOME/.bashrc" "$BK/bashrc" 2>/dev/null || true
[ -d "$HOME/.config/rofi" ] && cp -a "$HOME/.config/rofi" "$BK/rofi"
echo "Backup: $BK"

# ---------- 1. wallpapers, sounds, rofi theme from the rice zip
ZIP=""
for z in "${RICE_ZIP:-}" "$HOME/Downloads/DarkShadowShell-main.zip" "$HOME/Downloads/Archives/DarkShadowShell-main.zip"; do
  [ -n "$z" ] && [ -f "$z" ] && { ZIP="$z"; break; }
done
WALL="$HOME/Pictures/Wallpapers/DarkShadow"; SND="$HOME/.local/share/sounds/darkshadow"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
if [ -n "$ZIP" ]; then
  unzip -q -o "$ZIP" 'DarkShadowShell-main/wallpapers/*' 'DarkShadowShell-main/config/rofi/*' 'DarkShadowShell-main/sounds/*' -d "$T"
  R="$T/DarkShadowShell-main"
  mkdir -p "$WALL" "$SND"
  cp --update=none "$R"/wallpapers/*.jpg "$WALL/"
  cp --update=none "$R"/sounds/*.wav "$SND/"
fi
# EVA wallpaper if present, else the rice's mono-peaks
EVA="$HOME/Pictures/Wallpapers/EVA/FULLHD-EVA 01 Landscape 3.png"
if [ -f "$EVA" ]; then gsettings set org.cinnamon.desktop.background picture-uri "file://${EVA// /%20}"
elif ! gsettings get org.cinnamon.desktop.background picture-uri | grep -q Wallpapers; then
  [ -f "$WALL/mono-peaks.jpg" ] && gsettings set org.cinnamon.desktop.background picture-uri "file://$WALL/mono-peaks.jpg"
fi
gsettings set org.cinnamon.desktop.background picture-options 'zoom'
gsettings set org.cinnamon.desktop.background.slideshow slideshow-enabled false
# graphics-safe: cut straight to a new wallpaper instead of fading (a fade can flash black on this GPU)
gsettings set org.cinnamon.muffin background-transition 'none'

# ---------- 2. shell theme (reloaded so CSS changes show at once)
mkdir -p "$HOME/.themes/DarkShadow/cinnamon"
cp "$HERE/.themes/DarkShadow/cinnamon/cinnamon.css" "$HOME/.themes/DarkShadow/cinnamon/cinnamon.css"
# graphics-safe: load the shell theme once; only force a reload if it is already active
if [ "$(gsettings get org.cinnamon.theme name)" = "'DarkShadow'" ]; then
  gsettings set org.cinnamon.theme name 'cinnamon'; sleep 2
fi
gsettings set org.cinnamon.theme name 'DarkShadow'
# your apps, icons and cursor (WhiteSur dark, Papirus dark, Bibata), only if installed
[ -d "$HOME/.themes/WhiteSur-Dark-solid" ] && gsettings set org.cinnamon.desktop.interface gtk-theme 'WhiteSur-Dark-solid'
[ -d /usr/share/icons/Papirus-Dark ] && gsettings set org.cinnamon.desktop.interface icon-theme 'Papirus-Dark'
[ -d /usr/share/icons/Bibata-Modern-Classic ] && gsettings set org.cinnamon.desktop.interface cursor-theme 'Bibata-Modern-Classic'
gsettings set org.cinnamon.desktop.wm.preferences theme 'WhiteSur-Dark-solid'
gsettings set org.cinnamon.desktop.wm.preferences button-layout ':minimize,maximize,close'
gsettings set org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'

# ---------- 3. applet settings (written before the layout so they load right)
python3 -I - "$SPICES" <<'PY'
import json, os, sys
sp = sys.argv[1]
def edit(uuid, inst, changes):
    d = os.path.join(sp, uuid); os.makedirs(d, exist_ok=True)
    f = os.path.join(d, f"{inst}.json")
    if os.path.exists(f):
        data = json.load(open(f))
    else:
        schema = f"/usr/share/cinnamon/applets/{uuid}/settings-schema.json"
        data = json.load(open(schema))
        for v in data.values():
            if isinstance(v, dict) and "default" in v: v["value"] = v["default"]
    for k, val in changes.items():
        if k in data: data[k]["value"] = val
    json.dump(data, open(f, "w"), indent=4)
edit("menu@cinnamon.org", 0, {"menu-custom": True, "menu-icon": "linuxmint-logo-ring-symbolic", "menu-icon-size": 18, "menu-label": ""})
edit("calendar@cinnamon.org", 13, {"use-custom-format": True, "custom-format": "%H:%M", "custom-tooltip-format": "%A %-d %B"})
edit("workspace-switcher@cinnamon.org", 20, {"display-type": "buttons", "scroll-behavior": "normal"})
# the sound applet grabs Super+Shift+S; give that key to the screenshot tool
snd = os.path.join(sp, "sound@cinnamon.org", "sound@cinnamon.org.json")
if os.path.exists(snd):
    d = json.load(open(snd)); d.get("keyOpen", {})["value"] = ""; json.dump(d, open(snd, "w"), indent=4)
PY

# ---------- 4. layout: see-through top bar (logo + workspace dots | clock island | tray) + floating dock
gsettings set org.cinnamon panels-enabled "['1:0:top', '2:0:bottom']"
gsettings set org.cinnamon panels-height "['1:32', '2:40']"
gsettings set org.cinnamon panels-autohide "['1:false', '2:intel']"
gsettings set org.cinnamon panels-show-delay "['1:0', '2:0']"
gsettings set org.cinnamon panels-hide-delay "['1:0', '2:300']"
gsettings set org.cinnamon panel-zone-icon-sizes '[{"panelId": 1, "left": 0, "center": 0, "right": 16}, {"panelId": 2, "left": 0, "center": 30, "right": 0}]'
gsettings set org.cinnamon panel-zone-symbolic-icon-sizes '[{"panelId": 1, "left": 18, "center": 18, "right": 16}, {"panelId": 2, "left": 28, "center": 28, "right": 28}]'
gsettings set org.cinnamon enabled-applets "[
 'panel1:left:0:menu@cinnamon.org:0',
 'panel1:left:1:workspace-switcher@cinnamon.org:20',
 'panel1:center:0:calendar@cinnamon.org:13',
 'panel1:right:0:systray@cinnamon.org:3',
 'panel1:right:1:xapp-status@cinnamon.org:4',
 'panel1:right:2:removable-drives@cinnamon.org:7',
 'panel1:right:3:notifications@cinnamon.org:5',
 'panel1:right:4:network@cinnamon.org:10',
 'panel1:right:5:sound@cinnamon.org:11',
 'panel1:right:6:power@cinnamon.org:12',
 'panel2:center:0:grouped-window-list@cinnamon.org:2']"

# ---------- 5. fonts: clean sans for the interface, JetBrains Mono for code
UI_FONT='Noto Sans'; fc-list : family | grep -qx 'Google Sans Flex' && UI_FONT='Google Sans Flex'
gsettings set org.cinnamon.desktop.interface font-name "$UI_FONT 10"
gsettings set org.cinnamon.desktop.wm.preferences titlebar-font "$UI_FONT Bold 10"
gsettings set org.nemo.desktop font "$UI_FONT 10"
MONO=''
if fc-list | grep -qi 'JetBrains Mono'; then MONO='JetBrains Mono 11'
  gsettings set org.gnome.desktop.interface monospace-font-name "$MONO"; fi

# ---------- 6. terminal: rice palette, JetBrains Mono, a little see-through, padding like kitty
P=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")
D="/org/gnome/terminal/legacy/profiles:/:$P/"
dconf write "$D"use-theme-colors false
dconf write "$D"background-color "'#131313'"
dconf write "$D"foreground-color "'#e2e2e2'"
dconf write "$D"palette "['#131313','#ffb4ab','#e2e2e2','#ffffff','#c6c6c6','#e2e2e2','#ffffff','#e2e2e2','#919191','#ffb4ab','#e2e2e2','#ffffff','#c6c6c6','#e2e2e2','#ffffff','#e2e2e2']"
dconf write "$D"bold-is-bright true
dconf write "$D"cursor-shape "'ibeam'"
# just a touch see-through (5%): enough to hint at the wallpaper, light on the GPU
dconf write "$D"use-transparent-background true
dconf write "$D"background-transparency-percent 5
dconf write "$D"scrollbar-policy "'never'"
dconf write /org/gnome/terminal/legacy/default-show-menubar false
if [ -n "$MONO" ]; then dconf write "$D"use-system-font false; dconf write "$D"font "'$MONO'"; fi
mkdir -p "$HOME/.config/gtk-3.0"; strip_block "$HOME/.config/gtk-3.0/gtk.css"
printf '/* darkshadow >>> */\nvte-terminal { padding: 10px 12px; }\n/* darkshadow <<< */\n' >>"$HOME/.config/gtk-3.0/gtk.css"

# ---------- 7. rofi launcher + wallpaper picker
mkdir -p "$HOME/.local/bin"
install -m 755 "$HERE/.local/bin/rice-walls" "$HOME/.local/bin/rice-walls"
if [ -n "$ZIP" ]; then
  mkdir -p "$HOME/.config/rofi"; cp "$R"/config/rofi/*.rasi "$HOME/.config/rofi/"
  sed -i -e 's/border-radius: 12px;/border-radius: 18px;/' -e 's/width: 500;/width: 620;/' "$HOME/.config/rofi/config.rasi"
  [ "$UI_FONT" = "Google Sans Flex" ] && sed -i "s/font: \"JetBrains Mono 11\";/font: \"Google Sans Flex 11\";/" "$HOME/.config/rofi/config.rasi"
fi

# ---------- 8. keys like the rice (only free keys; Super+L moves from Looking Glass to Lock)
K=/org/cinnamon/desktop/keybindings
add_key() { # id name command binding
  local list; list=$(dconf read $K/custom-list || true); [ -z "$list" ] && list="@as []"
  case "$list" in *"'$1'"*) ;; *)
    if [ "$list" = "@as []" ]; then list="['$1']"; else list="${list%]}, '$1']"; fi
    dconf write $K/custom-list "$list" ;; esac
  dconf write $K/custom-keybindings/$1/name "'$2'"
  dconf write $K/custom-keybindings/$1/command "'$3'"
  dconf write $K/custom-keybindings/$1/binding "['$4']"
}
add_key darkshadow-rofi     'App launcher'     'rofi -show drun'                        '<Super>r'
add_key darkshadow-walls    'Wallpaper picker' "$HOME/.local/bin/rice-walls"            '<Super>w'
add_key darkshadow-term     'Terminal'         'gnome-terminal'                         '<Super>Return'
add_key darkshadow-browser  'Web browser'      'sensible-browser'                       '<Super>b'
gsettings set org.cinnamon.desktop.keybindings.wm close "['<Alt>F4', '<Super>q']"
gsettings set org.cinnamon.desktop.keybindings.wm toggle-fullscreen "['<Super>f']"
gsettings set org.cinnamon.desktop.keybindings.media-keys area-screenshot-clip "['<Control><Shift>Print', '<Super><Shift>s']"
gsettings set org.cinnamon.desktop.keybindings looking-glass-keybinding "['<Super><Alt>l']"
gsettings set org.cinnamon.desktop.keybindings.media-keys screensaver "['<Control><Alt>l', 'XF86ScreenSaver', '<Super>l']"

# ---------- 9. desktop: no icons (rice desktop is clean, saves ~75 MB), big stacked clock
gsettings set org.nemo.desktop desktop-layout 'false::false'
gsettings set org.nemo.desktop show-desktop-icons false
# no desktop clock (the top bar has one)
gsettings set org.cinnamon enabled-desklets "[]"

# ---------- 10. lock screen and sounds
gsettings set org.cinnamon.desktop.screensaver font-time "$UI_FONT Bold 96"
gsettings set org.cinnamon.desktop.screensaver font-date "$UI_FONT 20"
gsettings set org.cinnamon.desktop.screensaver use-custom-format true
gsettings set org.cinnamon.desktop.screensaver time-format '%H:%M'
gsettings set org.cinnamon.desktop.screensaver date-format '%A %-d %B'
[ -f "$SND/ping.wav" ] && gsettings set org.cinnamon.sounds notification-file "$SND/ping.wav"

# ---------- 11. terminal prompt (two lines, red arrow after an error)
strip_block "$HOME/.bashrc"
cat >>"$HOME/.bashrc" <<EOF
$MARK_BEGIN
__ds_ps1() { local s=\$? d='\[\e[38;5;242m\]' b='\[\e[1;38;5;253m\]' a='\[\e[38;5;250m\]' r='\[\e[0m\]'
  [ \$s -ne 0 ] && a='\[\e[38;2;255;180;171m\]'
  PS1="\n\${d}╭ \${b}\w\${r}\n\${d}╰\${a}❯\${r} "; }
PROMPT_COMMAND="__ds_ps1\${PROMPT_COMMAND:+; \$PROMPT_COMMAND}"
$MARK_END
EOF

echo
echo "Done. Super+R apps · Super+W wallpapers · Super+Return terminal · Super+Q close · Super+L lock · Super+Shift+S screenshot"
echo "If anything looks half-applied, press Ctrl+Alt+Esc (windows stay open).  Undo: bash rice-cinnamon.sh --undo"
