# Contributing (Human & Agent Stepwise Protocol)

Run this protocol **in strict order (Steps 1 → 6)** whenever auditing an OS, diagnosing issues, adding a native terminal or OS track (e.g., Linux native terminal, Windows PowerShell 7, macOS iTerm2/WezTerm/Terminal.app), or submitting fixes. Complete each step's **Done when** gate before starting the next step.

---

## Step 1: Probe Environment & Isolate Branch

Collect ground-truth host facts from live commands and check existing issues before touching files.

```bash
uname -a
echo "SHELL=$SHELL TERM=$TERM TERM_PROGRAM=${TERM_PROGRAM:-unknown} COLORTERM=${COLORTERM:-none}"
gh issue list --state open
```

Create a dedicated branch (or sibling worktree via `gwa`) off `main`:
* New OS/terminal track: `feat/<os>-<terminal>` (e.g. `feat/windows-native-pwsh`, `feat/linux-wezterm`)
* Bug fix or audit hardening: `fix/<os>-<area>`

**Done when:** Host OS, shell, terminal emulator, color capability, and relevant open issue numbers are recorded from live command output, and `git branch --show-current` is not `main`.

---

## Step 2: Run the Cross-OS Parity Audit (Find Real Issues)

Execute every applicable probe on the target OS and record **PASS / FAIL** with exact output. Do not assume a config works without running its probe.

### 2.1 Config Syntax & Schema Probes
```bash
# Ghostty (macOS / Linux)
command -v ghostty >/dev/null && ghostty +validate-config

# Apple Terminal.app plist (macOS)
[[ -f os/macos/apple-terminal/Catppuccin-Mocha.terminal ]] && plutil -lint os/macos/apple-terminal/Catppuccin-Mocha.terminal

# Windows Terminal JSON (Windows / WSL2)
python3 -m json.tool os/windows-wsl/windows-terminal/settings.json >/dev/null

# Zsh syntax check across all shell files
zsh -n shared/zsh/.zshrc shared/zsh/dev-poweruser.zsh shared/zsh/agentic-dev.zsh os/*/zsh/os.zsh

# tmux dry-run
command -v tmux >/dev/null && tmux -L audit -f ~/.config/tmux/tmux.conf new-session -d -s ok && tmux -L audit kill-server
```

### 2.2 Shell Startup & Agent Fast-Path Probe
```bash
# Agent subshell MUST stay <20ms with PAGER=cat GIT_PAGER=cat and zero stderr
/usr/bin/time env TERM=dumb zsh -i -c 'echo "PAGER=$PAGER GIT_PAGER=$GIT_PAGER"'

# Human shell MUST produce zero stderr lines and start <200ms warm
for i in 1 2 3; do /usr/bin/time zsh -i -c exit; done
```

### 2.3 Keybinding & Function Collision Probe
```bash
zsh -i -c '
  echo "TAB:     $(bindkey "^I")"
  echo "Ctrl+R:  $(bindkey "^R")"
  echo "Ctrl+T:  $(bindkey "^T")"
  echo "Alt+C:   $(bindkey "\ec")"
  echo "Up:      $(bindkey "^[[A")"
  echo "Esc Esc: $(bindkey "\e\e")"
  echo "Ctrl+Sp: $(bindkey "^ ")"
  for fn in ag cc cx oc gmi cpai gwa gwo gwd snap adiff astat clip-file clip-diff clip-tree port killport ff frg fbr flog fkill mkcd zshbench; do
    whence -w "$fn"
  done
'
```
Verify:
* `^I` is `fzf-tab-complete` (never `fzf-completion`).
* `^R` is `atuin-search` (or `fzf-history-widget` if Atuin is unavailable).
* Every listed name resolves to `function` with zero `defining function based on alias` errors.

### 2.4 Terminal Capabilities, Color & Clipboard Probe
* **Truecolor vs 256-color:** If the target terminal lacks 24-bit color (`Apple_Terminal`, older Linux terminals), verify autosuggestions (`fg=8`), `fzf`/`fzf-tab` (`--color=16`), and `bat`/`delta` render cleanly without broken colors.
* **Clipboard round-trip:** Run `printf 'dotfiles-ok' | _clip_copy && _clip_paste` (or PowerShell `Set-Clipboard` / `Get-Clipboard`) and confirm `dotfiles-ok` returns cleanly.
* **Pipe safety:** Confirm `ls | head -n 1` emits plain filenames (no raw ANSI/icon leakage) and `cat README.md | head -n 1` outputs plain text.
* **Font resolution:** Confirm JetBrainsMono Nerd Font resolves under the exact family name required by the OS font engine (`ghostty +list-fonts`, `fc-list`, or Windows font registry).

### 2.5 Installer Idempotency & Backup Probe
Run `./install.sh --skip-packages` twice in a row and verify:
* First run backs up any non-symlink existing files into `~/.dotfiles-backup/<timestamp>/`.
* Second run reports `[ok]` on every symlink with zero errors and no new backups.

**Done when:** Every applicable probe above has an observed PASS or FAIL result on the target OS/terminal.

---

## Step 3: Implement Fixes or Native Terminal Track

Place every file in its architectural home:

| Scope | Path | Rule |
| :--- | :--- | :--- |
| Cross-OS core | `shared/<tool>/` | OS-agnostic only; keep platform checks out of `shared/` |
| OS & native terminal | `os/<platform>/<terminal>/` | Platform keybinds, clipboard, package manager, native terminal theme/profile |
| Machine-local overrides | `~/.zshrc.local`, `~/.gitconfig.local` | Never commit to git |

### Native Terminal Parity Contract
When adding or fixing a native terminal (e.g., Apple Terminal.app, Windows Terminal, iTerm2, WezTerm, Kitty, Alacritty, GNOME Terminal, Konsole):
1. **Theme:** Catppuccin Mocha palette (exact hex values below) + `JetBrainsMono Nerd Font` (14pt macOS/Linux, 11pt Windows).
2. **Ergonomics:** Option/Alt acts as Meta/Alt for word navigation and `Alt+C`; bar cursor; subtle padding/line spacing; confirm-before-close when supported.
3. **AI CLI compatibility:** `Shift+Enter` inserts newline where configurable; document image-paste shortcut (`Ctrl+V` in AI TUIs).
4. **Alerts:** Silent audible bell + visual/badge/taskbar/desktop notification when background agents finish or request approval.
5. **Multiplexing:** If the terminal has native splits/tabs, bind Vim-like navigation (`H/J/K/L`) and zoom; if it lacks native vertical splits (like Apple Terminal.app), document `t` (`tmux`, `Ctrl+B` prefix) as the split path.
6. **Reproducibility:** Commit both the exported profile/config and any generator/install script (`install-<terminal>.sh`) with automatic preference backup.

**Done when:** All fixes or native terminal files satisfy the Parity Contract and `./install.sh --skip-packages` runs idempotently twice.

---

## Step 4: Sync Per-OS Cheat Sheets & Docs

1. Update `cheatsheets/<os>.md` so every shortcut, alias, and helper matches the implemented config verbatim.
2. Update `cheatsheets/templates/<os>.html` and regenerate PDFs when Chrome/Chromium is available:
   ```bash
   ./scripts/render-cheatsheets.sh
   ```
3. Visually inspect every page of any updated PDF to confirm zero text clipping, zero badge wrapping, and clean page footers.
4. Update `README.md` and `AGENT_HANDOFF.md` only when adding a new OS/terminal track, installer flag, or verification probe.

**Done when:** Markdown cheat sheets, HTML templates, and PDFs accurately reflect the current code with zero visual defects.

---

## Step 5: Final Verification & Hygiene Gate

Re-run all Step 2 probes for the modified OS/terminal, then run the secret and hardcoded-path scan:

```bash
grep -rnE "gho_|ghp_|sk-|AIza|AKIA|/Users/[A-Za-z0-9._-]+/|/home/[A-Za-z0-9._-]+/" . \
  --exclude-dir=.git --exclude="*.pdf"
```

**Done when:** Every Step 2 probe is green (`exit 0`, zero unexpected stderr) and the hygiene grep returns zero matches.

---

## Step 6: Deliver Issues or Pull Request

* **If reporting an issue found on another OS without fixing yet:** open an issue with `gh issue create` including: OS + terminal + version, exact repro command, actual output, and expected behavior.
* **If submitting fixes or a new terminal track:**
  1. Commit using conventional prefixes (`feat(<os>):`, `fix(<os>):`, `docs(cheatsheet):`).
  2. Push branch and open a PR via `gh pr create` linking `Closes #<issue>` and pasting the observed Step 5 verification results.

**Done when:** `git status` is clean and the GitHub Issue or PR URL is reported.

---

## Reference: Known Traps & Exact Palette

### Traps This Repo Already Solved (Do Not Regress)
* **`fzf --zsh` overwrites `Tab`:** `enable-fzf-tab` MUST run *after* `source <(fzf --zsh)` so `^I` stays bound to `fzf-tab-complete`.
* **OMZ & Shell Built-in Alias Collisions:** Never name functions `fgrep` (OMZ grep alias), `gm` (OMZ `git merge`), or on PowerShell collide with `ls`, `cat`, `gc`, `gl`, `gm`.
* **Ghostty vs `tmux` Prefix:** Ghostty modal Key Tables own `Ctrl+A`; `tmux` owns `Ctrl+B` with `allow-passthrough on` so agent OSC notifications pass through cleanly.
* **Exact Font Family Names Differ by OS & Renderer:** macOS CoreText registers `JetBrainsMono Nerd Font Mono` (PostScript: `JetBrainsMonoNFM-Regular`); Linux Fontconfig registers `JetBrainsMono Nerd Font` (for Ghostty) and `JetBrainsMono Nerd Font Mono` — **VTE/Pango terminals (Ptyxis, GNOME Terminal) MUST use `JetBrainsMono Nerd Font Mono`** or double-width Nerd Font glyphs stretch every ASCII character cell.
* **Ubuntu `/etc/zsh/zshrc` Global `compinit` & Linuxbrew `brew shellenv` Fork:** Ubuntu runs `compinit` in `/etc/zsh/zshrc` before `~/.zshrc`, blowing past the `<20ms` agent fast-path unless `~/.zshenv` sets `skip_global_compinit=1` (applies to both native Linux and WSL2 Ubuntu). Likewise, set Linuxbrew env vars statically in `os/{linux,windows-wsl}/zsh/os.zsh` instead of forking `brew shellenv` (which also crashes in WSL2 when Windows appends unquoted `/mnt/c/Program Files (x86)/...` to `$PATH`).
* **Ubuntu 22.04/24.04 `apt` `fzf < 0.48`:** Ubuntu's `apt` `fzf` (`0.44.1` on 24.04) lacks `fzf --zsh`; keep the `/usr/share/doc/fzf/examples/` fallback in `shared/zsh/.zshrc` and install modern `fzf` via Linuxbrew when available.
* **Wintty (`libghostty` for Windows) Specifics:** Config lives at `%APPDATA%\wintty\config.wintty`. `libghostty` evaluates `config-file` includes *after* the declaring file, so Windows overrides live in `config.windows` included *after* `config.common`. Wintty's WinUI apprt reserves `Ctrl+Shift+D` (Reopen Tab), `Ctrl+Shift+E` (Tab Overview), `Ctrl+Shift+,` (Toggle Vertical Tabs), and `Ctrl+Shift+F` (Search), and defaults `Ctrl+T` to `new_tab` (explicitly unbound via `keybind = ctrl+t=unbind` so `fzf`/`PSFzf` keeps `Ctrl+T`).
* **Windows Terminal AI TUI Image Paste:** Unbind `ctrl+v` (`"id": null`) and bind paste to `ctrl+shift+v` so AI TUIs (`agy`, `claude`, `codex`) receive `Ctrl+V` to attach clipboard images.
* **256-Color Terminals:** `TERM_PROGRAM=Apple_Terminal` has no 24-bit truecolor; keep the `fg=8` and `--color=16` fallback intact.
* **AI TUI Image Paste:** Terminal `Cmd+V` on macOS is text-only; AI CLIs (`agy`, `claude`, `codex`) attach clipboard images via `Ctrl+V`.

### Canonical Catppuccin Mocha Palette
| Role | Hex | Role | Hex |
| :--- | :--- | :--- | :--- |
| Base (BG) | `#1e1e2e` | Text (FG) | `#cdd6f4` |
| Mantle / Crust | `#181825` / `#11111b` | Subtext0 / 1 | `#a6adc8` / `#bac2de` |
| Surface0 / 1 / 2 | `#313244` / `#45475a` / `#585b70` | Overlay0 | `#6c7086` |
| Rosewater (Cursor) | `#f5e0dc` | Red | `#f38ba8` |
| Peach | `#fab387` | Yellow | `#f9e2af` |
| Green | `#a6e3a1` | Teal | `#94e2d5` |
| Sky / Blue | `#89dceb` / `#89b4fa` | Lavender / Mauve / Pink | `#b4befe` / `#cba6f7` / `#f5c2e7` |
