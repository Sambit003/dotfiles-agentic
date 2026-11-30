# Linux Power-User & Agentic Cheat Sheet (Ghostty 1.4, Ptyxis, GNOME Terminal + Zsh)

> **Printable PDF:** [`pdf/Linux-Ghostty-Zsh-CheatSheet.pdf`](./pdf/Linux-Ghostty-Zsh-CheatSheet.pdf)

## Quick Reference

| Area | Shortcut / Command | Behavior |
| :--- | :--- | :--- |
| **Ghostty** | `Ctrl + Shift + P` / `Ctrl + Shift + ,` | Command Palette / live reload Ghostty config |
| **Ghostty** | `Ctrl + Shift + C` / `Ctrl + Shift + V` | Copy / paste text in Ghostty (Wayland & X11) |
| **Ghostty** | `Ctrl + Shift + D` / `Ctrl + Shift + E` / `Ctrl + Shift + Enter` | Split right / split down / zoom or unzoom active split |
| **Ghostty** | `Ctrl + Alt + H/J/K/L` | Navigate splits (Vim keys) |
| **Ghostty** | `Ctrl + Alt + Arrows` | Resize active split (30px step) |
| **Ghostty** | `Ctrl + Shift + F` / `Ctrl + Shift + S` | Native scrollback search / open 100MB scrollback in `$EDITOR` |
| **Ghostty** | `Ctrl + Shift + Up` / `Down` / `Left` / `Right` | Jump between prompts (OSC 133) / switch tabs |
| **Ghostty** | `Ctrl + Shift + R` / `Shift + Enter` / `Ctrl + V` (AI TUIs) | Rename tab / insert newline / paste clipboard **image** in `agy`, `claude`, `codex` |
| **Native Terms** | Ptyxis & GNOME Terminal (`Catppuccin Mocha` + `t` tmux) | Catppuccin Mocha + `JetBrainsMono Nerd Font Mono 14`, silent bell, visual alert; use `t` (`tmux`, `Ctrl+B`) for splits |
| **Key Table** | `Ctrl + A` then `\|` `-` `h/j/k/l` `z` `=` `x` | Tmux-style modal splits, focus, zoom, equalize, close (`Ctrl+A` ×2 = line start) |
| **Key Table** | `Ctrl + A` then `Shift + R` | Persistent Resize Mode (`h/j/k/l` or Arrows, `=`, `Esc` exit) |
| **Completion** | `Tab` / `<` `>` | `fzf-tab` fuzzy menu with live `eza`, `bat`, `delta`, and `ps` previews |
| **History** | `Ctrl + R` / `Up` `Down` / Leading `<space>` | Atuin SQLite fuzzy history / prefix search / exclude secrets |
| **Suggestions** | `Ctrl + Space` / `Right` / `Alt + Right` | Accept full inline suggestion / accept word-by-word |
| **Navigation** | `z <part>` / `zi` / `Alt + C` | `zoxide` smart jump / interactive jump / `fzf` fuzzy `cd` |
| **Search & Edit** | `Ctrl + T` / `ff` / `frg <q>` / `Ctrl + X Ctrl + E` | `fzf` file insert / fuzzy open / live `rg` → editor at line / edit cmd in Vim |
| **Git** | `fbr` / `flog` / `lg` / `gs` / `gd` | Fuzzy checkout / commit diff browser / `lazygit` / status / `delta` diffs |
| **Ops & Files** | `ls` `ll` `la` `lt` / `port [n]` / `killport <n>` / `fkill` | `eza` listings / `ss` TCP ports / `fuser` kill port / fuzzy kill |
| **Ops & Files** | `Esc Esc` / `extract <file>` / `tldr <cmd>` | Prepend `sudo` / unpack archive / concise offline examples |
| **Agents** | `ag` / `cc` / `cx` / `oc` / `gmi` / `cpai` | Auto-titled launchers (`<agent> · <repo>/<branch>`) |
| **Worktrees** | `gwa <branch> [agent]` / `gwo` / `gwd` / `gwl` | Isolated parallel worktrees (+ `.env*` copy) / switch / remove / list |
| **Bridge** | `snap [msg]` / `adiff` / `astat` | Non-destructive checkpoint / full tracked+untracked `delta` diff / summary |
| **Clipboard** | `clip-file <f>` / `clip-diff` / `clip-tree [depth]` | Copy Markdown-fenced files, clean diff, or tree via `wl-copy`/`xclip` |
| **tmux & gh** | `t [name]` / `tl` / `ta` / `Ctrl + B` prefix / `gh` | Persistent detachable sessions (OSC passthrough) + GitHub PR/CI CLI |
| **Maintenance** | `reload` / `zshbench` / `ghostty-config` / `zsh-config` | Restart Zsh / 5-run benchmark / edit Ghostty or Zsh config |
