#!/usr/bin/env bash
set -euo pipefail

# Cross-OS Dotfiles Installer Entrypoint
# Detects macOS, Linux, or Windows WSL2 and delegates to os/<os>/install.sh

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

detect_os() {
  case "$(uname -s)" in
    Darwin)
      echo "macos"
      ;;
    Linux)
      if grep -qiE "microsoft|wsl" /proc/version 2>/dev/null; then
        echo "windows-wsl"
      else
        echo "linux"
      fi
      ;;
    *)
      echo "unsupported"
      ;;
  esac
}

OS="$(detect_os)"
if [[ "$OS" == "unsupported" ]]; then
  echo "Unsupported OS: $(uname -s). On Windows, run this script inside WSL2." >&2
  exit 1
fi

echo "==> Detected platform: $OS"
exec bash "$REPO_DIR/os/$OS/install.sh" "$@"
