#!/usr/bin/env bash
set -euo pipefail

# Installs and activates the Catppuccin Mocha profile in GNOME Ptyxis
# (default native terminal on Ubuntu 25.10+/26.04 and Fedora 41+ Workstation).
# Creates a timestamped dconf backup before making changes; idempotent on reruns.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PALETTE_SRC="$SCRIPT_DIR/catppuccin-mocha.palette"
PALETTE_ID="catppuccin-mocha"
PALETTE_DST="${XDG_DATA_HOME:-$HOME/.local/share}/org.gnome.Ptyxis/palettes/${PALETTE_ID}.palette"
PROFILE_UUID="c4770cc160ca4d0c9a00c0ffee000001"
PROFILE_PATH="/org/gnome/Ptyxis/Profiles/${PROFILE_UUID}/"
PROFILE_SCHEMA="org.gnome.Ptyxis.Profile:${PROFILE_PATH}"

# Prefer system gsettings so Linuxbrew's glib does not hide /usr/share schemas
GSETTINGS="/usr/bin/gsettings"
[[ -x "$GSETTINGS" ]] || GSETTINGS="$(command -v gsettings 2>/dev/null || true)"

if [[ -z "$GSETTINGS" ]] || ! command -v dconf >/dev/null 2>&1; then
  echo "  [skip] Ptyxis setup skipped (gsettings/dconf not found)"
  exit 0
fi

schemas="$("$GSETTINGS" list-schemas 2>/dev/null || true)"
if ! grep -qx 'org.gnome.Ptyxis' <<< "$schemas"; then
  echo "  [skip] Ptyxis schema not installed on this host"
  exit 0
fi

# Link palette file idempotently
mkdir -p "$(dirname "$PALETTE_DST")"
PALETTE_CHANGED=false
if [[ ! -L "$PALETTE_DST" || "$(readlink "$PALETTE_DST")" != "$PALETTE_SRC" ]]; then
  ln -sf "$PALETTE_SRC" "$PALETTE_DST"
  PALETTE_CHANGED=true
  echo "  [link] $PALETTE_DST -> $PALETTE_SRC"
else
  echo "  [ok] $PALETTE_DST -> $PALETTE_SRC"
fi

# Check whether dconf/gsettings are already in the desired state
current_default="$("$GSETTINGS" get org.gnome.Ptyxis default-profile-uuid 2>/dev/null || true)"
current_font="$("$GSETTINGS" get org.gnome.Ptyxis font-name 2>/dev/null || true)"
current_sysfont="$("$GSETTINGS" get org.gnome.Ptyxis use-system-font 2>/dev/null || true)"
current_style="$("$GSETTINGS" get org.gnome.Ptyxis interface-style 2>/dev/null || true)"
current_cursor="$("$GSETTINGS" get org.gnome.Ptyxis cursor-shape 2>/dev/null || true)"
current_bell="$("$GSETTINGS" get org.gnome.Ptyxis audible-bell 2>/dev/null || true)"
current_vbell="$("$GSETTINGS" get org.gnome.Ptyxis visual-bell 2>/dev/null || true)"
current_prompt="$("$GSETTINGS" get org.gnome.Ptyxis prompt-on-close 2>/dev/null || true)"
current_palette="$("$GSETTINGS" get "$PROFILE_SCHEMA" palette 2>/dev/null || true)"
current_label="$("$GSETTINGS" get "$PROFILE_SCHEMA" label 2>/dev/null || true)"

if [[ "$PALETTE_CHANGED" == "false" && \
      "$current_default" == "'${PROFILE_UUID}'" && \
      "$current_font" == "'JetBrainsMono Nerd Font Mono 14'" && \
      "$current_sysfont" == "false" && \
      "$current_style" == "'dark'" && \
      "$current_cursor" == "'ibeam'" && \
      "$current_bell" == "false" && \
      "$current_vbell" == "true" && \
      "$current_prompt" == "true" && \
      "$current_palette" == "'${PALETTE_ID}'" && \
      "$current_label" == "'Catppuccin Mocha'" ]]; then
  echo "  [ok] Ptyxis profile 'Catppuccin Mocha' already active"
  exit 0
fi

# Back up existing Ptyxis dconf settings before modifying
BACKUP_DIR="$HOME/.dotfiles-backup/ptyxis-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
dconf dump /org/gnome/Ptyxis/ > "$BACKUP_DIR/ptyxis.dconf" 2>/dev/null || true
echo "  [backup] saved previous Ptyxis dconf to $BACKUP_DIR/ptyxis.dconf"

# Append our profile UUID while preserving all existing user profiles
existing_uuids="$("$GSETTINGS" get org.gnome.Ptyxis profile-uuids 2>/dev/null || echo "[]")"
new_uuids="$(python3 - "$existing_uuids" "$PROFILE_UUID" <<'PY'
import ast, sys
raw, uuid = sys.argv[1], sys.argv[2]
try:
    parsed = raw.replace("@as ", "").strip()
    items = list(ast.literal_eval(parsed))
except Exception:
    items = []
if uuid not in items:
    items.append(uuid)
print("[" + ", ".join(f"'{u}'" for u in items) + "]")
PY
)"

"$GSETTINGS" set org.gnome.Ptyxis profile-uuids "$new_uuids"
"$GSETTINGS" set org.gnome.Ptyxis default-profile-uuid "$PROFILE_UUID"

# Global ergonomics & agent-alert behavior (matches Native Terminal Parity Contract)
"$GSETTINGS" set org.gnome.Ptyxis interface-style 'dark'
"$GSETTINGS" set org.gnome.Ptyxis use-system-font false
"$GSETTINGS" set org.gnome.Ptyxis font-name 'JetBrainsMono Nerd Font Mono 14'
"$GSETTINGS" set org.gnome.Ptyxis cursor-shape 'ibeam'
"$GSETTINGS" set org.gnome.Ptyxis cursor-blink-mode 'on'
"$GSETTINGS" set org.gnome.Ptyxis audible-bell false
"$GSETTINGS" set org.gnome.Ptyxis visual-bell true
"$GSETTINGS" set org.gnome.Ptyxis prompt-on-close true
"$GSETTINGS" set org.gnome.Ptyxis disable-padding false

# Catppuccin Mocha profile settings
"$GSETTINGS" set "$PROFILE_SCHEMA" label 'Catppuccin Mocha'
"$GSETTINGS" set "$PROFILE_SCHEMA" palette "$PALETTE_ID"
"$GSETTINGS" set "$PROFILE_SCHEMA" opacity 0.94
"$GSETTINGS" set "$PROFILE_SCHEMA" cell-height-scale 1.1
"$GSETTINGS" set "$PROFILE_SCHEMA" bold-is-bright false
"$GSETTINGS" set "$PROFILE_SCHEMA" limit-scrollback true
"$GSETTINGS" set "$PROFILE_SCHEMA" scrollback-lines 100000
"$GSETTINGS" set "$PROFILE_SCHEMA" preserve-directory 'safe'

echo "  [ok] Installed & activated Ptyxis profile: Catppuccin Mocha (JetBrainsMono Nerd Font Mono 14)"
