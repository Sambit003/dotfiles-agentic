#!/usr/bin/env bash
set -euo pipefail

# Linux Dotfiles Installer (Ubuntu/Debian, Fedora, Arch + Ghostty)
# Usage: ./os/linux/install.sh [--skip-packages]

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

echo "==> Installing Linux Agentic Terminal Dotfiles from $REPO_DIR"

if [[ "$SKIP_PACKAGES" == "false" ]]; then
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y zsh git curl fzf ripgrep fd-find bat btop jq tmux direnv xclip wl-clipboard
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y zsh git curl fzf ripgrep fd-find bat btop jq tmux direnv eza zoxide git-delta gh xclip wl-clipboard
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Syu --noconfirm zsh git curl fzf ripgrep fd bat btop jq tmux direnv eza zoxide git-delta lazygit atuin github-cli tealdeer xclip wl-clipboard ttf-jetbrains-mono-nerd ghostty
  fi
  echo "==> Note: Install any remaining modern tools (atuin, eza, zoxide, git-delta, lazygit, tlrc, gh, ghostty) via Linuxbrew or distro repos if not present."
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

echo "==> Linking shared & Linux-specific configs..."
link_file "$REPO_DIR/shared/ghostty/config.common"      "$HOME/.config/ghostty/config.common"
link_file "$REPO_DIR/os/linux/ghostty/config"           "$HOME/.config/ghostty/config"

link_file "$REPO_DIR/os/linux/zsh/os.zsh"               "$HOME/.config/dotfiles/os.zsh"
link_file "$REPO_DIR/shared/zsh/.zshrc"                 "$HOME/.zshrc"
link_file "$REPO_DIR/shared/zsh/dev-poweruser.zsh"      "$ZSH_CUSTOM/dev-poweruser.zsh"
link_file "$REPO_DIR/shared/zsh/agentic-dev.zsh"        "$ZSH_CUSTOM/agentic-dev.zsh"
link_file "$REPO_DIR/shared/p10k/.p10k.zsh"             "$HOME/.p10k.zsh"

link_file "$REPO_DIR/os/linux/git/os.gitconfig"         "$HOME/.config/dotfiles/os.gitconfig"
link_file "$REPO_DIR/shared/git/.gitconfig"             "$HOME/.gitconfig"

link_file "$REPO_DIR/shared/atuin/config.toml"          "$HOME/.config/atuin/config.toml"
link_file "$REPO_DIR/shared/bat/config"                 "$HOME/.config/bat/config"
link_file "$REPO_DIR/shared/lazygit/config.yml"         "$HOME/.config/lazygit/config.yml"

link_file "$REPO_DIR/shared/tmux/tmux.common.conf"      "$HOME/.config/tmux/tmux.common.conf"
link_file "$REPO_DIR/os/linux/tmux/tmux.conf"           "$HOME/.config/tmux/tmux.conf"

command -v atuin >/dev/null 2>&1 && atuin import zsh >/dev/null 2>&1 || true

echo "==> Linux install complete! Run 'chsh -s $(which zsh)' if Zsh isn't your default shell."
