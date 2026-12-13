# DarkShadow

My Linux Mint Cinnamon rice. Near-black glass shell, mono icons, an accent colour pulled from the wallpaper, and an Apple Music style Now Playing popup that controls my phone over KDE Connect. It's still stock Cinnamon underneath, so the animations stay.

![desktop](screenshots/desktop.webp)

## Details

| | |
|---|---|
| Distro | Linux Mint (Cinnamon, X11) |
| Shell theme | DarkShadow (custom, `.themes/DarkShadow`) |
| GTK theme | WhiteSur-Dark-solid |
| Icons | GlassMint-Mono with Mint-Y-Grey folders |
| Cursor | Bibata-Modern-Classic |
| Fonts | Google Sans Flex (UI), JetBrains Mono (terminal) |
| Launcher | rofi |
| Visualiser | cava |
| Browser | Firefox with a custom userChrome |
| Login / boot | slick-greeter config + a custom GRUB theme |

## What's in here

```
.local/bin/nowplaying        Now Playing popup (Python + GTK3). Super+A
.local/bin/rice-colours      takes one accent from the wallpaper and recolours panel, menus, terminal, rofi, Firefox
.local/bin/rice-walls        rofi wallpaper picker with thumbnails. Super+W
.local/bin/fetch, fetch-render   terminal greeter image (chafa), cached so terminals open instantly
.local/bin/visualiser        cava in the rice colours
.local/bin/clip-images       saves copied images to ~/Pictures/Clipboard, trashes them after an hour
.themes/DarkShadow/cinnamon/ shell theme (cinnamon.template.css is what rice-colours fills in)
.local/share/cinnamon/desklets/darkshadow-clock@local   big stacked desktop clock
.config/rofi, .config/cava   launcher and visualiser configs
firefox/                     user.js + chrome/ (userChrome, userContent, colours)
grub/                        GRUB theme
login/slick-greeter.conf     login screen
lutris/gtk.css               Lutris-only theme
cinnamon-settings/keybindings.ini   custom shortcuts (dconf dump)
bashrc-prompt-snippet.sh     two-line prompt; arrow turns red when a command fails
bashrc-fetch-snippet.sh      runs fetch once per terminal
rice-cinnamon.sh             applies the panel layout, applets and theme settings (has --undo)
```

## Now Playing

- The cover runs edge to edge and fades into a blurred copy of itself. Press T to switch between glass, artwork and clear.
- Works with any MPRIS player on the PC, or your phone through KDE Connect: seeking, prev/next, phone volume.
- Cover lookup: the song's embedded art on the phone → album folder image → KDE Connect → iTunes → Deezer → YouTube (exact title + artist match only).
- About 85 MB while open, nothing when closed. Image work runs in a short-lived helper.

## Install

Dependencies: `python3-gi`, `gir1.2-gtk-3.0`, `python3-cairo`, `rofi`, `cava`, `chafa`, `imagemagick`. KDE Connect is optional, for phone control.

```bash
cp -r .local .config .themes ~/
chmod +x ~/.local/bin/*
cat bashrc-prompt-snippet.sh bashrc-fetch-snippet.sh >> ~/.bashrc
bash rice-cinnamon.sh          # panel layout and theme; `bash rice-cinnamon.sh --undo` to revert
```

- Replace `YOUR_USER` in `cinnamon-settings/keybindings.ini` and the `.desktop` file, then `dconf load /org/cinnamon/desktop/keybindings/ < cinnamon-settings/keybindings.ini`.
- Firefox: copy `firefox/user.js` and `firefox/chrome/` into your profile folder and set `toolkit.legacyUserProfileCustomizations.stylesheets` to true.
- `fetch` reads a picture from `~/.config/fetch/image.png`. Put your own there.
- Wallpapers aren't included. Put yours in `~/Pictures/Wallpapers`.
