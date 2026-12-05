#!/usr/bin/env bash
set -euo pipefail

# Renders all per-OS Catppuccin Mocha HTML cheat sheets to PDFs using headless Chrome/Chromium/Edge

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
  "$(command -v chromium-browser 2>/dev/null || true)" \
  "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe" \
  "/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" \
  "/c/Program Files/Google/Chrome/Application/chrome.exe" \
  "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"; do
  if [[ -n "$candidate" && -x "$candidate" ]]; then
    CHROME_BIN="$candidate"
    break
  fi
done

if [[ -z "$CHROME_BIN" ]]; then
  echo "Error: Chrome, Chromium, or Edge not found for headless PDF rendering." >&2
  exit 1
fi

render_one() {
  local html="$1"
  local pdf="$2"
  local url="file://$html"
  local out="$pdf"

  # Translate WSL/MSYS paths when invoking Windows chrome.exe / msedge.exe
  if [[ "$CHROME_BIN" == *.exe ]]; then
    if command -v wslpath >/dev/null 2>&1; then
      out="$(wslpath -w "$pdf")"
      url="file:///$(wslpath -m "$html")"
    elif command -v cygpath >/dev/null 2>&1; then
      out="$(cygpath -w "$pdf")"
      url="file:///$(cygpath -m "$html")"
    fi
  fi

  echo "==> Rendering $(basename "$pdf")..."
  "$CHROME_BIN" \
    --headless=new \
    --disable-gpu \
    --no-pdf-header-footer \
    --print-to-pdf="$out" \
    "$url" 2>/dev/null
  ls -lh "$pdf"
}

render_one "$TPL_DIR/macos.html"          "$PDF_DIR/macOS-Ghostty-Zsh-CheatSheet.pdf"
render_one "$TPL_DIR/linux.html"          "$PDF_DIR/Linux-Ghostty-Zsh-CheatSheet.pdf"
render_one "$TPL_DIR/windows-wsl.html"    "$PDF_DIR/Windows-WSL-Zsh-CheatSheet.pdf"
render_one "$TPL_DIR/windows-native.html" "$PDF_DIR/Windows-Native-PowerShell-CheatSheet.pdf"
echo "==> All 4 OS PDFs rendered cleanly!"
