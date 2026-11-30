# ==============================================================================
# Linux-Specific Zsh Environment & Helpers (Ubuntu/Debian/Fedora/Arch)
# Symlinked to ~/.config/dotfiles/os.zsh
# ==============================================================================

# Linuxbrew if installed (static env — avoids ~50-150ms brew fork on every shell)
if [[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
  export HOMEBREW_PREFIX="/home/linuxbrew/.linuxbrew"
  export HOMEBREW_CELLAR="/home/linuxbrew/.linuxbrew/Cellar"
  export HOMEBREW_REPOSITORY="/home/linuxbrew/.linuxbrew/Homebrew"
  [[ -d "/home/linuxbrew/.linuxbrew/share/zsh/site-functions" ]] && \
    fpath=("/home/linuxbrew/.linuxbrew/share/zsh/site-functions" $fpath)
  path=("/home/linuxbrew/.linuxbrew/bin" "/home/linuxbrew/.linuxbrew/sbin" $path)
  export INFOPATH="/home/linuxbrew/.linuxbrew/share/info:${INFOPATH:-}"
fi

export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"

# Cross-OS clipboard implementation (Wayland wl-copy -> X11 xclip -> xsel)
_clip_copy() {
  if [[ -n "${WAYLAND_DISPLAY:-}" ]] && (( $+commands[wl-copy] )); then
    wl-copy
  elif (( $+commands[xclip] )); then
    xclip -selection clipboard
  elif (( $+commands[xsel] )); then
    xsel --clipboard --input
  else
    echo "Install wl-clipboard (Wayland) or xclip (X11) for clipboard support" >&2
    return 1
  fi
}

_clip_paste() {
  if [[ -n "${WAYLAND_DISPLAY:-}" ]] && (( $+commands[wl-paste] )); then
    wl-paste
  elif (( $+commands[xclip] )); then
    xclip -selection clipboard -o
  elif (( $+commands[xsel] )); then
    xsel --clipboard --output
  fi
}

# Linux aliases & utilities
alias ghostty-config='${EDITOR:-vim} "$HOME/.config/ghostty/config"'
alias localip="ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if(\$i==\"src\") print \$(i+1)}'"
alias open='xdg-open'

port() {
  if [[ -z "$1" ]]; then
    ss -tulpn 2>/dev/null || lsof -nP -iTCP -sTCP:LISTEN
  else
    ss -tulpn "sport = :$1" 2>/dev/null || lsof -nP -iTCP:"$1" -sTCP:LISTEN
  fi
}

killport() {
  if [[ -z "$1" ]]; then
    echo "Usage: killport <port>"
    return 1
  fi
  if (( $+commands[fuser] )); then
    fuser -k "${1}/tcp"
  else
    local pids
    pids=$(lsof -tiTCP:"$1" -sTCP:LISTEN)
    [[ -z "$pids" ]] && { echo "No process listening on port $1"; return 1; }
    echo "$pids" | xargs kill -9
  fi
}
