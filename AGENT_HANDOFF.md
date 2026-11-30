# Agent Handoff & Autonomous Setup Runbook

> **Audience:** AI coding agents (`agy`, `claude`, `codex`, `opencode`, `gemini`, `copilot`) and teammates replicating this **Human + Agent** terminal environment on **macOS**, **Linux**, or **Windows (WSL2)**.

---

## 1. Non-Negotiable Safety Rules for Agents
1. **Never delete existing user configs without backing them up** — `./install.sh` automatically snapshots overwritten files to `~/.dotfiles-backup/<timestamp>/`.
2. **Never commit personal secrets or Git identities** — store machine-specific env vars in `~/.zshrc.local` and Git `user.name`/`user.email` in `~/.gitconfig.local`.
3. **Verify every step before reporting success** — run the verification commands in Section 4.

---

## 2. One-Shot Setup by Platform

### Clone the Repository
```bash
git clone https://github.com/Sambit003/dotfiles-agentic.git ~/dotfiles
cd ~/dotfiles
```

### Run the OS-Aware Installer
`./install.sh` detects `macos`, `linux`, or `windows-wsl` automatically and delegates to `os/<platform>/install.sh`:

```bash
# Full install (packages + Oh My Zsh plugins + symlinks)
./install.sh

# Configs & symlinks only (skip package installation)
./install.sh --skip-packages
```

### Platform-Specific Post-Steps

#### macOS (Apple Silicon & Intel)
1. **Restart Ghostty completely** (`Cmd + Q`, then reopen) so macOS loads `JetBrainsMono Nerd Font Mono`, blur/opacity, and the global ``Opt + ` `` Quick Terminal shortcut.
2. Enable **System Settings → Notifications → Ghostty** so background agent alerts appear.
3. Remind the user: inside Ghostty AI TUIs (`agy`, `claude`, `codex`), paste **images** with **`Ctrl + V`** (since `Cmd + V` is text-only paste in macOS terminals).

#### Linux (Ubuntu/Debian, Fedora, Arch)
1. Ensure **JetBrainsMono Nerd Font** is installed (`fc-list | grep -i jetbrains`).
2. Ensure modern Rust/Go CLIs not in older apt repos (`atuin`, `eza`, `zoxide`, `git-delta`, `lazygit`, `tlrc`, `gh`, `ghostty`) are installed via distro packages, cargo, or Linuxbrew.
3. Make Zsh default if needed: `chsh -s "$(which zsh)"`.

#### Windows (WSL2 + Windows Terminal)
1. Run `./install.sh` **inside WSL2**.
2. On the **Windows host (PowerShell)**:
   ```powershell
   winget install DEVCOM.JetBrainsMonoNerdFont
   ```
3. Merge or copy `os/windows-wsl/windows-terminal/settings.json` into:
   `%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json`

---

## 3. Configure Personal Git Identity & GitHub CLI

```bash
git config --file ~/.gitconfig.local user.name "Your Name"
git config --file ~/.gitconfig.local user.email "you@example.com"

# Optional: authenticate gh CLI so agents can create PRs & inspect failing CI logs
gh auth login
```

---

## 4. Mandatory Verification Suite

Run these checks after installation and confirm **zero errors**:

```bash
# 1. Ghostty config validation (macOS / Linux)
command -v ghostty >/dev/null && ghostty +validate-config && echo "GHOSTTY_OK"

# 2. Agent-shell fast path (<20ms, zero prompt noise, PAGER=cat)
/usr/bin/time env TERM=dumb zsh -i -c 'echo "PAGER=$PAGER GIT_PAGER=$GIT_PAGER"'

# 3. Human interactive shell (0 errors, fzf-tab on Tab, Atuin on Ctrl+R)
env TERM=xterm-ghostty zsh -i -c '
  echo "TAB:    $(bindkey "^I")"
  echo "Ctrl+R: $(bindkey "^R")"
  echo "Ctrl+T: $(bindkey "^T")"
  echo "Funcs:  $(type ag cc cx oc gmi cpai gwa gwo gwd snap adiff astat clip-file clip-diff clip-tree | grep -c "shell function")/15"
'

# 4. tmux syntax validation
command -v tmux >/dev/null && tmux -L verify-dotfiles -f ~/.config/tmux/tmux.conf new-session -d -s ok && tmux -L verify-dotfiles kill-server && echo "TMUX_OK"
```

Expected results:
* `TAB:` → `"^I" fzf-tab-complete` *(never `fzf-completion` — `enable-fzf-tab` runs after `fzf --zsh`)*
* `Ctrl+R:` → `"^R" atuin-search`
* `TERM=dumb` startup: `~0.01s` with `PAGER=cat GIT_PAGER=cat`

---

## 5. Key Cheat Sheets to Share With the User
* **macOS:** [`cheatsheets/macos.md`](./cheatsheets/macos.md) · [`cheatsheets/pdf/macOS-Ghostty-Zsh-CheatSheet.pdf`](./cheatsheets/pdf/macOS-Ghostty-Zsh-CheatSheet.pdf)
* **Linux:** [`cheatsheets/linux.md`](./cheatsheets/linux.md) · [`cheatsheets/pdf/Linux-Ghostty-Zsh-CheatSheet.pdf`](./cheatsheets/pdf/Linux-Ghostty-Zsh-CheatSheet.pdf)
* **Windows (WSL2):** [`cheatsheets/windows-wsl.md`](./cheatsheets/windows-wsl.md) · [`cheatsheets/pdf/Windows-WSL-Zsh-CheatSheet.pdf`](./cheatsheets/pdf/Windows-WSL-Zsh-CheatSheet.pdf)
