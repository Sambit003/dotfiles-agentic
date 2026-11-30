#!/usr/bin/env bash
set -euo pipefail

# Installs and activates the Catppuccin Mocha profile in GNOME Terminal.
# Creates a timestamped dconf backup before making changes; idempotent on reruns.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DCONF_PROFILE="$SCRIPT_DIR/catppuccin-mocha.dconf"
PROFILE_UUID="c4770cc1-60ca-4d0c-9a00-c0ffee000001"
PROFILE_PATH="/org/gnome/terminal/legacy/profiles:/:${PROFILE_UUID}/"
PROFILE_SCHEMA="org.gnome.Terminal.Legacy.Profile:${PROFILE_PATH}"

# Prefer system gsettings so Linuxbrew's glib does not hide /usr/share schemas
GSETTINGS="/usr/bin/gsettings"
[[ -x "$GSETTINGS" ]] || GSETTINGS="$(command -v gsettings 2>/dev/null || true)"

if [[ -z "$GSETTINGS" ]] || ! command -v dconf >/dev/null 2>&1; then
  echo "  [skip] GNOME Terminal setup skipped (gsettings/dconf not found)"
  exit 0
fi

schemas="$("$GSETTINGS" list-schemas 2>/dev/null || true)"
if ! grep -qx 'org.gnome.Terminal.ProfilesList' <<< "$schemas"; then
  echo "  [skip] GNOME Terminal schema not installed on this host"
  exit 0
fi

# Check whether dconf/gsettings are already in the desired state
current_default="$("$GSETTINGS" get org.gnome.Terminal.ProfilesList default 2>/dev/null || true)"
current_theme="$("$GSETTINGS" get org.gnome.Terminal.Legacy.Settings theme-variant 2>/dev/null || true)"
current_confirm="$("$GSETTINGS" get org.gnome.Terminal.Legacy.Settings confirm-close 2>/dev/null || true)"
current_name="$("$GSETTINGS" get "$PROFILE_SCHEMA" visible-name 2>/dev/null || true)"
current_font="$("$GSETTINGS" get "$PROFILE_SCHEMA" font 2>/dev/null || true)"
current_bg="$("$GSETTINGS" get "$PROFILE_SCHEMA" background-color 2>/dev/null || true)"
current_cursor="$("$GSETTINGS" get "$PROFILE_SCHEMA" cursor-shape 2>/dev/null || true)"
current_bell="$("$GSETTINGS" get "$PROFILE_SCHEMA" audible-bell 2>/dev/null || true)"

if [[ "$current_default" == "'${PROFILE_UUID}'" && \
      "$current_theme" == "'dark'" && \
      "$current_confirm" == "true" && \
      "$current_name" == "'Catppuccin Mocha'" && \
      "$current_font" == "'JetBrainsMono Nerd Font Mono 14'" && \
      "$current_bg" == "'rgb(30,30,46)'" && \
      "$current_cursor" == "'ibeam'" && \
      "$current_bell" == "false" ]]; then
  echo "  [ok] GNOME Terminal profile 'Catppuccin Mocha' already active"
  exit 0
fi

# Back up existing GNOME Terminal dconf settings before modifying
BACKUP_DIR="$HOME/.dotfiles-backup/gnome-terminal-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
dconf dump /org/gnome/terminal/ > "$BACKUP_DIR/gnome-terminal.dconf" 2>/dev/null || true
echo "  [backup] saved previous GNOME Terminal dconf to $BACKUP_DIR/gnome-terminal.dconf"

# Load Catppuccin Mocha profile values
dconf load "$PROFILE_PATH" < "$DCONF_PROFILE"

# Append our profile UUID while preserving all existing user profiles
existing_list="$("$GSETTINGS" get org.gnome.Terminal.ProfilesList list 2>/dev/null || echo "[]")"
new_list="$(python3 - "$existing_list" "$PROFILE_UUID" <<'PY'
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

"$GSETTINGS" set org.gnome.Terminal.ProfilesList list "$new_list"
"$GSETTINGS" set org.gnome.Terminal.ProfilesList default "$PROFILE_UUID"
"$GSETTINGS" set org.gnome.Terminal.Legacy.Settings theme-variant 'dark'
"$GSETTINGS" set org.gnome.Terminal.Legacy.Settings confirm-close true

echo "  [ok] Installed & activated GNOME Terminal profile: Catppuccin Mocha (JetBrainsMono Nerd Font Mono 14)"
