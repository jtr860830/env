---
paths: ["config/omniwm/**"]
---

## OmniWM

Tiling window manager (cask `omniwm`). Settings are Luau (since 0.9.0): `config/omniwm/.config/omniwm/settings.luau` is stowed, OmniWM reloads it on every save and writes Settings-window changes back through the link, which stays a link, into the repo. No `init.luau` is used. Runtime state (window placements, clipboard) lives in `~/.local/state/omniwm`.

- **An unknown or retired key rejects the whole file**; a missing key takes its default. A file that fails to load while running leaves the last working settings in place and blocks Settings-window saves until fixed; at startup every value from it falls back to its default. The Settings window edits a literal in place and keeps the code around it.
- **No TOML file may sit beside a missing `.luau` one.** OmniWM converts `settings.toml` and `shell/shell.toml` only when their Luau counterpart is missing, so a stale TOML would silently come back as the configuration.
- **Read the whole `settings.luau` diff before committing any OmniWM change.** The GUI writes a key the moment its control is touched, so the file can carry edits made since the last commit that nobody decided on; such a diff usually needs a `git checkout` rather than a commit.

### Layout and workspaces

One window fills each screen. Workspaces 1 to 3 live on the built-in display (1 the terminal, 2 the browser, Search, 3 anything else) and 4 and 5 on the secondary display, and each is shown by its number.

- **Niri with `visibleContainerCount = 1` and `defaultContainerPrimarySpan = 1.0`**, so every column is full width. `⌥.` and `⌥,` cycle a column through ⅓, ½ and ⅔ for a side-by-side view, and `⌥⇧F` toggles full width back.
- **`edgeGaps = false` and `gaps.size = 8`**; with edge gaps a full-width column is inset on every side once a workspace holds two windows.
- **The focus border is off**: with one window per screen it marks nothing and costs space on each edge.
- **A workspace cannot exist only while its display is connected.** When its display is missing OmniWM places it on the nearest connected one, so unplugged, 4 and 5 join the built-in display. `workspaceBar.hideEmptyWorkspaces = true` keeps empty ones out of the bar, Overview and next/previous navigation; `⌥1-5` and `⌥⇧1-5` still reach them.
- **Names**: a workspace with no name has no `displayName` key at all. Nerd Font glyphs do not work as names, since the bar and menu bar draw in the system font.
- **Resting the pointer on a screen edge does not scroll to the neighbouring column.** With focus following the mouse, OmniWM does that after `focus.edgeNavigationInterval`; `focus.followsMouseOnlyFullyVisible = true` stops it, because hover focus then reaches only fully visible windows and a column parked off screen never is one. Hover focus between windows on screen still works, and the tab OmniWM shows at the edge still scrolls on a click.
- **`niri.infiniteLoop = true` wraps keyboard navigation only.** `⌥←→` past the last column returns to the first; the three-finger column scroll drags a bounded strip and does not wrap. The three-finger workspace swipe wraps through `gestures.workspaceSwipeEdgeBehavior = "cycle"`.

### App rules

- **`assignToWorkspace` rules route the terminal, Rex, to 1 and the browser, Search (`com.officecommun.search`), to 2**, but only for an app's first tracked window; later windows open on whatever workspace is active.
- **Everything else tiles on workspace 3.** A last rule with an empty `bundleId`, `titleRegex = ".*"`, `assignToWorkspace = "3"` and `layout = "tile"` sends any app without its own rule there as a full-width column. 3 rather than 5 because it exists with or without the secondary display.
- **Rules are resolved per setting, by specificity** (a bundle ID counts more than other matchers). A more specific rule wins only for the settings it sets, so the terminal's and Search's rules carry an explicit `assignToWorkspace` and `layout`.
- **Limits.** A second window of an app becomes a column on the active workspace; send it on with `⌥⇧3`. A window with no title fails the regex and tiles where it opened. A fixed-size window can misbehave under `tile` and then needs its own `layout = "float"` rule. `⌥⇧Space` toggles floating for one window.
- **A floating window belongs to the workspace it opened on.** There is no sticky, all-workspaces window: OmniWM workspaces are not macOS Spaces, and app rules cannot say "every workspace". Move a float with `⌥⇧1-3`. Scratchpads are unused, because their assignments last only for the OmniWM process.

### Workspace bar

The bar is OmniShell: widgets drawn by a style. Its configuration resolves in this order, highest first:

1. the user's profile, `~/.config/omniwm/shell/shell.luau`, table `profiles.default.workspaceBar`, stowed from `config/omniwm/.config/omniwm/shell/shell.luau`. Settings → Styles & Widgets → Bar writes to it, through the link. `--no-folding` keeps `shell/` a real directory, so the app-owned files beside it stay out of the repo;
2. the style's own file, `~/.config/omniwm/shell/default/shell.luau`, which OmniWM overwrites on every update;
3. `settings.luau`'s `workspaceBar`, which decides only the keys neither layer above sets.

`omniwmctl query workspace-bar` shows the resolved values. The profile sets four keys, each because the layers below would give something else:

| Key | Why |
|---|---|
| `autoHide = true` | required for the `⌥` reveal: `revealModifier` only reveals a bar whose resolved `autoHide` is true |
| `fullWidth = false`, `reserveLayoutSpace = false` | undo the style's `true`. An enabled full-width bar anywhere but below the menu bar also sets macOS to hide the menu bar, and a crash can leave that set (`defaults read NSGlobalDomain _HIHideMenuBar`) |
| `height = 24` | undoes the style's 32 |

`position`, `notchMode` and `windowLevel` are deliberately not in the profile; the lower layers' values apply. The window level must stay `popup`: `normal` would sit under the menu bar on a display without a notch.

The menu bar item shows neither an icon nor the workspace (`statusBar.showIcon = false`, `showWorkspaceName = false`), to keep the menu bar down to what is needed; the workspace bar and `⌥` already show where you are. Its dropdown is trimmed by `statusMenu`: the control tiles are hidden because they toggle things this file decides, and a GUI toggle writes straight into the repo.

**Hidden Bar is off**, here and in the profile. It conceals menu-bar icons only with Full Disk Access granted to OmniWM, which is not worth giving a window manager. Bartender hides menu-bar icons instead (the `manual-setup` skill).

### Window switcher, Quake, launcher

- **The window switcher is on**: `⌘Tab` cycles the active workspace's windows with thumbnails, `⌥Tab` all workspaces. Thumbnails need Screen Recording and the shortcuts need Input Monitoring. With one window per workspace it mostly duplicates `⌥1-5`; it is kept because the owner likes it.
- **The Quake terminal is off** because it is not used. It is OmniWM's embedded libghostty, and its `provider` stays at `ghostty`: the only other choices are `kitty` and `foot`, neither installed.
- **`launcher` has no entries**; Alfred launches things. Its `terminal` is `terminal`, macOS's Terminal, because OmniWM offers only `ghostty`, `iterm`, `kitty` and `terminal` and not Rex; with no entries it opens nothing.
- `keyboardModes` is empty, and `island` and `shellPermissions.services` are untouched.

### Overview colours

Only the selected window's border can follow light and dark: with `overview.matchFocusBorder = true` it takes the focus border's colour, and `borders` has both `color` (light) and `darkColor` (dark). Those are set to Rosé Pine's iris, `#907aa9` for Dawn and `#c4a7e7` for Main, while the focus border itself stays disabled. They are the one hand-copied colour under `config/` (the `theme` skill), stored as fractions of 255. The backdrop and the resting and hovered borders take one colour for both appearances and stay at OmniWM's defaults.

### Gestures and hotkeys

- **Trackpad**: three fingers scroll Niri columns left and right and switch workspaces up and down; four fingers up and down open and close Overview. macOS's own three- and four-finger swipes are turned off in System Settings, since both would fire on the same swipe.
- **Window move and resize gestures stay off**: each needs a finger count no other enabled gesture uses, and three and four are taken. Since 0.9.0 a window moves by its title bar and resizes by its edges, the macOS way; there are no modifier drags.
- **Hotkeys stay on OmniWM's `⌥` defaults.** They take `⌥←→↑↓` from fish, which is accepted since vi mode moves with `w` and `b`.
- `updateChecksEnabled = false` because brew updates it, and `ipcEnabled = true` for `omniwmctl`.

### Manual setup

Grant Accessibility and Input Monitoring on first launch, plus Screen Recording for the window switcher's thumbnails. Keep **Displays have separate Spaces** on, and turn on **Start at Login** in OmniWM's menu: it is a macOS login item, not a key in `settings.luau`.
