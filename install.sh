#!/usr/bin/env bash
set -euo pipefail

# Omarchy 4.6+ "ENTERPRISE: LCARS Edition" (`enterprise`) Theme Installer
# Safe & idempotent: backs up any existing installation before copying and
# performs full cursor visibility verification before applying `LCARS-1701`.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_SLUG="enterprise"
THEME_DEST="$HOME/.config/omarchy/themes/$THEME_SLUG"
HOOK_DIR="$HOME/.config/omarchy/hooks/theme-set.d"
BG_HOOK_DIR="$HOME/.config/omarchy/hooks/bg-next.d"
LOCAL_BIN_DIR="$HOME/.local/bin"
STRATA_THEMES_DIR="$HOME/.config/strata/themes"
LOCK_DESIGNS_DIR="$HOME/.config/omarchy/lock-designs"
CURSOR_NAME="LCARS-1701"
CURSOR_SIZE="24"
FALLBACK_CURSOR="Adwaita"

echo "==> Installing ENTERPRISE: LCARS Edition theme for Omarchy 4.6+..."

mkdir -p "$HOME/.config/omarchy/themes"

if [[ -d "$THEME_DEST" ]]; then
  BACKUP="${THEME_DEST}.bak.$(date +%Y%m%d-%H%M%S)"
  echo "    Existing theme found — backing up to $BACKUP"
  mv "$THEME_DEST" "$BACKUP"
fi

mkdir -p "$THEME_DEST/backgrounds"

# Copy core Omarchy 4.6 native theme files (zero .lua or terminal config overrides)
for f in colors.toml shell.toml btop.theme chromium.theme icons.theme gtk.css waybar.css strata.toml preview.png; do
  if [[ -f "$SCRIPT_DIR/$f" ]]; then
    cp "$SCRIPT_DIR/$f" "$THEME_DEST/$f"
  fi
done

# Copy all native 2880x1800 WebP master wallpapers
for img in "$SCRIPT_DIR/backgrounds/"*; do
  [[ -f "$img" ]] && cp "$img" "$THEME_DEST/backgrounds/"
done
echo "    Installed $(find "$THEME_DEST/backgrounds" -maxdepth 1 -type f | wc -l) starship wallpapers into $THEME_DEST/backgrounds/"

# Install borderless multi-monitor / aspect-ratio wallpaper adapter
if [[ -f "$SCRIPT_DIR/scripts/adapt-wallpapers.sh" ]]; then
  mkdir -p "$THEME_DEST/scripts" "$LOCAL_BIN_DIR"
  cp "$SCRIPT_DIR/scripts/adapt-wallpapers.sh" "$THEME_DEST/scripts/adapt-wallpapers.sh"
  chmod +x "$THEME_DEST/scripts/adapt-wallpapers.sh"
  ln -sfn "$THEME_DEST/scripts/adapt-wallpapers.sh" "$LOCAL_BIN_DIR/omarchy-adapt-wallpapers"
  echo "    Installed multi-monitor adapter to $LOCAL_BIN_DIR/omarchy-adapt-wallpapers"
fi

# Install optional GTK 3 & GTK 4 theme-set sync hook
if [[ -f "$SCRIPT_DIR/hooks/60-gtk-css-sync" ]]; then
  mkdir -p "$HOOK_DIR"
  cp "$SCRIPT_DIR/hooks/60-gtk-css-sync" "$HOOK_DIR/60-gtk-css-sync"
  chmod +x "$HOOK_DIR/60-gtk-css-sync"
  echo "    Installed GTK 3/4 sync hook to $HOOK_DIR/60-gtk-css-sync"
fi

# Install multi-monitor aspect-ratio hooks for theme & wallpaper changes
if [[ -f "$SCRIPT_DIR/hooks/theme-set" ]]; then
  mkdir -p "$HOOK_DIR"
  cp "$SCRIPT_DIR/hooks/theme-set" "$HOOK_DIR/90-adapt-wallpapers"
  chmod +x "$HOOK_DIR/90-adapt-wallpapers"
  echo "    Installed theme-set wallpaper hook to $HOOK_DIR/90-adapt-wallpapers"
fi

if [[ -f "$SCRIPT_DIR/hooks/bg-next" ]]; then
  mkdir -p "$BG_HOOK_DIR"
  cp "$SCRIPT_DIR/hooks/bg-next" "$BG_HOOK_DIR/90-adapt-wallpapers"
  chmod +x "$BG_HOOK_DIR/90-adapt-wallpapers"
  echo "    Installed bg-next wallpaper hook to $BG_HOOK_DIR/90-adapt-wallpapers"
fi

# Install standalone Strata palette if Strata is installed or configured
if command -v strata >/dev/null 2>&1 || [[ -d "$HOME/.config/strata" ]]; then
  mkdir -p "$STRATA_THEMES_DIR"
  cp "$SCRIPT_DIR/strata.toml" "$STRATA_THEMES_DIR/enterprise.toml"
  echo "    Installed Strata standalone palette to $STRATA_THEMES_DIR/enterprise.toml"
fi

# Install Lockscreen Explorer QML presets if directory exists or Omarchy shell is present
if [[ -d "$SCRIPT_DIR/lock-designs" ]]; then
  mkdir -p "$LOCK_DESIGNS_DIR"
  cp "$SCRIPT_DIR/lock-designs/"*.qml "$LOCK_DESIGNS_DIR/"
  echo "    Installed Lockscreen Explorer QML presets into $LOCK_DESIGNS_DIR/"
  if command -v omarchy-shell >/dev/null 2>&1; then
    omarchy-shell lock rescanDesigns >/dev/null 2>&1 || true
  fi
fi

# =============================================================================
# CRITICAL: LCARS-1701 Dual Cursor Installation & Visibility Verification
# =============================================================================
verify_cursor_dir() {
  local dir="$1"
  local essential=(
    default left_ptr pointer text wait progress arrow crosshair help move
    not-allowed grab grabbing hand1 hand2 col-resize row-resize
  )

  # 1. Verify non-empty manifests
  for mf in index.theme manifest.hl; do
    if [[ ! -s "$dir/$mf" ]]; then
      echo "    [WARN] Missing or empty cursor manifest: $dir/$mf" >&2
      return 1
    fi
  done

  # 2. Verify zero 0-byte regular files anywhere in the cursor theme
  local empty_count
  empty_count="$(find "$dir" -type f -empty | wc -l)"
  if [[ "$empty_count" -ne 0 ]]; then
    echo "    [WARN] Found $empty_count empty (0-byte) cursor file(s) in $dir" >&2
    return 1
  fi

  # 3. Verify every essential XCursor entry resolves to a valid Xcursor binary
  local name target ftype
  for name in "${essential[@]}"; do
    if [[ ! -e "$dir/cursors/$name" ]]; then
      echo "    [WARN] Missing essential XCursor entry: $dir/cursors/$name" >&2
      return 1
    fi
    target="$(realpath -e "$dir/cursors/$name" 2>/dev/null || true)"
    if [[ -z "$target" || ! -s "$target" ]]; then
      echo "    [WARN] Broken or empty XCursor target for $name in $dir" >&2
      return 1
    fi
    if command -v file >/dev/null 2>&1; then
      ftype="$(file -b "$target" 2>/dev/null || true)"
      if [[ "$ftype" != *"Xcursor"* ]]; then
        echo "    [WARN] Invalid XCursor binary ($ftype): $target" >&2
        return 1
      fi
    fi
  done

  # 4. Verify core Hyprcursor .hlc archives exist, are non-empty, and are valid archives
  for hlc in default.hlc pointer.hlc text.hlc wait.hlc progress.hlc; do
    if [[ ! -s "$dir/hyprcursors/$hlc" ]]; then
      echo "    [WARN] Missing or empty Hyprcursor archive: $dir/hyprcursors/$hlc" >&2
      return 1
    fi
    if command -v file >/dev/null 2>&1; then
      ftype="$(file -b "$dir/hyprcursors/$hlc" 2>/dev/null || true)"
      if [[ "$ftype" != *"Zip archive"* ]]; then
        echo "    [WARN] Invalid Hyprcursor archive ($ftype): $dir/hyprcursors/$hlc" >&2
        return 1
      fi
    fi
  done

  return 0
}

ACTIVE_CURSOR="$CURSOR_NAME"
if [[ -d "$SCRIPT_DIR/cursors/$CURSOR_NAME" ]]; then
  echo "==> Installing $CURSOR_NAME cursor theme to ~/.icons and ~/.local/share/icons..."
  for base in "$HOME/.icons" "$HOME/.local/share/icons"; do
    mkdir -p "$base"
    rm -rf "$base/$CURSOR_NAME"
    cp -a "$SCRIPT_DIR/cursors/$CURSOR_NAME" "$base/$CURSOR_NAME"
    # Enforce clean 755 dir / 644 file permissions
    find "$base/$CURSOR_NAME" -type d -exec chmod 755 {} +
    find "$base/$CURSOR_NAME" -type f -exec chmod 644 {} +
  done

  if verify_cursor_dir "$HOME/.icons/$CURSOR_NAME" && verify_cursor_dir "$HOME/.local/share/icons/$CURSOR_NAME"; then
    echo "    [OK] Verified $CURSOR_NAME XCursor binaries, symlinks, Hyprcursor .hlc archives, and manifests."
  else
    echo "    [WARNING] Cursor integrity check failed for $CURSOR_NAME! Falling back safely to $FALLBACK_CURSOR to prevent invisible cursor." >&2
    ACTIVE_CURSOR="$FALLBACK_CURSOR"
  fi
else
  echo "    [WARNING] Bundled cursor directory cursors/$CURSOR_NAME not found; falling back to $FALLBACK_CURSOR." >&2
  ACTIVE_CURSOR="$FALLBACK_CURSOR"
fi

# Update default icon fallback index.theme in both icon roots
for base in "$HOME/.icons" "$HOME/.local/share/icons"; do
  mkdir -p "$base/default"
  cat > "$base/default/index.theme" <<EOF
[Icon Theme]
Inherits=${ACTIVE_CURSOR}
EOF
  chmod 644 "$base/default/index.theme"
done

# Apply cursor live via Hyprland & GTK/gsettings & session env
if command -v hyprctl >/dev/null 2>&1; then
  if hyprctl setcursor "$ACTIVE_CURSOR" "$CURSOR_SIZE" >/dev/null 2>&1; then
    echo "    [OK] Applied live Hyprland cursor: hyprctl setcursor $ACTIVE_CURSOR $CURSOR_SIZE"
  else
    echo "    [WARN] hyprctl setcursor returned non-zero; retrying safe fallback $FALLBACK_CURSOR..." >&2
    ACTIVE_CURSOR="$FALLBACK_CURSOR"
    hyprctl setcursor "$ACTIVE_CURSOR" "$CURSOR_SIZE" >/dev/null 2>&1 || true
  fi
fi

if command -v gsettings >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  gsettings set org.gnome.desktop.interface cursor-theme "$ACTIVE_CURSOR" 2>/dev/null || true
  gsettings set org.gnome.desktop.interface cursor-size "$CURSOR_SIZE" 2>/dev/null || true
  echo "    [OK] gsettings cursor-theme: $(gsettings get org.gnome.desktop.interface cursor-theme 2>/dev/null || echo unknown)"
fi

if command -v systemctl >/dev/null 2>&1; then
  systemctl --user set-environment \
    "XCURSOR_THEME=$ACTIVE_CURSOR" \
    "HYPRCURSOR_THEME=$ACTIVE_CURSOR" \
    "XCURSOR_SIZE=$CURSOR_SIZE" \
    "HYPRCURSOR_SIZE=$CURSOR_SIZE" 2>/dev/null || true
fi

if command -v dbus-update-activation-environment >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  dbus-update-activation-environment --systemd \
    "XCURSOR_THEME=$ACTIVE_CURSOR" \
    "HYPRCURSOR_THEME=$ACTIVE_CURSOR" \
    "XCURSOR_SIZE=$CURSOR_SIZE" \
    "HYPRCURSOR_SIZE=$CURSOR_SIZE" 2>/dev/null || true
fi

echo "    [INFO] Session cursor env: XCURSOR_THEME=${XCURSOR_THEME:-unset} | HYPRCURSOR_THEME=${HYPRCURSOR_THEME:-unset} (updated session -> $ACTIVE_CURSOR)"

echo ""
echo "ENTERPRISE: LCARS Edition installed cleanly to: $THEME_DEST"
echo ""
echo "To activate the theme:"
echo "  1. Run:   omarchy-theme-set enterprise"
echo "  2. Or:    omarchy theme set \"Enterprise\""
echo "  3. Or open the Theme Picker with: Super + Ctrl + Shift + Space"
echo ""
echo "Bundled companion extras:"
echo "  - Cursors:     LCARS-1701 installed to ~/.icons/ & ~/.local/share/icons/ (active: $ACTIVE_CURSOR)"
echo "  - Fastfetch:   cp fastfetch/config.jsonc fastfetch/enterprise.txt ~/.config/fastfetch/"
echo "  - Lockscreens: EnterpriseCenter.qml & EnterpriseLCARS.qml installed to ~/.config/omarchy/lock-designs/"
echo "  - Screensaver: cp screensaver/enterprise.txt ~/.config/omarchy/branding/screensaver.txt"
echo "  - Vencord:     cp vencord.theme.css ~/.config/vesktop/themes/enterprise-lcars.theme.css"
