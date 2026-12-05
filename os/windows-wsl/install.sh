#!/usr/bin/env bash
set -euo pipefail

# Windows (WSL2) Dotfiles Installer (Ubuntu/Debian WSL2 + Windows Terminal + Wintty)
# Usage: ./os/windows-wsl/install.sh [--skip-packages]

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

echo "==> Installing Windows/WSL2 Agentic Terminal Dotfiles from $REPO_DIR"

if [[ "$SKIP_PACKAGES" == "false" ]]; then
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y zsh git curl fzf ripgrep fd-find bat btop jq tmux direnv wslu
  fi

  # Fill in modern Rust/Go CLIs via Linuxbrew when available (including modern fzf >= 0.48)
  BREW_BIN="$(command -v brew 2>/dev/null || true)"
  [[ -z "$BREW_BIN" && -x "/home/linuxbrew/.linuxbrew/bin/brew" ]] && BREW_BIN="/home/linuxbrew/.linuxbrew/bin/brew"
  if [[ -n "$BREW_BIN" ]]; then
    echo "==> Installing modern CLIs via Linuxbrew..."
    HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_UPGRADE=1 "$BREW_BIN" install \
      atuin eza fzf git-delta gh lazygit tlrc zoxide || true
  else
    echo "==> Tip: Install Linuxbrew in WSL2 for latest atuin/eza/fzf/delta/lazygit/gh/zoxide: https://brew.sh"
  fi
fi

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
[[ -d "$ZSH_CUSTOM/themes/powerlevel10k" ]] || git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"
[[ -d "$ZSH_CUSTOM/plugins/fzf-tab" ]] || git clone --depth=1 https://github.com/Aloxaf/fzf-tab "$ZSH_CUSTOM/plugins/fzf-tab"
[[ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]] || git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
[[ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]] || git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
[[ -d "$ZSH_CUSTOM/plugins/zsh-completions" ]] || git clone --depth=1 https://github.com/zsh-users/zsh-completions "$ZSH_CUSTOM/plugins/zsh-completions"

echo "==> Linking shared & WSL2-specific configs..."
link_file "$REPO_DIR/os/windows-wsl/zsh/.zshenv"        "$HOME/.zshenv"
link_file "$REPO_DIR/os/windows-wsl/zsh/os.zsh"         "$HOME/.config/dotfiles/os.zsh"
link_file "$REPO_DIR/shared/zsh/.zshrc"                 "$HOME/.zshrc"
link_file "$REPO_DIR/shared/zsh/dev-poweruser.zsh"      "$ZSH_CUSTOM/dev-poweruser.zsh"
link_file "$REPO_DIR/shared/zsh/agentic-dev.zsh"        "$ZSH_CUSTOM/agentic-dev.zsh"
link_file "$REPO_DIR/shared/p10k/.p10k.zsh"             "$HOME/.p10k.zsh"

link_file "$REPO_DIR/os/windows-wsl/git/os.gitconfig"   "$HOME/.config/dotfiles/os.gitconfig"
link_file "$REPO_DIR/shared/git/.gitconfig"             "$HOME/.gitconfig"

link_file "$REPO_DIR/shared/atuin/config.toml"          "$HOME/.config/atuin/config.toml"
link_file "$REPO_DIR/shared/bat/config"                 "$HOME/.config/bat/config"
link_file "$REPO_DIR/shared/lazygit/config.yml"         "$HOME/.config/lazygit/config.yml"

link_file "$REPO_DIR/shared/tmux/tmux.common.conf"      "$HOME/.config/tmux/tmux.common.conf"
link_file "$REPO_DIR/os/windows-wsl/tmux/tmux.conf"     "$HOME/.config/tmux/tmux.conf"

export PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:$PATH"
command -v atuin >/dev/null 2>&1 && atuin import zsh >/dev/null 2>&1 || true
command -v tldr  >/dev/null 2>&1 && tldr --update >/dev/null 2>&1 || true

WIN_REPO_DIR=""
if command -v wslpath >/dev/null 2>&1; then
  WIN_REPO_DIR="$(wslpath -w "$REPO_DIR" 2>/dev/null || true)"
fi

echo ""
echo "==> WSL2 install complete! Next steps on the Windows host (PowerShell):"
echo "    1. Install JetBrainsMono Nerd Font:"
echo "       winget install --id DEVCOM.JetBrainsMonoNerdFont --exact"
echo "    2. Merge Catppuccin Mocha + keybindings into Windows Terminal:"
echo "       pwsh -File \"${WIN_REPO_DIR:-<repo>}\\os\\windows-wsl\\windows-terminal\\install-windows-terminal.ps1\""
echo "    3. Install Wintty (libghostty for Windows) config (if using Wintty):"
echo "       pwsh -File \"${WIN_REPO_DIR:-<repo>}\\os\\windows-wsl\\wintty\\install-wintty.ps1\""
