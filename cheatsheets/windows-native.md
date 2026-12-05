# Windows Native Power-User & Agentic Cheat Sheet (Windows Terminal & Wintty + PowerShell 7)

> **Printable PDF:** [`pdf/Windows-Native-PowerShell-CheatSheet.pdf`](./pdf/Windows-Native-PowerShell-CheatSheet.pdf)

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
| **Completion** | `Tab` | `PSReadLine` interactive `MenuComplete` |
| **History** | `Ctrl + R` / `Up` `Down` / Leading `<space>` | `PSFzf` fuzzy history (lazy-loaded) / prefix search / exclude secrets |
| **Suggestions** | `Ctrl + Space` / `Right` / `Alt + Right` | Accept full `PSReadLine` inline prediction / accept word-by-word |
| **Navigation** | `z <part>` / `zi` / `Alt + C` | `zoxide` smart jump / interactive jump / `fzf` fuzzy `cd` (`eza` preview) |
| **Search & Edit** | `Ctrl + T` / `ff` / `frg <q>` / `bat` `catp` | `PSFzf` file insert / fuzzy open (`bat` preview) / live `rg` → editor at line |
| **Git** | `fbr` / `flog` / `lg` / `gs` / `gd` / `glog` | Fuzzy checkout / commit browser / `lazygit` / status / `delta` diffs / graph log |
| **Ops & Files** | `ll` `la` `lt` `lta` / `port [n]` / `killport <n>` / `fkill` | `eza` listings (preserves built-in `ls`/`cat`/`gc`/`gl`/`gm`) / TCP ports / fuzzy kill |
| **Ops & Files** | `mkcd <dir>` / `extract <file>` / `tldr <cmd>` / `top` | Create & enter dir / unpack zip or tar / `tlrc` examples / `btop` monitor |
| **Agents** | `ag` / `cc` / `cx` / `oc` / `gmi` / `cpai` | Auto-titled launchers (`<agent> · <repo>/<branch>` via WindowTitle + OSC 2) |
| **Worktrees** | `gwa <branch> [agent]` / `gwo` / `gwd` / `gwl` | Isolated parallel worktrees (+ `.env*` copy) / switch / remove / list |
| **Bridge** | `snap [msg]` / `adiff` / `astat` | Non-destructive checkpoint / full tracked+untracked `delta` diff / summary |
| **Clipboard** | `clip-file <f>` / `clip-diff` / `clip-tree [depth]` | Copy Markdown-fenced files, clean diff, or tree (`Set-Clipboard`) |
| **Maintenance** | `reload` / `pwshbench` / `pwsh-config` / `dev-config` | Reload `$PROFILE` / 5-run benchmark / edit profile or helpers |
