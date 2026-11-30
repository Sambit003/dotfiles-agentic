# AGENTS.md

Cross-OS (`macos`, `linux`, `windows-wsl`, future `windows-native`) Catppuccin Mocha terminal & Zsh dotfiles built for **Human + Agent** workflows.

## Hard Invariants
- Keep OS-agnostic config in `shared/` and all OS/terminal-specific files in `os/<platform>/`.
- Keep machine-local paths and Git identity out of the repo (`~/.zshrc.local`, `~/.gitconfig.local`).
- Back up existing user files to `~/.dotfiles-backup/<timestamp>/` before overwriting.
- Keep `shared/zsh/.zshrc` agent fast path (`TERM=dumb` / agent subshells) under 20ms with `PAGER=cat` and `GIT_PAGER=cat`.

## Context Pointers
- **Installing or setting up a machine from scratch:** read [`AGENT_HANDOFF.md`](./AGENT_HANDOFF.md).
- **Auditing an OS/terminal, finding & fixing bugs, adding a native terminal or OS track, or opening issues/PRs:** read and follow [`CONTRIBUTING.md`](./CONTRIBUTING.md) strictly stepwise.
- **Checking OS keybindings or updating cheat sheets:** read `cheatsheets/<os>.md` and `cheatsheets/templates/<os>.html`.
