# macOS Power-User & Agentic Cheat Sheet (Ghostty 1.4 + Zsh)

> **Printable PDF:** [`pdf/macOS-Ghostty-Zsh-CheatSheet.pdf`](./pdf/macOS-Ghostty-Zsh-CheatSheet.pdf)

## Quick Reference

| Area | Shortcut / Command | Behavior |
| :--- | :--- | :--- |
| **Ghostty** | ``Opt + ` `` | Global drop-down Quick Terminal (from any macOS app) |
| **Ghostty** | `Cmd + Shift + P` / `Cmd + Shift + ,` | Command Palette / live reload Ghostty config |
| **Ghostty** | `Cmd + D` / `Cmd + Shift + D` / `Cmd + Shift + Enter` | Split right / split down / zoom or unzoom active split |
| **Ghostty** | `Cmd + Opt + H/J/K/L` or `Arrows` | Navigate splits (Vim keys or Arrow keys) |
| **Ghostty** | `Cmd + Ctrl + Arrows` / `Cmd + Ctrl + =` | Resize active split (30px) / equalize all splits |
| **Ghostty** | `Cmd + F` / `Cmd + Shift + S` | Native scrollback search / open 100MB scrollback in `$EDITOR` |
| **Ghostty** | `Cmd + Up` / `Cmd + Down` / `Cmd + Shift + R` | Jump between shell prompts (OSC 133) / rename tab |
| **Ghostty** | `Shift + Enter` / `Ctrl + V` (in AI TUIs) | Insert newline / paste clipboard **image** into `agy`, `claude`, `codex` |
| **Key Table** | `Ctrl + A` then `\|` `-` `h/j/k/l` `z` `=` `x` | Tmux-style modal splits, focus, zoom, equalize, close (`Ctrl+A` ×2 = line start) |
| **Key Table** | `Ctrl + A` then `Shift + R` | Persistent Resize Mode (`h/j/k/l` or Arrows, `=`, `Esc` exit) |
| **Completion** | `Tab` / `<` `>` | `fzf-tab` fuzzy menu with live `eza`, `bat`, `delta`, and `ps` previews |
| **History** | `Ctrl + R` / `Up` `Down` | Atuin fuzzy SQLite history (tap again to cycle scope) / inline prefix search |
| **History** | Leading `<space>cmd` | Exclude secrets/tokens from Zsh & Atuin history |
| **Suggestions** | `Ctrl + Space` / `Right` / `Left Opt + Right` | Accept full inline suggestion / accept word-by-word |
| **Navigation** | `z <part>` / `zi` / `Left Opt + C` | `zoxide` smart jump / interactive jump / `fzf` fuzzy `cd` |
| **Search & Edit** | `Ctrl + T` / `ff` / `frg <q>` / `Ctrl + X Ctrl + E` | `fzf` file insert / fuzzy open / live `rg` → editor at line / edit cmd in Vim |
| **Git** | `fbr` / `flog` / `lg` / `gs` / `gd` | Fuzzy checkout / commit diff browser / `lazygit` / status / `delta` diffs |
| **Ops & Files** | `ls` `ll` `la` `lt` / `port [n]` / `killport <n>` / `fkill` | `eza` listings / listening TCP ports / kill port / fuzzy kill |
| **Ops & Files** | `Esc Esc` / `extract <file>` / `tldr <cmd>` | Prepend `sudo` / unpack archive / concise offline examples |
| **Agents** | `ag` / `cc` / `cx` / `oc` / `gmi` / `cpai` | Auto-titled launchers (`<agent> · <repo>/<branch>`) |
| **Worktrees** | `gwa <branch> [agent]` / `gwo` / `gwd` / `gwl` | Isolated parallel worktrees (+ `.env*` copy) / switch / remove / list |
| **Bridge** | `snap [msg]` / `adiff` / `astat` | Non-destructive checkpoint / full tracked+untracked `delta` diff / summary |
| **Clipboard** | `clip-file <f>` / `clip-diff` / `clip-tree [depth]` | Copy Markdown-fenced files, clean diff, or `.gitignore` tree via `pbcopy` |
| **tmux & gh** | `t [name]` / `tl` / `ta` / `Ctrl + B` prefix / `gh` | Persistent detachable sessions (OSC passthrough) + GitHub PR/CI CLI |
| **Maintenance** | `reload` / `zshbench` / `ghostty-config` / `zsh-config` | Restart Zsh / 5-run benchmark / edit Ghostty or Zsh config |
