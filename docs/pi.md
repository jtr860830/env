---
paths: ["config/pi/**"]
---

## pi

### Directories

pi (`brew "pi-coding-agent"`) has no XDG handling: it builds every path from `~/.pi/agent` unless `PI_CODING_AGENT_DIR` is set, and upstream closed the XDG request as wontfix ([earendil-works/pi#2870](https://github.com/earendil-works/pi/issues/2870)). The two variables in `conf.d/env.fish` are therefore the permanent answer:

- `PI_CODING_AGENT_DIR=$XDG_CONFIG_HOME/pi` for settings, models, `auth.json`, prompts and agents;
- `PI_CODING_AGENT_SESSION_DIR=$XDG_DATA_HOME/pi/sessions`.

Sessions are DATA, not STATE. The XDG spec's STATE is for what is not important or portable enough for DATA, and pi treats sessions as the opposite: they are never pruned, compaction keeps the original entries, and they are named, searched, forked and exported.

Like the Go variables, these reach only processes started from fish. pi looks for `fd` and `rg` on `PATH` first, and both are in the brewfile, so it downloads neither.

### Local settings

`~/.config/pi/settings.json` stays local, as Claude's and Codex's do: pi writes it itself, including a device id, the last changelog version and the `packages` list that `pi install` maintains, and those writes would otherwise land in this public repo. `auth.json` and `trust.json` are credentials and a per-directory decision, also local. The hand-set values are listed in `.agents/skills/manual-setup/SKILL.md`. These stay there:

- `shellPath` covers both the `bash` tool and the user's `!` commands. Replacing the tool in an extension is more code and does not change the shell for `!`, which would need a separate hook. Without the setting pi's `bash` tool runs `/bin/bash` 3.2, and models routinely write bash 4 and later; `brew "bash"` is in the brewfile for that.
- `defaultProvider` and `defaultModel` are what pi itself writes on a saved model switch.

There is no `modelThinkingLevels` and no `defaultThinkingLevel`: the main session starts at pi's default, `medium`, and is changed by hand. Subagents pin their level in the agent files (`docs/pi-subagents.md`).

Two settings live in the repo instead and must not be set in that file: the editor's padding is fixed in `extensions/editor.ts`, and the hardware cursor comes from `PI_HARDWARE_CURSOR` in `env.fish` (`docs/pi-ui.md`). There is no `theme` key.

### pi is the harness

The main session runs on `claude-opus-5-5` through the `anthropic` provider (the company's API key). When that credit runs out the owner switches by hand with `/model` to the same model on `claude-code`, the Claude subscription through the `pi-claude-code` package, and continues. Nothing switches automatically: the main session always has a person in front of it.

OpenAI models use the ChatGPT subscription (`/login openai`, the `openai` provider). Codex CLI has no role in pi. Claude Code and Codex CLI are both still installed and runnable on their own.

**`pi-claude-code`, not `pi-claude-bridge`.** Both reach the Claude subscription through the `claude` binary. The bridge runs Claude Code with its own system prompt in front, its settings and hooks loaded and its session files written, which is what pi was adopted to get away from. `pi-claude-code` runs `claude -p` with pi's prompt as the system prompt, no tools, no setting sources and no session persistence, so the subscription path costs one fixed sentence and one small fixed message over the API path. It fails a turn rather than pay for extra usage. pi's own `/login anthropic` OAuth is not used, since it is billed per token and has no advantage over the API key.

### User-level context file

There is no `~/.config/pi/AGENTS.md`: nothing about language, delegation or anything else is wanted in every session, so pi and its subagent children start with the project's context alone.

User-level harness is mechanism, not policy. The `task` tool is available the way an operating system offers system calls, and when to delegate is left to what runs above it: delegation should be optional rather than the default working mode, and policy changes faster than mechanism. The accepted cost is that the main session delegates only when asked or when it judges the tool description applies. Each result carries the subagent's session id, so its transcript can be inspected. The extension itself is in `docs/pi-subagents.md`.

### Documents and skills

**`AGENTS.md` is a map.** It holds what the repo is, the index, the rules for any change, and warnings whose trigger touches no documented path. Everything tied to one area is a document in `docs/`, a flat and harness-neutral directory that serves human readers as well as agents; the root is the git root. The index's "Open before touching" column is the only map from path to document, and is checked against each document's `paths` frontmatter. `scripts/check-docs.py` enforces the rules stated at the end of `AGENTS.md`; `just check-docs` runs it alone.

**Keep `paths` narrow.** A match means reading the whole document, so `docs/**` is in no document's `paths`, and a document that only one or two files need names those files.

**Document updates are asked for, not triggered.** An update belongs to a finished piece of work, which spans several commits or has none, so a diff is the wrong trigger. The owner asks, the model drafts from the conversation and the diffs, and the owner approves before it is written.

**The repo holds no agent-specific project files.** Guidance is `AGENTS.md`, `docs/` and `.agents/skills/`, the Agent Skills location, with no `.pi/` or `.claude/` beside them. A pi extension used to inject each document when a matching file was touched; it served pi alone, so it was removed on 2026-12-20, and every agent now follows the index by itself. The accepted cost is that a model can miss a document. pi and Codex discover `.agents/skills/` natively; Claude Code documents only `.claude/skills/`, so it reaches the skills through the paths in `AGENTS.md`.

Project skills in `.agents/skills/` need project trust. `-p` cannot ask, so an untrusted headless run goes without them; `trust.json` holds the decision and `pi -p -a` approves for one run.
