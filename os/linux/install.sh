#!/usr/bin/env bash
set -euo pipefail

# Linux Dotfiles Installer (Ubuntu/Debian, Fedora, Arch + Ghostty, Ptyxis, GNOME Terminal)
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

  # Fill in modern Rust/Go CLIs via Linuxbrew when available (no root required)
  BREW_BIN="$(command -v brew 2>/dev/null || true)"
  [[ -z "$BREW_BIN" && -x "/home/linuxbrew/.linuxbrew/bin/brew" ]] && BREW_BIN="/home/linuxbrew/.linuxbrew/bin/brew"
  if [[ -n "$BREW_BIN" ]]; then
    echo "==> Installing modern CLIs via Linuxbrew..."
    HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_UPGRADE=1 "$BREW_BIN" install \
      atuin bat btop direnv eza fd git-delta lazygit ripgrep tlrc tmux zoxide || true
  else
    echo "==> Note: Install any remaining modern tools (atuin, eza, zoxide, git-delta, lazygit, tlrc, gh, ghostty) via Linuxbrew or distro repos if not present."
  fi

  # Install JetBrainsMono Nerd Font locally if not already registered
  FC_LIST="/usr/bin/fc-list"
  [[ -x "$FC_LIST" ]] || FC_LIST="$(command -v fc-list 2>/dev/null || true)"
  FC_CACHE="/usr/bin/fc-cache"
  [[ -x "$FC_CACHE" ]] || FC_CACHE="$(command -v fc-cache 2>/dev/null || true)"
  installed_fonts=""
  [[ -n "$FC_LIST" ]] && installed_fonts="$("$FC_LIST" : family 2>/dev/null || true)"
  if [[ -n "$FC_LIST" ]] && ! grep -qi "JetBrainsMono Nerd Font" <<< "$installed_fonts"; then
    echo "==> Installing JetBrainsMono Nerd Font into ~/.local/share/fonts/JetBrainsMonoNerdFont..."
    FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
    mkdir -p "$FONT_DIR"
    TMP_TAR="$(mktemp /tmp/jbmono-nf.XXXXXX.tar.xz)"
    if curl -fsSL -L "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" -o "$TMP_TAR"; then
      tar -xf "$TMP_TAR" -C "$FONT_DIR" --wildcards '*.ttf'
      [[ -n "$FC_CACHE" ]] && "$FC_CACHE" -f "$FONT_DIR" || true
    fi
    rm -f "$TMP_TAR"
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

echo "==> Linking shared & Linux-specific configs..."
link_file "$REPO_DIR/shared/ghostty/config.common"      "$HOME/.config/ghostty/config.common"
link_file "$REPO_DIR/os/linux/ghostty/config"           "$HOME/.config/ghostty/config"

link_file "$REPO_DIR/os/linux/zsh/.zshenv"              "$HOME/.zshenv"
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

# Also install Catppuccin Mocha profiles for detected Linux native terminals
if [[ -x "$REPO_DIR/os/linux/ptyxis/install-ptyxis-profile.sh" ]]; then
  echo "==> Configuring GNOME Ptyxis (if installed)..."
  "$REPO_DIR/os/linux/ptyxis/install-ptyxis-profile.sh"
fi
if [[ -x "$REPO_DIR/os/linux/gnome-terminal/install-gnome-terminal-profile.sh" ]]; then
  echo "==> Configuring GNOME Terminal (if installed)..."
  "$REPO_DIR/os/linux/gnome-terminal/install-gnome-terminal-profile.sh"
fi

command -v atuin >/dev/null 2>&1 && atuin import zsh >/dev/null 2>&1 || true
command -v tldr  >/dev/null 2>&1 && tldr --update >/dev/null 2>&1 || true

echo ""
echo "==> Linux install complete!"
echo "    1. Add personal Git identity to ~/.gitconfig.local if not set:"
echo "       git config --file ~/.gitconfig.local user.name 'Your Name'"
echo "       git config --file ~/.gitconfig.local user.email 'you@example.com'"
echo "    2. Run 'chsh -s $(command -v zsh)' if Zsh isn't your default shell."
echo "    3. Validate Ghostty: ghostty +validate-config"
