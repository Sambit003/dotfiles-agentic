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
1. **Native terminals auto-configured:** `./install.sh` automatically installs and activates the Catppuccin Mocha profile (`JetBrainsMono Nerd Font Mono 14`, silent audible bell, visual bell, confirm-before-close) for **GNOME Ptyxis** (Ubuntu 25.10+/26.04, Fedora 41+) and **GNOME Terminal** when detected. Open a new window/tab to see the profile.
2. **Fonts & Ghostty snap:** Ensure **JetBrainsMono Nerd Font** is installed (`fc-list | grep -i jetbrains` and `ghostty +list-fonts | grep -i jetbrains`). If Ghostty is installed via Snap alongside Linuxbrew Fontconfig, clear stale `~/.cache/fontconfig/*` and run `ghostty +list-fonts` once if newly installed fonts do not appear.
3. **Modern CLIs:** `./install.sh` installs distro packages (`apt`/`dnf`/`pacman`) and fills in modern Rust/Go CLIs (`atuin`, `eza`, `zoxide`, `git-delta`, `lazygit`, `tlrc`, `tmux`, `bat`, `fd`, `rg`, `btop`, `direnv`) via Linuxbrew when present.
4. Make Zsh default if needed: `chsh -s "$(command -v zsh)"`.

#### Windows (WSL2 + Windows Terminal / Wintty)
1. Run `./install.sh` **inside WSL2**.
2. On the **Windows host (PowerShell)**:
   ```powershell
   winget install --id DEVCOM.JetBrainsMonoNerdFont --exact
   pwsh -File .\os\windows-wsl\windows-terminal\install-windows-terminal.ps1
   # Optional: if using Wintty (libghostty for Windows)
   pwsh -File .\os\windows-wsl\wintty\install-wintty.ps1
   ```

#### Windows Native (PowerShell 7 + Windows Terminal / Wintty)
1. Clone the repository and run the idempotent PowerShell installer:
   ```powershell
   git clone https://github.com/Sambit003/dotfiles-agentic.git ~\dotfiles-agentic
   cd ~\dotfiles-agentic
   .\os\windows-native\install.ps1
   # Configs only (skip winget package installs):
   .\os\windows-native\install.ps1 -SkipPackages
   # Optional alternate theme or single terminal:
   .\os\windows-native\install.ps1 -SkipPackages -Theme tokyo-night -Terminal all
   ```
2. Set your personal Git identity in `~/.gitconfig.local` and restart Windows Terminal / Wintty (or run `reload`).
3. **Wintty installation note:** Prebuilt signed installers are available to GitHub Sponsors at [wintty.io/download](https://wintty.io/download/), or Wintty can be built free (MIT) from [deblasis/wintty](https://github.com/deblasis/wintty) using Zig 0.17+, `just`, `.NET 10 SDK`, and `dxc`. Always build `ghostty.dll` in **`ReleaseFast`** mode — Debug builds enable the D3D12 debug layer and lag heavily in altscreen TUIs (`agy`, `claude`, `codex`):
   ```powershell
   # With MSVC/Windows SDK:
   just build-win-release
   # Without MSVC (using Zig's bundled mingw libc; -Dstrip=false preserves SEH unwind tables):
   zig build -Dapp-runtime=none -Doptimize=ReleaseFast -Dstrip=false -Dcpu=baseline -Dtarget=x86_64-windows-gnu
   dotnet build windows/Ghostty.sln /p:Platform=x64 /p:Configuration=Release /p:RestoreLockedMode=true
   ```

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
* **Windows Native (PowerShell 7):** [`cheatsheets/windows-native.md`](./cheatsheets/windows-native.md) · [`cheatsheets/pdf/Windows-Native-PowerShell-CheatSheet.pdf`](./cheatsheets/pdf/Windows-Native-PowerShell-CheatSheet.pdf)
