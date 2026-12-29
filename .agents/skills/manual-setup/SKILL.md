---
name: manual-setup
description: Steps `just setup` cannot perform on this Mac and the local settings that are deliberately set — macOS settings, OmniWM permissions and Start at Login, Rex, Claude Code's and Codex's local settings and what is installed in Claude Code, Alfred, Bartender. Load when setting up a machine or before changing any of those tools' settings.
---

# Manual Setup

Steps `just setup` cannot perform: local UI state, app preferences and licences. The settings files of Claude Code and Codex stay local because the tools write them.

## macOS

Dock, Finder, key repeat, screenshots, hostname and DNS are not managed. They persist on this machine; a new one sets them by hand.

Set Search as the default web browser (System Settings → Desktop & Dock → Default web browser); OmniWM sends its first window to workspace 2 (`docs/omniwm.md`).

## OmniWM

Permissions (Accessibility, Input Monitoring, Screen Recording) and Start at Login, see `docs/omniwm.md`. Turn off macOS's three- and four-finger swipes (System Settings → Trackpad → More Gestures), which OmniWM's gestures replace.

## Rex

`just install` installs it from the `rex-app` cask; open it once. Then `just link` for the `rex` command, `just etc` for its terminfo entry, and, after switching on Remote Control in Rex's settings under Rex Server, `just rex` for the themes, font, line height and Option key. Delete any theme left over from an earlier setup in Rex's settings; no action does it. Run `rex skill setup --agent claude` for Claude Code's Rex skill and SessionStart hook; terminal-browser links its own skill there on first run (`docs/env.md`). Do not run `rex terminfo setup`, or `rex skill setup` for any other agent (`docs/rex.md`).

## Claude Code

`CLAUDE_CONFIG_DIR=~/.config/claude` is set in `conf.d/env.fish`. No user-scope `CLAUDE.md` is stowed: nothing is wanted in every session. `#` or `/memory` at user scope would create a local `~/.config/claude/CLAUDE.md`, outside the repo.

Everything else is left at Claude Code's defaults; tuning it to save tokens cost more attention than it saved. Hand-set values in `~/.config/claude/settings.json`:

- `pluginConfigs["cc-plugin-agents-md@builtin"].options.instructionFiles = "claude-md-and-agents-md"`. Claude Code's default loads a project's `AGENTS.md` only when there is no `CLAUDE.md`, and `/init`, `/revise-claude-md` and the `#` shortcut all write `CLAUDE.md` by name. With this value a stray `CLAUDE.md` loads beside `AGENTS.md` instead of replacing it. It is an option of the built-in plugin, not a top-level key.
- `attribution` as `{"commit": "", "pr": "", "sessionUrl": false}`: no Co-Authored-By trailer, PR footer or session link.
- `permissions.defaultMode: "auto"`: every session starts in auto mode. No `autoMode` section: `/auto-mode-setup` writes a frozen `environment` naming this repo as trusted, which at user scope applies to every project; `claude auto-mode reset -y` removes it.
- `switchModelsOnFlag: true`: when safeguards flag a message the session continues on another model instead of pausing; they flag ordinary system work as cyber.
- `theme: "auto"` (the `theme` skill).
- `promptSuggestionEnabled: false`: the suggested next prompt often gives away the answer while learning something through the conversation, before the owner has worked it out.
- `remoteControlAtStartup: false`: Remote Control is not started with each session; the owner reaches sessions from other devices through Rex instead (`docs/rex.md`). `/remote-control` still turns it on for a single session.
- `advisorModel` set to Fable by `/advisor`: the main session consults a stronger model before substantive work and before declaring done. Each call re-reads the whole transcript uncached at the advisor's rates. `/advisor` in a terminal writes the user setting, so it stays on in every session until `/advisor off`; `--advisor` applies to one launch only.
- `syncClaudeAiSkills: false`, `syncClaudeAiPlugins: false` and `disableClaudeAiConnectors: true`: the owner switches between claude.ai accounts, and each account would bring its own skills, plugins and connectors, so what a session has would depend on which account is logged in, and connectors reach that account's private data. The skills, plugins and MCP servers this machine uses are installed locally and listed below.
- `env.CLAUDE_CODE_EXPERIMENTAL_CODE_MODE = "1"`: Code Mode, in which the model writes JavaScript that makes several tool calls in one `REPL` step. A session started with it resumes only with it on.
- The SessionStart hook written by `rex skill setup --agent claude` (Rex, above).

Auto memory is left at its default, in `~/.config/claude/projects/<cwd>/memory/`, outside the repo.

Installed at user scope, recorded so a new machine can be brought to the same state; add or remove freely and update this list:

- Plugins: `codex@openai-codex` (Codex from Claude Code; needs the Codex CLI below), `mattpocock-skills@claude-plugins-official`, `pstack@cursor-plugins`, `hackmd@anthropic-plugin-directory` (brings the HackMD MCP server; `/mcp` to sign in). Built-in plugins are left at their defaults, except `cc-plugin-you-should-know@builtin`, off by default and turned on: a side agent that watches longer tasks and surfaces what might be missed above the prompt; it adds nothing to the context and runs in the background on the subscription.
- Marketplaces beyond the official one: `openai-codex` (openai/codex-plugin-cc), `cursor-plugins` (cursor/plugins), `claude-community` (anthropics/claude-plugins-community) and `cloudflare` (cloudflare/skills), the last two registered only to browse.
- MCP servers: `ixlabs`, added with `claude mcp add --transport http -s user ixlabs https://labs.iximiuz.com/mcp`; `vmpal`, added with `claude mcp add -s user vmpal -- /Applications/VMPal.app/Contents/Helpers/VMPalMachine.app/Contents/MacOS/VMPalMachine --mcp-library`, not from the VMPal app, which writes to `~/.claude.json`, where `CLAUDE_CONFIG_DIR` keeps Claude Code from looking.
- Skills in `~/.config/claude/skills/`: `rex` from `rex skill setup --agent claude`, and `terminal-browser`, a link its own setup makes (`docs/env.md`).

## Codex

`CODEX_HOME=~/.config/codex` is set in `conf.d/env.fish`, and **Codex refuses to create it**, so `config/codex/.config/codex/.keep` exists for `just link` to create the directory. `~/.config/codex/config.toml` is written by the tool and stays local, with nothing set in it by hand. Codex is not used directly: it is installed so that Claude Code's openai/codex-plugin-cc finds a binary; auth is Codex's own (`codex login`).

## Alfred

- Enter the Powerpack licence, and point the sync folder at iCloud, which restores workflows, themes and preferences.
- Import `rose-pine.alfredappearance` and `rose-pine-dawn.alfredappearance` from the `dist/` directory of [rose-pine/alfred](https://github.com/rose-pine/alfred). Choose Rosé Pine while the system is dark and Rosé Pine Dawn while it is light, since Alfred keeps a theme for each appearance (the `theme` skill), and delete any hand-made theme left from an earlier setup.
- Set the hotkey to `⌘Space`, and turn off System Settings → Keyboard → Keyboard Shortcuts → Spotlight → "Show Spotlight search", which otherwise owns that key.

Alfred's config is **deliberately not in this repo**. Its sync folder moves the whole `Alfred.alfredpreferences` bundle, app-owned state that Alfred writes to directly, which is a different model from the declarative source the rest of the repo holds. The licence, clipboard database and usage data sit outside that bundle, so nothing secret travels with it.

**Do not try to disable the Spotlight hotkey declaratively.** It is one entry of the `AppleSymbolicHotKeys` dictionary in `com.apple.symbolichotkeys`, and `defaults write` replaces the whole dictionary, which would wipe every other hotkey. Editing it in place with `PlistBuddy` works but needs the preference cache restarted, which is not worth a recipe for a one-time toggle.

## Bartender

Installed from the brewfile to keep the menu bar down to what is needed. Enter the licence, grant the permissions it asks for on first launch, and turn on Launch at Login. Its layout is app-owned state, like Alfred's, and is not in this repo.

## Notes

Session transcripts are conversation continuity, not memory, and are kept: Claude Code's `--resume` ages them out after `cleanupPeriodDays`, left at its default of 30. Claude Code's auto memory and Codex's memories are both left at their defaults.

`⌘` combinations never reach programs inside the terminal (macOS handles them at the app layer), so they are the safe modifier for global hotkeys. `⌃` and `⌥` do reach the terminal and Neovim: `⌃Space` is blink.cmp's completion trigger and `⌥hjkl` is mini.move.
