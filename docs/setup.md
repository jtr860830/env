---
paths: ["justfile", "bootstrap.sh", "scripts/check-docs.py"]
---

## Bootstrap and Relinking

A new machine runs `./bootstrap.sh`: it installs Homebrew and `just` — exporting `XDG_CONFIG_HOME` first, so `~/.homebrew` is never created — and `exec`s `just setup`. Everything else lives in the `justfile`, which resolves paths from its own directory. Moving the repo was tested: 20 links dangled, `just relink` repointed them, nvim, fish and git kept working.

With the required `stow --no-folding` rule in `AGENTS.md`, every directory under `~` is real and only leaf files are links. `just link` restows (`stow -R`), so the link of a file deleted from `config/` goes at the next run and nothing can write through it into the repository. One limit: when a whole directory leaves a package, the links inside it stay and are removed by hand. `just link` also links the Rex CLI into `~/.local/bin` (`docs/rex.md`).

## System Files

`just etc` owns three files under `/etc`: `/etc/shells` gains `/opt/homebrew/bin/fish` (`chsh` refuses a shell not listed there); `/etc/pam.d/sudo_local` gets `pam_tid.so`, so Touch ID works for sudo (that one line is enough in Rex; inside tmux it would also need `pam-reattach`); `/etc/homebrew/brew.env` sets `HOMEBREW_CACHE`, `HOMEBREW_UPGRADE_GREEDY` and `HOMEBREW_XDG_CONFIG_HOME` (`docs/homebrew.md`). When Rex is installed it also compiles the `xterm-rex` terminfo entry into `/usr/local/share/terminfo` (`docs/rex.md`).

## Documents and Skills

**`AGENTS.md` is a map.** It holds what the repo is, the index, the rules for any change, and warnings whose trigger touches no documented path. Everything tied to one area is a document in `docs/`, a flat and harness-neutral directory that serves human readers as well as agents; the root is the git root. The index's "Open before touching" column is the only map from path to document, and is checked against each document's `paths` frontmatter. `scripts/check-docs.py` enforces the rules stated at the end of `AGENTS.md`; `just check-docs` runs it alone.

**Keep `paths` narrow.** A match means reading the whole document, so `docs/**` is in no document's `paths`, and a document that only one or two files need names those files.

**Document updates are asked for, not triggered.** An update belongs to a finished piece of work, which spans several commits or has none, so a diff is the wrong trigger. The owner asks, the model drafts from the conversation and the diffs, and the owner approves before it is written.

**The repo holds no agent-specific project files.** Guidance is `AGENTS.md`, `docs/` and `.agents/skills/`, the Agent Skills location. The accepted cost is that nothing loads a document automatically, so a model can miss one. Codex documents `.agents/skills/` as its own location; Claude Code reads only `.claude/skills/` (tested on 2.1.353), so it reaches the skills through the paths in `AGENTS.md`.
