#!/usr/bin/env bash
set -euo pipefail

# Installs and activates the Catppuccin Mocha profile in macOS default Terminal.app
# Creates a timestamped backup of com.apple.Terminal preferences first.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_FILE="$SCRIPT_DIR/Catppuccin-Mocha.terminal"
PROFILE_NAME="Catppuccin Mocha"
BACKUP_DIR="$HOME/.dotfiles-backup/apple-terminal-$(date +%Y%m%d-%H%M%S)"

if [[ ! -f "$PROFILE_FILE" ]]; then
  echo "Profile not found at $PROFILE_FILE — regenerating via Swift..."
  swift "$SCRIPT_DIR/generate-profile.swift" "$PROFILE_FILE"
fi

mkdir -p "$BACKUP_DIR"
defaults export com.apple.Terminal "$BACKUP_DIR/com.apple.Terminal.plist" 2>/dev/null || true
echo "==> Backed up Terminal.app prefs to $BACKUP_DIR/com.apple.Terminal.plist"

# Import profile cleanly into com.apple.Terminal Window Settings via Python plistlib
python3 - "$PROFILE_FILE" "$PROFILE_NAME" <<'PY'
import plistlib, subprocess, sys
from pathlib import Path

profile_path = Path(sys.argv[1])
profile_name = sys.argv[2]

with profile_path.open("rb") as f:
    profile = plistlib.load(f)

term_plist = Path.home() / "Library/Preferences/com.apple.Terminal.plist"
if term_plist.exists():
    with term_plist.open("rb") as f:
        prefs = plistlib.load(f)
else:
    prefs = {}

window_settings = prefs.setdefault("Window Settings", {})
window_settings[profile_name] = profile
prefs["Default Window Settings"] = profile_name
prefs["Startup Window Settings"] = profile_name

with term_plist.open("wb") as f:
    plistlib.dump(prefs, f, fmt=plistlib.FMT_BINARY)

# Refresh macOS cfprefsd cache so Terminal.app picks up the new profile immediately
subprocess.run(["killall", "cfprefsd"], stderr=subprocess.DEVNULL)
print(f"Installed & activated Terminal.app profile: {profile_name}")
PY

echo "==> Default Terminal.app profile is now: $(defaults read com.apple.Terminal 'Default Window Settings')"
echo "    Open Terminal.app (or Cmd+N for a new window) to see Catppuccin Mocha + JetBrainsMono Nerd Font Mono!"
