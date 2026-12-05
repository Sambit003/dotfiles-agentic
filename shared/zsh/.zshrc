# ==============================================================================
# Core Toolchains & OS Environment (Silent — loaded for human & agent shells)
# ==============================================================================
typeset -U path PATH fpath FPATH

case "${LANG:-}" in
  ""|C|POSIX) export LANG="en_US.UTF-8" ;;
  *[Uu][Tt][Ff]-8*|*[Uu][Tt][Ff]8*) export LANG ;;
  *) export LANG="${LANG%%.*}.UTF-8" ;;
esac
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

# Load OS-specific paths, clipboard helpers, and platform shims
[[ -r "$XDG_CONFIG_HOME/dotfiles/os.zsh" ]] && source "$XDG_CONFIG_HOME/dotfiles/os.zsh"

# Load local user env (uv, agy, cargo, etc.) silently
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

export PYENV_ROOT="$HOME/.pyenv"
export BUN_INSTALL="$HOME/.bun"
export PROTO_HOME="$HOME/.proto"

# Build deduplicated PATH (only existing dirs prepended; preserves priority)
_dotfiles_prepend_path() {
  [[ -d "$1" ]] && path=("$1" $path)
}
_dotfiles_prepend_path "$PYENV_ROOT/bin"
_dotfiles_prepend_path "$PYENV_ROOT/shims"
_dotfiles_prepend_path "$HOME/.local/bin"
_dotfiles_prepend_path "$BUN_INSTALL/bin"
[[ -n "${PNPM_HOME:-}" ]] && _dotfiles_prepend_path "$PNPM_HOME"
_dotfiles_prepend_path "$PROTO_HOME/bin"
_dotfiles_prepend_path "$PROTO_HOME/shims"
[[ -n "${DOTFILES_NODE_BIN:-}" ]] && _dotfiles_prepend_path "$DOTFILES_NODE_BIN"
_dotfiles_prepend_path "$HOME/.antigravity-ide/antigravity-ide/bin"
unset -f _dotfiles_prepend_path
export PATH

# ==============================================================================
# Agent / Non-Interactive Shell Fast Path (<10ms, zero pager/ZLE noise)
# ==============================================================================
if [[ "$TERM" == "dumb" || ! -o interactive || -n "${AGENT_FAST_SHELL:-}" ]] || \
   [[ -n "${CLAUDECODE:-}${CODEX_SANDBOX:-}" && ! -t 1 ]]; then
  export PAGER="cat"
  export GIT_PAGER="cat"
  export NO_COLOR="${NO_COLOR:-1}"
  [[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
  return 0
fi

# ==============================================================================
# Powerlevel10k Instant Prompt (Human Interactive Shells Only)
# ==============================================================================
if [[ -r "${XDG_CACHE_HOME}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ==============================================================================
# Oh My Zsh Configuration
# ==============================================================================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

HYPHEN_INSENSITIVE="true"
ZSH_DISABLE_COMPFIX="true"
zstyle ':omz:update' mode auto
zstyle ':omz:update' frequency 13

ENABLE_CORRECTION="true"
DISABLE_UNTRACKED_FILES_DIRTY="true"
HIST_STAMPS="yyyy-mm-dd"

# Extra completions & autosuggestions tuning (must be set before oh-my-zsh.sh)
[[ -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src" ]] && \
  fpath+="${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src"
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=25
export ZSH_AUTOSUGGEST_USE_ASYNC=1
if [[ "${TERM_PROGRAM:-}" == "Apple_Terminal" ]]; then
  # macOS Terminal.app supports 256 colors (no 24-bit hex truecolor)
  export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=8"
else
  export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#6c7086"
fi

# Strict plugin order: fzf-tab after compinit, zsh-syntax-highlighting LAST
plugins=(
  git
  sudo
  extract
  fzf-tab
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# ==============================================================================
# Shell Options & Power-User History
# ==============================================================================
HISTSIZE=100000
SAVEHIST=100000

setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
setopt SHARE_HISTORY

setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt INTERACTIVE_COMMENTS
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END

# ==============================================================================
# Editor & Keybindings
# ==============================================================================
export EDITOR="${EDITOR:-vim}"
export VISUAL="${VISUAL:-vim}"

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

bindkey '^ ' autosuggest-accept

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# ==============================================================================
# fzf + Atuin + fzf-tab (Catppuccin Mocha Theme + Live Previews)
# ==============================================================================
if [[ "${TERM_PROGRAM:-}" == "Apple_Terminal" ]]; then
  # Use Terminal.app's native 16-color Catppuccin Mocha palette cleanly
  export FZF_DEFAULT_OPTS="--height 50% --layout=reverse --border=rounded --info=inline --color=16"
  _fzf_tab_color="--color=16"
else
  export FZF_DEFAULT_OPTS="\
--height 50% --layout=reverse --border=rounded --info=inline \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a,border:#6c7086"
  _fzf_tab_color="--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc,marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8,selected-bg:#45475a,border:#585b70"
fi

# Support both `fd` and Debian/Ubuntu's `fdfind`
_fd_cmd=""
(( $+commands[fd] )) && _fd_cmd="fd"
[[ -z "$_fd_cmd" ]] && (( $+commands[fdfind] )) && _fd_cmd="fdfind"

if [[ -n "$_fd_cmd" ]]; then
  export FZF_DEFAULT_COMMAND="${_fd_cmd} --type f --hidden --strip-cwd-prefix --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="${_fd_cmd} --type d --hidden --strip-cwd-prefix --exclude .git"

  _fzf_compgen_path() { "${_fd_cmd}" --hidden --follow --exclude .git . "$1"; }
  _fzf_compgen_dir()  { "${_fd_cmd}" --type d --hidden --follow --exclude .git . "$1"; }
fi

_bat_cmd=""
(( $+commands[bat] )) && _bat_cmd="bat"
[[ -z "$_bat_cmd" ]] && (( $+commands[batcat] )) && _bat_cmd="batcat"

[[ -n "$_bat_cmd" ]] && export FZF_CTRL_T_OPTS="--preview '${_bat_cmd} -n --color=always --line-range :300 {}'"
(( $+commands[eza] )) && export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}'"

# Cache static CLI shell-init output (auto-refreshes whenever binary updates)
_dotfiles_cached_eval() {
  local name="$1" bin="$2"; shift 2
  (( $+commands[$bin] )) || return 0
  local cache="${XDG_CACHE_HOME}/dotfiles/${name}.zsh"
  if [[ ! -s "$cache" || "${commands[$bin]}" -nt "$cache" ]]; then
    mkdir -p "${cache:h}"
    "$@" >| "$cache"
  fi
  source "$cache"
}

# Load fzf keybindings (Ctrl+T files, Alt+C dirs) & completion.
# Supports fzf >= 0.48 (`fzf --zsh`) and falls back cleanly on Ubuntu 22.04/24.04 apt fzf (<0.48).
if (( $+commands[fzf] )); then
  _fzf_cache="${XDG_CACHE_HOME}/dotfiles/fzf.zsh"
  if [[ ! -s "$_fzf_cache" || "${commands[fzf]}" -nt "$_fzf_cache" ]]; then
    mkdir -p "${_fzf_cache:h}"
    if fzf --zsh >| "$_fzf_cache" 2>/dev/null && [[ -s "$_fzf_cache" ]]; then
      :
    else
      : >| "$_fzf_cache"
      [[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && cat /usr/share/doc/fzf/examples/key-bindings.zsh >> "$_fzf_cache"
      [[ -r /usr/share/doc/fzf/examples/completion.zsh ]] && cat /usr/share/doc/fzf/examples/completion.zsh >> "$_fzf_cache"
    fi
  fi
  [[ -s "$_fzf_cache" ]] && source "$_fzf_cache"
  unset _fzf_cache
fi

# Atuin (SQLite fuzzy history on Ctrl+R; keeps Up/Down as inline prefix search)
_dotfiles_cached_eval atuin atuin atuin init zsh --disable-up-arrow

# Re-bind Tab to fzf-tab after `fzf --zsh` so Tab triggers fzf-tab previews
(( $+functions[enable-fzf-tab] )) && enable-fzf-tab

# fzf-tab completion styling & live previews
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' fzf-flags \
  --height=55% --layout=reverse --border=rounded --info=inline-right \
  "$_fzf_tab_color"
unset _fzf_tab_color

if (( $+commands[eza] )); then
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons=always --color=always $realpath'
  zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --icons=always --color=always $realpath'
fi
if [[ -n "$_bat_cmd" ]]; then
  zstyle ':fzf-tab:complete:(cat|bat|less|head|tail|vim|nvim|nano|code|open|rm|cp|mv):*' fzf-preview \
    "if [[ -d \$realpath ]]; then eza -1 --icons=always --color=always \$realpath; else ${_bat_cmd} --style=numbers --color=always --line-range=:150 \$realpath 2>/dev/null || cat \$realpath; fi"
fi
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview 'ps -p $word -o pid,ppid,%cpu,%mem,etime,command'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-flags --preview-window=down:4:wrap
zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview \
  'git diff --color=always $word | delta 2>/dev/null || git diff --color=always $word'
zstyle ':fzf-tab:complete:git-log:*' fzf-preview 'git log --color=always $word'
zstyle ':fzf-tab:complete:git-(checkout|switch|merge|rebase):*' fzf-preview \
  'git log --oneline --graph --date=short --color=always --pretty="format:%C(auto)%cd %h%d %s" $word 2>/dev/null || eza -1 --color=always $realpath'

# ==============================================================================
# Zoxide, direnv, Interactive Runtime Hooks, Powerlevel10k & Local Overrides
# ==============================================================================
_dotfiles_cached_eval zoxide zoxide zoxide init zsh
_dotfiles_cached_eval direnv direnv direnv hook zsh
(( $+commands[pyenv] ))  && eval "$(pyenv init --no-rehash -)"
unset -f _dotfiles_cached_eval
[[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
