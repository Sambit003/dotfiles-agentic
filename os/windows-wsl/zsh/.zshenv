# ==============================================================================
# Windows (WSL2) Zsh Environment (symlinked to ~/.zshenv)
# Prevents Ubuntu/Debian /etc/zsh/zshrc from running compinit before ~/.zshrc,
# keeping TERM=dumb agent shells <20ms and avoiding duplicate compinit in OMZ.
# ==============================================================================
skip_global_compinit=1

[[ -r "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"
