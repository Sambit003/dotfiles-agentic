# Windows (WSL2) Power-User & Agentic Cheat Sheet (Windows Terminal & Wintty + Zsh)

> **Printable PDF:** [`pdf/Windows-WSL-Zsh-CheatSheet.pdf`](./pdf/Windows-WSL-Zsh-CheatSheet.pdf)

## Quick Reference

| Area | Shortcut / Command | Behavior |
| :--- | :--- | :--- |
| **Win Terminal** | ``Win + ` `` | Global Quake Mode drop-down terminal (from any Windows app) |
| **Win Terminal** | `Ctrl + Shift + P` / `Ctrl + ,` | Command Palette / open Windows Terminal `settings.json` |
| **Win Terminal** | `Ctrl + Shift + D` / `Ctrl + Shift + E` / `Ctrl + Shift + Enter` | Split right / split down / zoom or unzoom active pane |
| **Win Terminal** | `Ctrl + Alt + H/J/K/L` / `Ctrl + Alt + Arrows` | Navigate panes (Vim keys) / resize active pane |
| **Win Terminal** | `Ctrl + Shift + Left/Right` / `Ctrl + Shift + F` / `Ctrl + Shift + R` | Switch tabs / search scrollback / rename active tab |
| **Win Terminal** | `Ctrl + Shift + C/V` / `Ctrl + V` (AI TUIs) | Copy & paste text (`Ctrl+V` unbound so AI TUIs paste clipboard **images**) |
| **Wintty** | ``Ctrl + ` `` / `Ctrl + Shift + P` | Global Quick Terminal (coexists with WT ``Win + ` ``) / Command Palette |
| **Wintty** | `Alt + Shift + =` / `Alt + Shift + -` / `Ctrl + Shift + Enter` | Split right / split down / zoom split (`Ctrl+Shift+D/E` are Wintty Reopen/Overview) |
| **Wintty** | `Ctrl + A` then `\|` `-` `h/j/k/l` `z` `=` `x` `r` | Ghostty modal Key Table (splits, nav, zoom, equalize, close, reload config) |
| **Wintty** | `Ctrl + A` then `Shift + R` → `h/j/k/l` or `Arrows` | Persistent Resize Mode (`=` equalize, `Esc`/`Enter` exit) |
| **Wintty** | `Ctrl + Shift + ,` / `Ctrl + Shift + E` / `Ctrl + Shift + ?` | Toggle Vertical Tabs / Tab Grid Overview / built-in shortcuts sheet |
| **Both Terms** | `Shift + Enter` / `Ctrl + V` (in AI TUIs) | Insert newline / paste clipboard **image** into `agy`, `claude`, `codex` |
| **Completion** | `Tab` / `<` `>` | `fzf-tab` fuzzy menu with live `eza`, `bat`, `delta`, and `ps` previews |
| **History** | `Ctrl + R` / `Up` `Down` / Leading `<space>` | Atuin SQLite fuzzy history / prefix search / exclude secrets |
| **Suggestions** | `Ctrl + Space` / `Right` / `Alt + Right` | Accept full inline suggestion / accept word-by-word |
| **Navigation** | `z <part>` / `zi` / `Alt + C` | `zoxide` smart jump / interactive jump / `fzf` fuzzy `cd` |
| **Search & Edit** | `Ctrl + T` / `ff` / `frg <q>` / `Ctrl + X Ctrl + E` | `fzf` file insert / fuzzy open / live `rg` → editor at line / edit cmd in Vim |
| **Git** | `fbr` / `flog` / `lg` / `gs` / `gd` | Fuzzy checkout / commit diff browser / `lazygit` / status / `delta` diffs |
| **Ops & Files** | `ls` `ll` `la` `lt` / `port [n]` / `killport <n>` / `fkill` | `eza` listings / `ss` TCP ports / kill port / fuzzy kill |
| **Ops & Files** | `open <path>` / `Esc Esc` / `extract <file>` / `tldr <cmd>` | Open in Windows Explorer (`wslview`) / `sudo` / unpack / `tldr` |
| **Agents** | `ag` / `cc` / `cx` / `oc` / `gmi` / `cpai` | Auto-titled launchers (`<agent> · <repo>/<branch>`) |
| **Worktrees** | `gwa <branch> [agent]` / `gwo` / `gwd` / `gwl` | Isolated parallel worktrees (+ `.env*` copy) / switch / remove / list |
| **Bridge** | `snap [msg]` / `adiff` / `astat` | Non-destructive checkpoint / full tracked+untracked `delta` diff / summary |
| **Clipboard** | `clip-file <f>` / `clip-diff` / `clip-tree [depth]` | Copy Markdown-fenced files, clean diff, or tree to Windows (`clip.exe`) |
| **tmux & gh** | `t [name]` / `tl` / `ta` / `Ctrl + B` prefix / `gh` | Persistent detachable sessions (`clip.exe` copy-mode) + GitHub PR/CI CLI |
| **Maintenance** | `reload` / `zshbench` / `zsh-config` / `dev-config` | Restart Zsh / 5-run benchmark / edit Zsh or dev helpers |
