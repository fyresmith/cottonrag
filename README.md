<div align="center">

<img src="assets/icon.svg" width="128" alt="Cottonrag icon: a sheet of paper with one corner peeled back">

# Cottonrag

**Make your whole screen look like paper.**

Soft whites, dark ink and a fine cotton grain, over every app, at full refresh rate.<br>
Free and open source, for Linux and macOS.

[![Release](https://img.shields.io/github/v/release/fyresmith/cottonrag?style=flat-square&color=C08F4F&label=release)](https://github.com/fyresmith/cottonrag/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/fyresmith/cottonrag/ci.yml?branch=main&style=flat-square&label=build)](https://github.com/fyresmith/cottonrag/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-5B564C?style=flat-square)](LICENSE)

[**Download**](https://github.com/fyresmith/cottonrag/releases/latest) · [Looks](#looks) · [Install](#install) · [How it works](#how-it-works) · [Questions](#questions)

<br>

<img src="docs/images/hero.webp" alt="A desktop turned to paper, with one corner peeled back to show the bright original underneath">

</div>

## Why

Screens are bright, glossy and blue-white. Paper is none of those, and it is still
the nicest thing to read on. Cottonrag brings the screen closer to the page: white
becomes a warm sheet, black becomes ink, and a still, faint grain sits over
everything, photos and dark windows included.

It isn't an app you read *in*. It covers your browser, your editor, your mail, all of it.

<img src="docs/images/grain.webp" alt="Close-up at double size: serif text on a page with visible cotton grain">

<div align="center"><sub>Up close, at twice actual size. The grain is laid out in millimetres, so it stays the same size on every display.</sub></div>

## Looks

<table>
<tr>
<td align="center" width="25%"><img src="docs/images/look-off.webp" alt="Off: the same desktop, your screen as it was"><br><b>Off</b><br><sub>your screen as it was</sub></td>
<td align="center" width="25%"><img src="docs/images/look-paper.webp" alt="Paper: the same desktop, warm sheet, dark ink"><br><b>Paper</b><br><sub>warm sheet, dark ink</sub></td>
<td align="center" width="25%"><img src="docs/images/look-matte.webp" alt="Matte: the same desktop, paper that keeps color"><br><b>Matte</b><br><sub>paper that keeps color</sub></td>
<td align="center" width="25%"><img src="docs/images/look-eink.webp" alt="E-ink: the same desktop, cool gray reader"><br><b>E-ink</b><br><sub>cool gray reader</sub></td>
</tr>
<tr>
<td align="center" width="25%"><img src="docs/images/look-sunset.webp" alt="Sunset: the same desktop, soft and warm"><br><b>Sunset</b><br><sub>soft and warm</sub></td>
<td align="center" width="25%"><img src="docs/images/look-amber.webp" alt="Amber: the same desktop, evening"><br><b>Amber</b><br><sub>evening</sub></td>
<td align="center" width="25%"><img src="docs/images/look-ember.webp" alt="Ember: the same desktop, late night"><br><b>Ember</b><br><sub>late night</sub></td>
<td align="center" width="25%"><img src="docs/images/look-red.webp" alt="Red: the same desktop, keeps your night vision"><br><b>Red</b><br><sub>keeps your night vision</sub></td>
</tr>
</table>

Choose one, or let it **follow the day**: paper in the morning, amber in the
evening, ember at night, each fading slowly into the next. You set the times.

## Keep one window in color

Editing a photo? Watching something? Switch that window back to full color and
leave the rest of the desktop as paper. Windows on top of it stay paper too.

<img src="docs/images/window-in-color.webp" alt="A paper desktop where only the photo window is in full color">

## The panel

A page icon in the macOS menu bar or the Omarchy bar. **Click** for the controls,
**right-click** to turn paper on or off.

<div align="center">
<img src="docs/images/panel-macos.webp" height="440" alt="The panel on macOS">
&nbsp;&nbsp;&nbsp;
<img src="docs/images/panel-omarchy.webp" height="440" alt="The panel on Omarchy">
<br><sub>macOS, and Omarchy (seen through the matte look)</sub>
</div>

## Install

Get the file for your system from the [**latest release**](https://github.com/fyresmith/cottonrag/releases/latest).

### macOS 14 or later

1. Unzip it and move **Cottonrag** to Applications.
2. Open it. macOS will refuse the first time, because the app isn't notarized by Apple.
3. Go to **System Settings → Privacy & Security** and choose **Open Anyway**.

It runs on Apple silicon and Intel, and asks for no permissions.

### Linux with Hyprland

```sh
tar xf cottonrag-*-linux-x86_64.tar.gz
cd cottonrag-*-linux-x86_64
./install.sh
```

This goes in `~/.local/bin` and needs no root. On [Omarchy](https://omarchy.org) it adds
the bar panel as well. `./uninstall.sh` removes it.

<details>
<summary><b>Build from source</b></summary>

```sh
git clone https://github.com/fyresmith/cottonrag
cd cottonrag
./install.sh      # Linux: needs Rust
mac/build.sh      # macOS: needs Xcode; the app lands in mac/dist
```

</details>

## The command (Linux)

```sh
cottonrag toggle            # on or off
cottonrag mode eink         # any look, or auto to follow the day
cottonrag color             # keep the focused window in color; again to undo
cottonrag brightness -5     # dim the picture, not the backlight
cottonrag texture 30        # grain strength
cottonrag levels 16         # sixteen grays, like an e-reader
cottonrag invert            # swap light and dark
cottonrag autostart on      # start at login
cottonrag restore           # put the screen back if anything goes wrong
```

Bind it to a key:

```lua
-- hyprland.lua
hl.bind("SUPER + CTRL + Y", hl.dsp.exec_cmd("cottonrag toggle"))
```

```ini
# hyprland.conf
bind = SUPER CTRL, Y, exec, cottonrag toggle
```

You can also design your own look. White becomes `paper`, black becomes `ink`:

```toml
# ~/.config/cottonrag/config.toml
[modes.sepia]
paper = "#E9DABD"
ink = "#3A2A1C"
saturation = 0.2
texture = 0.7
```

Every option is in [the example config](contrib/config.example.toml).

## What works where

| | Linux (Hyprland) | macOS |
|---|:---:|:---:|
| Seven looks, grain, brightness, invert | ✓ | ✓ |
| Follow the day | ✓ | ✓ |
| Windows in color | ✓ | ✓ |
| Start at login | ✓ | ✓ |
| Screenshots keep true colors | ✓ | depends on the tool |
| Command line | ✓ | |
| Your own looks | ✓ | |
| Fewer gray levels | ✓ | |
| Hold the backlight steady | ✓ | |

KDE and GNOME aren't supported yet. [Help is welcome](CONTRIBUTING.md).

## How it works

Every pixel goes through the same short recipe: take its lightness, lay it between
the ink and the paper color, then add grain.

- **On Hyprland** it is one screen shader, applied as the desktop is drawn. Only the
  parts that change are redrawn, so a still page costs almost nothing.
- **On macOS** a click-through window asks the system's own compositor to do the
  color work. Your screen is never recorded, and its pixels never reach the app.

There is no network code in it: no account, no analytics, nothing to phone home with.
The maths and the measured GPU cost are in [docs/COLOR.md](docs/COLOR.md).

## Questions

<details>
<summary><b>Will it help my eyes?</b></summary>

Many people find a softer screen more comfortable. Cottonrag makes no medical
claims, and it can't make a backlit screen reflective like real e-ink.
</details>

<details>
<summary><b>Everything looks dark gray. Is that right?</b></summary>

You're probably using a dark theme. Paper looks best with light themes, or try
**Swap light and dark**.
</details>

<details>
<summary><b>The grain stays still while windows move under it.</b></summary>

It does: it belongs to the screen, not the window. If you notice it when changing
workspaces on Hyprland, turn on **Switch workspaces instantly**, or lower the grain.
</details>

<details>
<summary><b>The color area lags behind a window I'm dragging.</b></summary>

Neither system announces a window's position while it is being dragged, so Cottonrag
has to look, and can trail by a moment. On Hyprland, menus over a color window also
show in color.
</details>

<details>
<summary><b>Can I use it with a night light?</b></summary>

Turn the other one off, or colors shift twice. Amber and Ember do the same job.
</details>

<details>
<summary><b>My screen flickers when dimmed. Can this help?</b></summary>

On Linux, perhaps. Some screens dim by switching the backlight on and off quickly.
`hold_backlight` keeps it at full and dims the picture instead. That uses more power
and lowers contrast, and can't fix a screen that flickers at full brightness.
</details>

<details>
<summary><b>Could a macOS update break it?</b></summary>

Yes. macOS has no public way to do this without recording the screen, so it uses two
private classes, `CABackdropLayer` and `CAFilter`. If they disappear, the app says so
and leaves your screen alone. A few private calls also hold the paper still while you
swipe between Spaces; without them the look can drop out until you change it.
</details>

<details>
<summary><b>Why is it called Cottonrag?</b></summary>

Fine paper is made from cotton rag, the fibre of old cloth. It is soft, strong, and
never quite white.
</details>

## Contributing

Bug reports, new looks and ports are all welcome. Start with
[CONTRIBUTING.md](CONTRIBUTING.md), or say hello in
[Discussions](https://github.com/fyresmith/cottonrag/discussions).

## License

[MIT](LICENSE). Inspired by [Phos](https://phosapp.co), a paper screen app for the Mac;
Cottonrag is an independent project and shares no code with it.
