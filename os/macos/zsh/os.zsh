# ==============================================================================
# macOS-Specific Zsh Environment & Helpers (Apple Silicon & Intel)
# Symlinked to ~/.config/dotfiles/os.zsh
# ==============================================================================

# Homebrew environment (works on both Apple Silicon /opt/homebrew & Intel /usr/local)
if [[ -x "/opt/homebrew/bin/brew" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv zsh)"
elif [[ -x "/usr/local/bin/brew" ]]; then
  eval "$(/usr/local/bin/brew shellenv zsh)"
fi

export PNPM_HOME="$HOME/Library/pnpm"

# Keep Homebrew Node@24 ahead of proto shims if installed
if [[ -n "${HOMEBREW_PREFIX:-}" && -d "${HOMEBREW_PREFIX}/opt/node@24/bin" ]]; then
  export DOTFILES_NODE_BIN="${HOMEBREW_PREFIX}/opt/node@24/bin"
fi

# Cross-OS clipboard implementation
_clip_copy()  { pbcopy; }
_clip_paste() { pbpaste; }

# macOS aliases & utilities
alias ghostty-config='${EDITOR:-vim} "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"'
alias localip='ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1'

port() {
  if [[ -z "$1" ]]; then
    lsof -nP -iTCP -sTCP:LISTEN
  else
    lsof -nP -iTCP:"$1" -sTCP:LISTEN
  fi
}

killport() {
  if [[ -z "$1" ]]; then
    echo "Usage: killport <port>"
    return 1
  fi
  local pids
  pids=$(lsof -tiTCP:"$1" -sTCP:LISTEN)
  if [[ -z "$pids" ]]; then
    echo "No process listening on port $1"
    return 1
  fi
  echo "Killing PID(s) on port $1: $pids"
  echo "$pids" | xargs kill -9
}
