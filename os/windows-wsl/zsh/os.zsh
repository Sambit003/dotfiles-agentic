# ==============================================================================
# Windows (WSL2) Zsh Environment & Helpers
# Symlinked to ~/.config/dotfiles/os.zsh
# ==============================================================================

[[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"

export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"

# Cross-OS clipboard implementation via Windows host clip.exe / PowerShell
_clip_copy()  { clip.exe; }
_clip_paste() { powershell.exe -NoProfile -Command Get-Clipboard | tr -d '\r'; }

# Open files/URLs on the Windows host from inside WSL2
open() {
  if (( $+commands[wslview] )); then
    wslview "$@"
  else
    explorer.exe "$(wslpath -w "${1:-.}")"
  fi
}

alias localip="ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if(\$i==\"src\") print \$(i+1)}'"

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
