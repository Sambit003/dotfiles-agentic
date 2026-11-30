# ==============================================================================
# Human + Agent Power-User Workflows (Cross-OS)
# Auto-loaded by Oh My Zsh from $ZSH_CUSTOM/agentic-dev.zsh
# Uses `_clip_copy` defined in OS-specific os.zsh (pbcopy / wl-copy / xclip / clip.exe)
# ==============================================================================

# --- 1. Auto-Titled AI Coding Agent Launchers ---------------------------------
_agent_run() {
  local label="$1"
  local bin="$2"
  shift 2

  if ! (( $+commands[$bin] )); then
    echo "Agent CLI not found: $bin"
    return 127
  fi

  local repo branch title
  repo="${PWD:t}"
  branch=$(git symbolic-ref --short HEAD 2>/dev/null)
  title="${label} · ${repo}${branch:+/${branch}}"

  printf '\033]2;%s\007' "$title"
  command "$bin" "$@"
  local exit_code=$?
  printf '\033]2;%s\007' "${PWD:t}"
  return $exit_code
}

ag()   { _agent_run "agy"      agy      "$@"; }
cc()   { _agent_run "claude"   claude   "$@"; }
cx()   { _agent_run "codex"    codex    "$@"; }
oc()   { _agent_run "opencode" opencode "$@"; }
gmi()  { _agent_run "gemini"   gemini   "$@"; }
cpai() { _agent_run "copilot"  copilot  "$@"; }

# --- 2. Parallel Multi-Agent Git Worktrees ------------------------------------
# Usage: gwa <branch> [cc|cx|ag|oc|gmi|cpai]
gwa() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not inside a git repo"; return 1; }
  local branch="$1"
  local agent="${2:-}"
  if [[ -z "$branch" ]]; then
    echo "Usage: gwa <branch> [cc|cx|ag|oc|gmi|cpai]"
    return 1
  fi

  local root repo safe_branch target
  root=$(git rev-parse --show-toplevel)
  repo="${root:t}"
  safe_branch="${branch//\//-}"
  target="${root:h}/${repo}-${safe_branch}"

  if [[ -d "$target" ]]; then
    echo "Worktree already exists -> $target"
  elif git show-ref --verify --quiet "refs/heads/$branch"; then
    git worktree add "$target" "$branch" || return 1
  else
    git worktree add -b "$branch" "$target" || return 1
  fi

  local envfile
  for envfile in "$root"/.env*(N); do
    local base="${envfile:t}"
    [[ "$base" == ".env.example" || "$base" == ".env.sample" ]] && continue
    [[ -f "$envfile" && ! -e "$target/$base" ]] && cp "$envfile" "$target/$base"
  done

  cd "$target" || return 1
  echo "Ready in worktree: $target (branch: $branch)"

  if [[ -n "$agent" ]]; then
    if (( $+functions[$agent] )); then
      "$agent"
    elif (( $+commands[$agent] )); then
      _agent_run "$agent" "$agent"
    else
      echo "Unknown agent launcher: $agent"
    fi
  fi
}

gwo() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not inside a git repo"; return 1; }
  local target
  target=$(git worktree list | \
    fzf --height=50% --reverse \
        --header='Enter: jump to worktree' \
        --preview 'dir=$(echo {} | awk "{print \$1}"); echo "=== STATUS ==="; git -C "$dir" status -sb; echo ""; echo "=== RECENT ==="; git -C "$dir" log --oneline --color=always -10' | \
    awk '{print $1}')
  [[ -n "$target" ]] && cd "$target"
}

gwd() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not inside a git repo"; return 1; }
  local selected
  selected=$(git worktree list | tail -n +2 | \
    fzf -m --height=50% --reverse \
        --header='TAB: multi-select worktrees to remove | Enter: remove' \
        --preview 'dir=$(echo {} | awk "{print \$1}"); git -C "$dir" status -sb; echo ""; git -C "$dir" log --oneline --color=always -8' | \
    awk '{print $1}')
  [[ -z "$selected" ]] && return 0

  local dir
  while IFS= read -r dir; do
    [[ -z "$dir" ]] && continue
    if [[ "$PWD" == "$dir"* ]]; then
      cd "$(git worktree list | head -n 1 | awk '{print $1}')" || return 1
    fi
    echo "Removing worktree: $dir"
    git worktree remove "$dir" || echo "Skipped (dirty — use 'git worktree remove --force $dir' if sure)"
  done <<< "$selected"
  git worktree prune
}

alias gwl='git worktree list'

# --- 3. Human <-> Agent Safety & Context Bridge -------------------------------
snap() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not inside a git repo"; return 1; }
  local label="${*:-pre-agent}"
  local stamp sha
  stamp=$(date +%Y%m%d-%H%M%S)
  sha=$(git stash create "snap(${stamp}): ${label}")
  if [[ -z "$sha" ]]; then
    echo "Working tree is clean (HEAD = $(git rev-parse --short HEAD)). No snapshot needed."
    return 0
  fi
  git stash store -m "snap(${stamp}): ${label}" "$sha"
  echo "Saved snapshot: ${sha:0:8} (snap(${stamp}): ${label})"
  echo "Working tree untouched. Restore later with: git stash list  /  git checkout ${sha:0:8} -- <file>"
}

adiff() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not inside a git repo"; return 1; }
  local -a pager_cmd=(less -R)
  (( $+commands[delta] )) && pager_cmd=(delta)
  {
    git diff "$@"
    local f
    while IFS= read -r f; do
      [[ -z "$f" ]] && continue
      git diff --no-index -- /dev/null "$f" 2>/dev/null
    done < <(git ls-files --others --exclude-standard)
  } | "${pager_cmd[@]}"
}

astat() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not inside a git repo"; return 1; }
  git status -sb
  echo ""
  git diff --stat
  local untracked
  untracked=$(git ls-files --others --exclude-standard)
  if [[ -n "$untracked" ]]; then
    echo ""
    echo "Untracked files:"
    echo "$untracked" | sed 's/^/  + /'
  fi
}

clip-file() {
  if [[ $# -eq 0 ]]; then
    echo "Usage: clip-file <file1> [file2 ...]"
    return 1
  fi
  local out="" f ext
  for f in "$@"; do
    if [[ ! -f "$f" ]]; then
      echo "Skipping missing file: $f" >&2
      continue
    fi
    ext="${f##*.}"
    [[ "$ext" == "$f" ]] && ext=""
    out+="### \`${f}\`"$'\n'"\`\`\`${ext}"$'\n'"$(command cat "$f")"$'\n'"\`\`\`"$'\n\n'
  done
  printf '%s' "$out" | _clip_copy
  local lines bytes
  lines=$(printf '%s' "$out" | wc -l | tr -d ' ')
  bytes=$(printf '%s' "$out" | wc -c | tr -d ' ')
  echo "Copied $# file(s) to clipboard (${lines} lines, ~$(( bytes / 4 )) tokens)."
}

clip-diff() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not inside a git repo"; return 1; }
  local diff_out
  diff_out=$(git diff --no-color "$@")
  if [[ -z "$diff_out" ]]; then
    echo "No diff to copy."
    return 0
  fi
  printf '%s\n' "$diff_out" | _clip_copy
  local lines bytes
  lines=$(printf '%s\n' "$diff_out" | wc -l | tr -d ' ')
  bytes=$(printf '%s\n' "$diff_out" | wc -c | tr -d ' ')
  echo "Copied git diff to clipboard (${lines} lines, ~$(( bytes / 4 )) tokens)."
}

clip-tree() {
  local depth="${1:-3}"
  local tree_out
  if (( $+commands[eza] )); then
    tree_out=$(eza --tree --level="$depth" --git-ignore --icons=never --color=never)
  else
    tree_out=$(find . -maxdepth "$depth" -not -path '*/.*')
  fi
  printf '%s\n' "$tree_out" | _clip_copy
  echo "Copied directory tree (depth $depth, $(printf '%s\n' "$tree_out" | wc -l | tr -d ' ') lines) to clipboard."
}

# --- 4. Detachable tmux Session Helpers (Prefix: Ctrl+B) ----------------------
if (( $+commands[tmux] )); then
  t() {
    local name="${1:-${PWD:t}}"
    name="${name//./-}"
    tmux new-session -A -s "$name"
  }
  alias tl='tmux list-sessions 2>/dev/null || echo "No active tmux sessions"'
  ta() {
    local session
    session=$(tmux list-sessions -F '#{session_name}: #{session_windows}w (#{?session_attached,attached,detached})' 2>/dev/null | \
      fzf --height=40% --reverse --header='Attach to tmux session' | cut -d: -f1)
    [[ -n "$session" ]] && tmux attach-session -t "$session"
  }
fi
