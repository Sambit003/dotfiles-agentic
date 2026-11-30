#!/usr/bin/env bash
set -euo pipefail

# macOS Dotfiles Installer (Apple Silicon & Intel)
# Usage: ./os/macos/install.sh [--skip-packages]

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SKIP_PACKAGES=false
[[ "${1:-}" == "--skip-packages" ]] && SKIP_PACKAGES=true

BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "  [ok] $dst -> $src"
    return 0
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP_DIR"
    cp -a "$dst" "$BACKUP_DIR/$(basename "$dst").bak" 2>/dev/null || true
    rm -rf "$dst"
    echo "  [backup] saved previous $dst to $BACKUP_DIR"
  fi
  ln -s "$src" "$dst"
  echo "  [link] $dst -> $src"
}

echo "==> Installing macOS Agentic Terminal Dotfiles from $REPO_DIR"

if [[ "$SKIP_PACKAGES" == "false" ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew is required on macOS: https://brew.sh" >&2
    exit 1
  fi
  echo "==> Installing Homebrew packages & Nerd Font..."
  brew install --cask ghostty font-jetbrains-mono-nerd-font || true
  brew install atuin bat btop direnv eza fd fzf gh git-delta jq lazygit ripgrep tlrc tmux zoxide
fi

# Install Oh My Zsh + Powerlevel10k + plugins if missing
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
[[ -d "$ZSH_CUSTOM/themes/powerlevel10k" ]] || git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
[[ -d "$ZSH_CUSTOM/plugins/fzf-tab" ]] || git clone --depth=1 https://github.com/Aloxaf/fzf-tab "$ZSH_CUSTOM/plugins/fzf-tab"
[[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]] || git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
[[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]] || git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
[[ -d "$ZSH_CUSTOM/plugins/zsh-completions" ]] || git clone --depth=1 https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"

echo "==> Linking shared & macOS-specific configs..."
GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
link_file "$REPO_DIR/shared/ghostty/config.common"      "$GHOSTTY_DIR/config.common"
link_file "$REPO_DIR/os/macos/ghostty/config.ghostty"   "$GHOSTTY_DIR/config.ghostty"

link_file "$REPO_DIR/os/macos/zsh/os.zsh"               "$HOME/.config/dotfiles/os.zsh"
link_file "$REPO_DIR/shared/zsh/.zshrc"                 "$HOME/.zshrc"
link_file "$REPO_DIR/shared/zsh/dev-poweruser.zsh"      "$ZSH_CUSTOM/dev-poweruser.zsh"
link_file "$REPO_DIR/shared/zsh/agentic-dev.zsh"        "$ZSH_CUSTOM/agentic-dev.zsh"
link_file "$REPO_DIR/shared/p10k/.p10k.zsh"             "$HOME/.p10k.zsh"

link_file "$REPO_DIR/os/macos/git/os.gitconfig"         "$HOME/.config/dotfiles/os.gitconfig"
link_file "$REPO_DIR/shared/git/.gitconfig"             "$HOME/.gitconfig"

link_file "$REPO_DIR/shared/atuin/config.toml"          "$HOME/.config/atuin/config.toml"
link_file "$REPO_DIR/shared/bat/config"                 "$HOME/.config/bat/config"
link_file "$REPO_DIR/shared/lazygit/config.yml"         "$HOME/.config/lazygit/config.yml"

link_file "$REPO_DIR/shared/tmux/tmux.common.conf"      "$HOME/.config/tmux/tmux.common.conf"
link_file "$REPO_DIR/os/macos/tmux/tmux.conf"           "$HOME/.config/tmux/tmux.conf"

# Also install Catppuccin Mocha profile for macOS default Terminal.app
if [[ -x "$REPO_DIR/os/macos/apple-terminal/install-terminal-profile.sh" ]]; then
  "$REPO_DIR/os/macos/apple-terminal/install-terminal-profile.sh"
fi

# Import Zsh history into Atuin & warm tldr cache if available
command -v atuin >/dev/null 2>&1 && atuin import zsh >/dev/null 2>&1 || true
command -v tldr  >/dev/null 2>&1 && tldr --update >/dev/null 2>&1 || true

echo ""
echo "==> macOS install complete!"
echo "    1. Add personal Git identity to ~/.gitconfig.local if not set:"
echo "       git config --file ~/.gitconfig.local user.name 'Your Name'"
echo "       git config --file ~/.gitconfig.local user.email 'you@example.com'"
echo "    2. Validate Ghostty: ghostty +validate-config"
echo "    3. Quit (Cmd+Q) and reopen Ghostty."
