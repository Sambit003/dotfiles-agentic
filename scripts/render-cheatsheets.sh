#!/usr/bin/env bash
set -euo pipefail

# Renders all per-OS Catppuccin Mocha HTML cheat sheets to PDFs using headless Chrome/Chromium

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TPL_DIR="$REPO_DIR/cheatsheets/templates"
PDF_DIR="$REPO_DIR/cheatsheets/pdf"
mkdir -p "$PDF_DIR"

CHROME_BIN=""
for candidate in \
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" \
  "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" \
  "$(command -v google-chrome 2>/dev/null || true)" \
  "$(command -v chromium 2>/dev/null || true)" \
  "$(command -v chromium-browser 2>/dev/null || true)"; do
  if [[ -n "$candidate" && -x "$candidate" ]]; then
    CHROME_BIN="$candidate"
    break
  fi
done

if [[ -z "$CHROME_BIN" ]]; then
  echo "Error: Chrome or Chromium not found for headless PDF rendering." >&2
  exit 1
fi

render_one() {
  local html="$1"
  local pdf="$2"
  echo "==> Rendering $(basename "$pdf")..."
  "$CHROME_BIN" \
    --headless=new \
    --disable-gpu \
    --no-pdf-header-footer \
    --print-to-pdf="$pdf" \
    "file://$html" 2>/dev/null
  ls -lh "$pdf"
}

render_one "$TPL_DIR/macos.html"       "$PDF_DIR/macOS-Ghostty-Zsh-CheatSheet.pdf"
render_one "$TPL_DIR/linux.html"       "$PDF_DIR/Linux-Ghostty-Zsh-CheatSheet.pdf"
render_one "$TPL_DIR/windows-wsl.html" "$PDF_DIR/Windows-WSL-Zsh-CheatSheet.pdf"
echo "==> All 3 OS PDFs rendered cleanly!"
