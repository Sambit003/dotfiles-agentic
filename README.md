# dotfiles-agentic

A cross-OS, Catppuccin Mocha **Human + Agent** developer terminal baseline for **macOS**, **Linux**, **Windows (WSL2)**, and **Windows Native (PowerShell 7)** — featuring **Ghostty 1.4+** (macOS/Linux), **Wintty** (`libghostty` for Windows) & **Windows Terminal**, **Zsh + Oh My Zsh + Powerlevel10k** / **PowerShell 7 + Oh My Posh**, **`fzf-tab` / `PSFzf`** live previews, **Atuin** local SQLite history, **`<10ms` agent-shell fast path**, parallel **Git Worktree** workflows, and **per-OS styled PDF cheat sheets**.

---

## Quick Start

```bash
git clone git@github.com:Sambit003/dotfiles-agentic.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

> **Using an AI coding agent (`agy`, `claude`, `codex`, `opencode`, `gemini`, `copilot`)?**
> * **Set up a machine:** point your agent to [`AGENT_HANDOFF.md`](./AGENT_HANDOFF.md).
> * **Audit an OS, fix issues, or add a native terminal:** point your agent to [`CONTRIBUTING.md`](./CONTRIBUTING.md) (also routed automatically via [`AGENTS.md`](./AGENTS.md)).

---

## OS Matrix & Cheat Sheets

| Platform | Terminal | Config Folder | Cheat Sheet (Markdown) | Cheat Sheet (PDF) |
| :--- | :--- | :--- | :--- | :--- |
| **macOS** *(Apple Silicon & Intel)* | Ghostty 1.4+ & Apple Terminal.app | [`os/macos/`](./os/macos) | [`cheatsheets/macos.md`](./cheatsheets/macos.md) | [`macOS-Ghostty-Zsh-CheatSheet.pdf`](./cheatsheets/pdf/macOS-Ghostty-Zsh-CheatSheet.pdf) |
| **Linux** *(Ubuntu/Debian/Fedora/Arch)* | Ghostty 1.4+, Ptyxis & GNOME Terminal | [`os/linux/`](./os/linux) | [`cheatsheets/linux.md`](./cheatsheets/linux.md) | [`Linux-Ghostty-Zsh-CheatSheet.pdf`](./cheatsheets/pdf/Linux-Ghostty-Zsh-CheatSheet.pdf) |
| **Windows (WSL2)** | Windows Terminal & Wintty (`libghostty`) | [`os/windows-wsl/`](./os/windows-wsl) | [`cheatsheets/windows-wsl.md`](./cheatsheets/windows-wsl.md) | [`Windows-WSL-Zsh-CheatSheet.pdf`](./cheatsheets/pdf/Windows-WSL-Zsh-CheatSheet.pdf) |
| **Windows Native** *(PowerShell 7)* | Windows Terminal & Wintty (`libghostty`) | [`os/windows-native/`](./os/windows-native) | [`cheatsheets/windows-native.md`](./cheatsheets/windows-native.md) | [`Windows-Native-PowerShell-CheatSheet.pdf`](./cheatsheets/pdf/Windows-Native-PowerShell-CheatSheet.pdf) |

---

## Architecture

Shared cross-platform configs live in [`shared/`](./shared), while every OS-specific override (keyboard modifiers, clipboard commands, package installers, credential helpers, and terminal configs) lives cleanly in [`os/<platform>/`](./os):

* **Ghostty 1.4+ (`shared/ghostty/config.common` + OS overrides):** Catppuccin Mocha, `JetBrainsMono Nerd Font Mono`, 100MB compressed scrollback, `bell-features = system,attention,title`, unfocused command-finish notifications (`>10s`), `window-subtitle = working-directory`, `Shift+Enter` newline for AI CLIs, and native tmux-style **`Ctrl+A` Key Tables + `Shift+R` Resize Mode**.
* **Zsh + `<10ms` Agent Fast Path (`shared/zsh/.zshrc`):** Loads toolchains silently first; returns early in `<10ms` with `PAGER=cat GIT_PAGER=cat NO_COLOR=1` when `TERM=dumb` or an AI coding agent spawns a subshell. Human shells load Oh My Zsh, Powerlevel10k, `zsh-completions`, `fzf-tab` (with `eza`, `bat`, `delta`, and `ps` live previews), Atuin (`Ctrl+R`), `zoxide`, and `direnv`.
* **Human + Agent Workflows (`shared/zsh/agentic-dev.zsh`):**
  * Auto-titled launchers (`ag`, `cc`, `cx`, `oc`, `gmi`, `cpai`) that set the tab title to `<agent> · <repo>/<branch>`.
  * Parallel Git Worktrees (`gwa <branch> [agent]`, `gwo`, `gwd`, `gwl`) with automatic `.env*` copying.
  * Safety & context bridge: `snap` (non-destructive checkpoint), `adiff` (tracked + untracked via `delta`), `astat`, `clip-file`, `clip-diff`, `clip-tree`.
  * Detachable `tmux` (`Ctrl+B` prefix so it never collides with Ghostty's `Ctrl+A`, plus `allow-passthrough on` for agent OSC alerts) and `gh` CLI.
* **Personal/Local Overrides (never committed):** Put machine-only shell tweaks in `~/.zshrc.local` and Git identity (`user.name`, `user.email`) in `~/.gitconfig.local`.

---

## Regenerating Cheat Sheet PDFs

```bash
./scripts/render-cheatsheets.sh
```
