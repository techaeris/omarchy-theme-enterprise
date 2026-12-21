<div align="center">

<img src="assets/hero.webp" alt="ENTERPRISE: LCARS Edition Theme for Omarchy 4.6+ Hero Banner" width="100%" />

# ENTERPRISE: LCARS Edition for Omarchy

**A Starfleet TNG LCARS dark desktop theme spanning NX-01 through NCC-1701-J for Omarchy 4.6+, Arch Linux & Hyprland**

[![Omarchy 4.6+](https://img.shields.io/badge/Omarchy-4.6%2B-ff9933?style=for-the-badge&labelColor=06070a)](https://omarchy.org/)
[![Mode: Dark](https://img.shields.io/badge/Mode-Dark-f2f4fa?style=for-the-badge&labelColor=06070a)](#color-palette--tng-lcars-contrast-matrix)
[![Hyprland](https://img.shields.io/badge/Hyprland-LCARS%2045%C2%B0-9999ff?style=for-the-badge&labelColor=06070a)](https://hyprland.org/)
[![Cursors](https://img.shields.io/badge/Cursors-LCARS--1701-88ccff?style=for-the-badge&labelColor=06070a)](#custom-cursor-pack--lcars-1701)
[![License: MIT](https://img.shields.io/badge/License-MIT-99cc66?style=for-the-badge&labelColor=06070a)](LICENSE)
[![More Themes](https://img.shields.io/badge/Techaeris-Omarchy%20Themes-cc99cc?style=for-the-badge&labelColor=06070a)](https://techaeris.com/omarchy-themes-github/)

<br />

### Quick One-Line Install (Omarchy 4.6+)

```bash
omarchy-theme-install https://github.com/techaeris/omarchy-theme-enterprise
```

</div>

---

## Overview

**ENTERPRISE: LCARS Edition** (`enterprise`) brings the unmistakable **Library Computer Access/Retrieval System (LCARS)** design language of *Star Trek: The Next Generation* to **Omarchy 4.6+**. Anchored on **Deep Space Black** (`#06070a`) and **Console Panel** (`#0c0e14`) surfaces with **Bridge White** (`#d8dce6`) and **Starlight White** (`#f2f4fa`) typography, the palette balances iconic LCARS **Amber-Gold** (`#ff9933` / `#ffbb66`), **Peach-Tan** (`#ff9966` / `#ffaa88`), **Periwinkle** (`#9999ff` / `#b3b3ff`), **Lavender** (`#cc99cc` / `#dfb3df`), **Ice Cyan** (`#88ccff` / `#aaddff`), and **Systems Green** (`#99cc66` / `#b3e085`)—every single semantic color validated at **WCAG AAA** contrast (`8.01:1` to `18.32:1`) via `omarchy agent look theme` (`problems: none`).

> **11 Starship Plates (NX-01 through NCC-1701-J + All Generations Fleet):** Every wallpaper in [`backgrounds/`](backgrounds/) is mastered at native `2880x1800` (16:10) WebP (`-quality 82`, stripped metadata) with authentic supersampled TNG LCARS elbow frames, per-vessel registry & commanding officer bottom rails, and pure `#06070a` outer perimeters for seamless multi-monitor adaptation (see [`CREDITS.md`](CREDITS.md)).

Built natively on Omarchy 4.6's `colors.toml` template engine—shipping **zero `.lua` or terminal config overrides**—so both `omarchy-theme-install` and `./install.sh` apply cleanly without dropped files.

### What Is Themed

- **Omarchy 4.6 Native Palette ([`colors.toml`](colors.toml)):** Drives Hyprland `45deg` LCARS active window borders (`#ff9933` → `#ff9966` → `#cc99cc`), Starship Slate inactive borders (`#1a1d28`), **Foot**, **Ghostty**, **Alacritty**, **Kitty**, **Neovim**, **Helix**, **VS Code**, **Qt**, **Obsidian**, **fcitx5**, and RGB keyboard backlighting directly via Omarchy's template engine.
- **Omarchy 4.6 Shell & Waybar ([`shell.toml`](shell.toml), [`waybar.css`](waybar.css)):** Skins the bar, launcher, Omarchy menu, notifications, OSD, polkit prompts, background picker, and lockscreen with Deep Space Black, Console Panel, LCARS Plum selection (`#332b40`), and LCARS border gradients.
- **System Monitors, Browsers & Icons ([`btop.theme`](btop.theme), [`chromium.theme`](chromium.theme), [`icons.theme`](icons.theme)):** LCARS Amber-Gold / Periwinkle / Ice Cyan / Lavender telemetry graphs for `btop`, matching Chromium/Helium browser chrome (`6,7,10`), and `Yaru-yellow` icon tinting.
- **GTK 3 & GTK 4 ([`gtk.css`](gtk.css) + [`hooks/60-gtk-css-sync`](hooks/60-gtk-css-sync)):** Cohesive `#06070a` views, `#0c0e14` sidebars & headerbars, `#332b40` selection highlights, and Amber-Gold / Periwinkle / Systems Green accents across GTK 3 & GTK 4 apps.
- **File Managers (Strata & Flea):** Live Omarchy sync plus a standalone [`strata.toml`](strata.toml) custom palette for Strata's theme library.
- **11 Original `2880x1800` LCARS-Framed Starship Wallpapers (`backgrounds/`):** Strict 16:9 aspect-ratio containment (zero cropping or distortion) framed inside sweeping TNG LCARS amber-gold, peach-tan, periwinkle, and lavender elbows, with multi-monitor edge extension via [`scripts/adapt-wallpapers.sh`](scripts/adapt-wallpapers.sh).
- **Custom Cursor Pack ([`cursors/LCARS-1701/`](cursors/LCARS-1701/)):** Dual multi-size XCursor (`24`, `32`, `48` px, 94 entries & symlinks) + native SVG Hyprcursor (`24` `.hlc` archives) featuring a sharp Deep Space / Starlight / Amber-Gold geometric pointer and an **8-frame rotating deflector ring wait spinner** cycling through Amber-Gold (`#ff9933`), Periwinkle (`#9999ff`), and Warp Cyan (`#88ccff`), backed by built-in cursor visibility verification in [`install.sh`](install.sh).
- **2 Lockscreen Explorer QML Presets ([`lock-designs/EnterpriseCenter.qml`](lock-designs/EnterpriseCenter.qml) & [`lock-designs/EnterpriseLCARS.qml`](lock-designs/EnterpriseLCARS.qml)):** Centered LCARS plaque with Starlight White clock and Amber/Periwinkle framing (`EnterpriseCenter.qml`), plus an asymmetric bottom-left LCARS bridge console HUD (`EnterpriseLCARS.qml`).
- **Fastfetch Telemetry Layout ([`fastfetch/`](fastfetch/)):** Enterprise-D top/front ASCII outline framed in an LCARS sidebar ([`fastfetch/enterprise.txt`](fastfetch/enterprise.txt)) paired with Starfleet telemetry ([`fastfetch/config.jsonc`](fastfetch/config.jsonc)).
- **Custom ASCII Screensaver ([`screensaver/enterprise.txt`](screensaver/enterprise.txt)):** UTF-8 block-art `68×20` Enterprise-D silhouette + `ENTERPRISE • NCC-1701-D` wordmark engineered for `omarchy-screensaver` / `tte`.
- **Self-Contained Discord / Vencord Theme ([`vencord.theme.css`](vencord.theme.css)):** Full LCARS palette & rounded-pill accenting with zero external `@import` dependencies.

---

## Desktop Showcase

<div align="center">
  <img src="preview.png" alt="ENTERPRISE: LCARS Edition Desktop Showcase" width="100%" />
  <br />
  <em>Omarchy 4.6 desktop featuring Hero Plate 01 (<code>01-uss-enterprise-ncc-1701-d.webp</code>), 45° LCARS gradient active window border, themed shell bar, Enterprise-D Fastfetch telemetry, and LCARS ANSI palette</em>
</div>

---

## Color Palette — TNG LCARS Contrast Matrix

All foreground and semantic accent colors are validated on **Deep Space Black** (`#06070a`) via `omarchy agent look theme` (`problems: none`). Body typography achieves **14.68:1 / 18.32:1 (WCAG AAA)**, and every LCARS accent exceeds **8:1 (WCAG AAA)**.

| Role | Name | Hex | Contrast on `#06070a` |
| :--- | :--- | :---: | :---: |
| Background (`color0`) | Deep Space Black | `#06070a` | — |
| Dark / Secondary Surface | Console Panel | `#0c0e14` | — |
| Raised Surface (`color8`) | Starship Slate | `#1a1d28` | — |
| Selection Background | LCARS Plum | `#332b40` | `12.24:1` (fg on sel) |
| Foreground (`color7`) | Bridge White | `#d8dce6` | `14.68:1` (AAA) |
| Bright Foreground (`color15`) | Starlight White | `#f2f4fa` | `18.32:1` (AAA) |
| Muted / Dark Foreground | Sensor Gray | `#7a8296` | `5.24:1` (AA) |
| Yellow / Accent (`color3` / `color11`) | Amber-Gold | `#ff9933` / `#ffbb66` | `9.45:1` / `12.04:1` (AAA) |
| Red / Orange (`color1` / `color9`) | Peach-Tan | `#ff9966` / `#ffaa88` | `9.59:1` / `10.89:1` (AAA) |
| Blue (`color4` / `color12`) | Periwinkle | `#9999ff` / `#b3b3ff` | `8.01:1` / `10.37:1` (AAA) |
| Magenta (`color5` / `color13`) | Lavender | `#cc99cc` / `#dfb3df` | `8.63:1` / `11.18:1` (AAA) |
| Cyan (`color6` / `color14`) | Ice Cyan | `#88ccff` / `#aaddff` | `11.63:1` / `13.90:1` (AAA) |
| Green (`color2` / `color10`) | Systems Green | `#99cc66` / `#b3e085` | `10.73:1` / `13.35:1` (AAA) |
| Hyprland Active Border | LCARS Gradient (`45deg`) | `#ff9933` → `#ff9966` → `#cc99cc` | — |

---

## Starship Plate Guide (`2880x1800` LCARS WebP • 11 Plates)

Every starship plate in [`backgrounds/`](backgrounds/) preserves exact 16:9 composition inside a supersampled TNG LCARS outer frame with vessel-specific registry callouts and commanding officer metadata on the bottom rail.

<div align="center">

#### Hero Plate 01 — *U.S.S. Enterprise NCC-1701-D* (Captain Jean-Luc Picard • Galaxy-Class)

[![Plate 01 U.S.S. Enterprise NCC-1701-D](assets/preview-01-uss-enterprise-ncc-1701-d.webp)](backgrounds/01-uss-enterprise-ncc-1701-d.webp)

</div>

| `PLATE 02 // Enterprise NX-01`<br/>*Captain Jonathan Archer* | `PLATE 03 // U.S.S. Enterprise NCC-1701`<br/>*Captain James T. Kirk* | `PLATE 04 // U.S.S. Enterprise NCC-1701-A`<br/>*Captain James T. Kirk* |
| :---: | :---: | :---: |
| [![Plate 02 NX-01](assets/preview-02-enterprise-nx-01.webp)](backgrounds/02-enterprise-nx-01.webp) | [![Plate 03 NCC-1701](assets/preview-03-uss-enterprise-ncc-1701.webp)](backgrounds/03-uss-enterprise-ncc-1701.webp) | [![Plate 04 NCC-1701-A](assets/preview-04-uss-enterprise-ncc-1701-a.webp)](backgrounds/04-uss-enterprise-ncc-1701-a.webp) |

| `PLATE 05 // U.S.S. Enterprise NCC-1701-B`<br/>*Captain John Harriman* | `PLATE 06 // U.S.S. Enterprise NCC-1701-C`<br/>*Captain Rachel Garrett* | `PLATE 07 // U.S.S. Enterprise NCC-1701-E`<br/>*Captain Jean-Luc Picard* |
| :---: | :---: | :---: |
| [![Plate 05 NCC-1701-B](assets/preview-05-uss-enterprise-ncc-1701-b.webp)](backgrounds/05-uss-enterprise-ncc-1701-b.webp) | [![Plate 06 NCC-1701-C](assets/preview-06-uss-enterprise-ncc-1701-c.webp)](backgrounds/06-uss-enterprise-ncc-1701-c.webp) | [![Plate 07 NCC-1701-E](assets/preview-07-uss-enterprise-ncc-1701-e.webp)](backgrounds/07-uss-enterprise-ncc-1701-e.webp) |

| `PLATE 08 // U.S.S. Enterprise NCC-1701-F`<br/>*Captain Va'Kel Shon / Admiral Shelby* | `PLATE 09 // U.S.S. Enterprise NCC-1701-G`<br/>*Captain Seven of Nine* | `PLATE 10 // U.S.S. Enterprise NCC-1701-J`<br/>*26th Century Starfleet* |
| :---: | :---: | :---: |
| [![Plate 08 NCC-1701-F](assets/preview-08-uss-enterprise-ncc-1701-f.webp)](backgrounds/08-uss-enterprise-ncc-1701-f.webp) | [![Plate 09 NCC-1701-G](assets/preview-09-uss-enterprise-ncc-1701-g.webp)](backgrounds/09-uss-enterprise-ncc-1701-g.webp) | [![Plate 10 NCC-1701-J](assets/preview-10-uss-enterprise-ncc-1701-j.webp)](backgrounds/10-uss-enterprise-ncc-1701-j.webp) |

<div align="center">

| `PLATE 11 // Enterprise Fleet Ensemble — All Generations` |
| :---: |
| [![Plate 11 Fleet Ensemble](assets/preview-11-enterprise-fleet-generations.webp)](backgrounds/11-enterprise-fleet-generations.webp) |

</div>

See [`CREDITS.md`](CREDITS.md) for the complete starship registry, vessel class, and era table.

---

## Custom Cursor Pack — `LCARS-1701`

<div align="center">
  <img src="assets/cursor-preview.webp" alt="LCARS-1701 Custom Cursor Pack Preview" width="100%" />
</div>

The bundled **`LCARS-1701`** cursor pack ships both **multi-size XCursor** (`24`, `32`, `48` px, 94 entries & symlinks including `default`, `left_ptr`, `pointer`, `text`, `wait`, `progress`, `arrow`, `crosshair`, `help`, `move`, `not-allowed`, `grab`, `grabbing`, `hand1`, `hand2`, `col-resize`, `row-resize`) and **native SVG Hyprcursor** (`.hlc`) archives with verified `index.theme` and `manifest.hl` metadata (`0755` directories, `0644` files):
- **Pointer (`default` / `left_ptr`):** Clean geometric Starfleet delta pointer (`#06070a` Deep Space fill, `#f2f4fa` Starlight White sharp outer edge, `#ff9933` LCARS Amber-Gold core chevron accent).
- **Animated Wait Spinner (`wait` / `progress`):** 8-frame rotating navigational deflector ring cycling through LCARS Amber-Gold (`#ff9933`), Periwinkle (`#9999ff`), and Warp Cyan (`#88ccff`).
- **Safe Visibility Verification:** [`install.sh`](install.sh) installs `LCARS-1701` into both `~/.icons/LCARS-1701/` and `~/.local/share/icons/LCARS-1701/`, validates every XCursor binary and `.hlc` archive with `file` and non-empty checks, applies via `hyprctl setcursor LCARS-1701 24` and `gsettings`, and automatically falls back to `Adwaita` with a warning if any asset is ever corrupted.

```bash
mkdir -p ~/.local/share/icons ~/.icons
cp -a cursors/LCARS-1701 ~/.local/share/icons/LCARS-1701
cp -a cursors/LCARS-1701 ~/.icons/LCARS-1701
hyprctl setcursor LCARS-1701 24
gsettings set org.gnome.desktop.interface cursor-theme "LCARS-1701"
```

---

## Lockscreen Explorer QML Presets

Two custom QML lockscreen presets are included in [`lock-designs/`](lock-designs/) for **Omarchy Lockscreen Explorer**:

| `EnterpriseCenter.qml` — Centered LCARS Plaque | `EnterpriseLCARS.qml` — Asymmetric Bridge HUD |
| :---: | :---: |
| ![EnterpriseCenter Lockscreen Preview](assets/lockscreen-enterprise-center.webp) | ![EnterpriseLCARS Lockscreen Preview](assets/lockscreen-enterprise-lcars.webp) |
| Centered Starfleet LCARS plaque on Deep Space Black (`#06070a`) with Starlight White (`#f2f4fa`) clock, Amber-Gold & Periwinkle segmented framing, subtle deflector rings, and pill passcode input. | Asymmetric bottom-left LCARS bridge console HUD with sweeping Canvas-drawn Amber-Gold / Peach-Tan elbows, Periwinkle / Lavender / Ice Cyan side rails, `WARP OK` telemetry strip, and bridge passcode console. |

```bash
mkdir -p ~/.config/omarchy/lock-designs
cp lock-designs/EnterpriseCenter.qml lock-designs/EnterpriseLCARS.qml ~/.config/omarchy/lock-designs/
omarchy-shell lock rescanDesigns
```

---

## Fastfetch Telemetry Layout

<div align="center">
  <img src="assets/fastfetch-preview.webp" alt="ENTERPRISE: LCARS Edition Fastfetch Preview" width="90%" />
</div>

[`fastfetch/enterprise.txt`](fastfetch/enterprise.txt) and [`fastfetch/config.jsonc`](fastfetch/config.jsonc) pair an **U.S.S. Enterprise NCC-1701-D** ASCII silhouette inside an LCARS sidebar with true-color Starfleet system telemetry.

```bash
mkdir -p ~/.config/fastfetch
cp fastfetch/config.jsonc fastfetch/enterprise.txt ~/.config/fastfetch/
fastfetch
```

---

## Custom ASCII Screensaver

<div align="center">
  <img src="assets/screensaver-preview.webp" alt="ENTERPRISE: LCARS Edition Custom ASCII Screensaver Preview" width="88%" />
</div>

[`screensaver/enterprise.txt`](screensaver/enterprise.txt) renders a `68×20` UTF-8 block-art **Enterprise-D silhouette** inside an LCARS bezel paired with a tracked-out `ENTERPRISE • NCC-1701-D` wordmark engineered for `omarchy-screensaver` / `tte` so it never wraps in a fullscreen terminal.

```bash
cp ~/.config/omarchy/branding/screensaver.txt ~/.config/omarchy/branding/screensaver.txt.bak.$(date +%Y%m%d-%H%M%S)
cp screensaver/enterprise.txt ~/.config/omarchy/branding/screensaver.txt
```

---

## Discord / Vencord Theme

A self-contained [`vencord.theme.css`](vencord.theme.css) theme file (compatible with **Vencord**, **Vesktop**, and **BetterDiscord**, with zero external `@import` dependencies) maps Discord surfaces, active channel LCARS pills, mentions, code blocks, and buttons directly to the **ENTERPRISE: LCARS Edition** palette.

1. Copy [`vencord.theme.css`](vencord.theme.css) into your Discord client's `themes/` directory (for example `~/.config/vesktop/themes/`, `~/.config/Vencord/themes/`, or `~/.config/BetterDiscord/themes/`):
   ```bash
   # Example for Vesktop (adjust path for Vencord or BetterDiscord)
   mkdir -p ~/.config/vesktop/themes
   cp vencord.theme.css ~/.config/vesktop/themes/enterprise-lcars.theme.css
   ```
2. Open Discord/Vesktop → **Settings → Themes** (or **Vencord → Themes**) and toggle **ENTERPRISE: LCARS Edition** on.

---

## Installation

### Option 1: Omarchy CLI (Recommended)

```bash
omarchy-theme-install https://github.com/techaeris/omarchy-theme-enterprise
```

### Option 2: Full Local Install (Includes `LCARS-1701` Cursors + Visibility Verification, Multi-Monitor Adapter, GTK Hook, Lockscreens & Strata Palette)

```bash
git clone https://github.com/techaeris/omarchy-theme-enterprise.git
cd omarchy-theme-enterprise
./install.sh
omarchy-theme-set enterprise
```

### Using Tern?

This theme works automatically with **[Omarchy for Tern](https://github.com/acrogenesis/tern-omarchy)** by [@acrogenesis](https://github.com/acrogenesis). Install the plugin once inside Tern and it will sync your tabs, sidebar, cursor, selection, and all 16 ANSI colors live whenever you switch Omarchy themes:

```bash
tern plugin install github.com/acrogenesis/tern-omarchy
```

---

## License & Original Artwork

- **License:** [MIT License](LICENSE) covers all theme configurations, color palettes, scripts, cursor builders and cursor packs (`LCARS-1701`), Lockscreen Explorer QML presets, Fastfetch layout, custom ASCII screensaver, Vencord theme, and original TNG LCARS framing overlays.
- **Original Artwork:** All 11 starship wallpapers featured in [`backgrounds/`](backgrounds/) are original artwork adapted specifically for **ENTERPRISE: LCARS Edition** (see [`CREDITS.md`](CREDITS.md)).

---

<div align="center">

Explore more custom Omarchy themes at **[techaeris.com/omarchy-themes-github](https://techaeris.com/omarchy-themes-github/)**

</div>
