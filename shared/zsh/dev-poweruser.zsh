# ==============================================================================
# Developer Power-User Aliases, Functions & Fuzzy Workflows (Cross-OS)
# Auto-loaded by Oh My Zsh from $ZSH_CUSTOM/dev-poweruser.zsh
# Platform-specific helpers (port, killport, localip, _clip_copy) live in os.zsh
# ==============================================================================

# --- Modern CLI Replacements --------------------------------------------------
if (( $+commands[eza] )); then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --icons=auto --group-directories-first --git'
  alias la='eza -lah --icons=auto --group-directories-first --git'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
  alias lta='eza --tree --level=3 -a --icons=auto --group-directories-first --ignore-glob=".git|node_modules"'
fi

if (( $+commands[bat] )) || (( $+commands[batcat] )); then
  local _b="${commands[bat]:-$commands[batcat]}"
  alias cat="${_b} --paging=never"
  alias catp="${_b}"
  export BAT_THEME="Catppuccin Mocha"
  export MANPAGER="sh -c 'col -bx | ${_b} -l man -p'"
  export MANROFFOPT="-c"
fi

(( $+commands[btop] )) && alias top='btop'
(( $+commands[lazygit] )) && alias lg='lazygit'

# --- Quick Navigation ---------------------------------------------------------
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias d='dirs -v'
alias cdi='zi'

# --- Git Shortcuts ------------------------------------------------------------
alias gs='git status -sb'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias gla='git log --oneline --graph --decorate --all -30'

# --- Config & Shell Utilities -------------------------------------------------
alias reload='exec zsh'
alias zsh-config='${EDITOR:-vim} ~/.zshrc'
alias dev-config='${EDITOR:-vim} ~/.oh-my-zsh/custom/dev-poweruser.zsh'
alias agent-config='${EDITOR:-vim} ~/.oh-my-zsh/custom/agentic-dev.zsh'
alias path='print -l $path'
alias myip='curl -fsSL https://ifconfig.me && echo'

# --- Cross-OS Developer Functions ---------------------------------------------
mkcd() { mkdir -p "$1" && cd "$1"; }

# Fuzzy-find a file with preview and open in $EDITOR
ff() {
  local fd_bin="${commands[fd]:-${commands[fdfind]:-fd}}"
  local bat_bin="${commands[bat]:-${commands[batcat]:-bat}}"
  local file
  file=$("$fd_bin" --type f --hidden --strip-cwd-prefix --exclude .git | \
    fzf --preview "$bat_bin -n --color=always --line-range :300 {}")
  [[ -n "$file" ]] && ${EDITOR:-vim} "$file"
}

# Live ripgrep + fzf + bat preview -> jump straight to file:line in $EDITOR
frg() {
  local bat_bin="${commands[bat]:-${commands[batcat]:-bat}}"
  local result file line
  result=$(rg --color=always --line-number --no-heading --smart-case "${*:-}" | \
    fzf --ansi \
        --delimiter : \
        --preview "$bat_bin --color=always {1} --highlight-line {2}" \
        --preview-window 'up,60%,border-bottom,+{2}+3/3,~3')
  if [[ -n "$result" ]]; then
    file="${result%%:*}"
    line="${${result#*:}%%:*}"
    ${EDITOR:-vim} "+${line}" "$file"
  fi
}

# Fuzzy-checkout a local or remote Git branch with commit log preview
fbr() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repository"; return 1; }
  local branch
  branch=$(git branch --all --color=always --sort=-committerdate | grep -v '/HEAD' | \
    fzf --ansi --no-multi \
        --preview 'git log --oneline --graph --date=short --color=always --pretty="format:%C(auto)%cd %h%d %s" $(echo {} | sed "s/.* //") -20' | \
    sed 's/^[* ]*//' | sed 's#^remotes/origin/##')
  [[ -n "$branch" ]] && git checkout "$branch"
}

# Fuzzy-browse Git commit history with delta/color diff preview
flog() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repository"; return 1; }
  git log --graph --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" | \
    fzf --ansi --no-sort --reverse --tiebreak=index \
        --preview 'git show --color=always $(echo {} | grep -oE "[a-f0-9]{7,}" | head -1) | delta --width=$FZF_PREVIEW_COLUMNS 2>/dev/null || git show --color=always $(echo {} | grep -oE "[a-f0-9]{7,}" | head -1)' \
        --bind 'enter:execute(git show --color=always $(echo {} | grep -oE "[a-f0-9]{7,}" | head -1) | less -R)'
}

# Fuzzy-select and kill a running process
fkill() {
  local pid
  pid=$(ps -ef | sed 1d | fzf -m --header='TAB to multi-select processes to kill' | awk '{print $2}')
  if [[ -n "$pid" ]]; then
    echo "$pid" | xargs kill -"${1:-9}"
  fi
}

# Benchmark interactive Zsh startup speed (5 runs)
zshbench() {
  for i in {1..5}; do /usr/bin/time zsh -i -c exit; done
}
