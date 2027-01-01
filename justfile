set shell := ["bash", "-euo", "pipefail", "-c"]

packages := "codex fish git npm nvim omniwm ssh"
rex_bin := env("HOME") / "Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
rex_themes := "https://raw.githubusercontent.com/rose-pine/rex/main/dist"

default:
    @just --list

setup: install etc link plugins

install:
    brew bundle install --file brewfile

update:
    brew bundle install --upgrade --file brewfile
    brew upgrade --cask
    just plugins

plugins:
    fish -c 'fisher update'
    @echo >&2
    nvim --headless '+lua vim.pack.update(nil, { force = true })' +qa
    @echo >&2
    nvim --headless '+lua require("nvim-treesitter").update():wait(600000)' +qa
    @echo >&2
    nvim --headless +qa

link:
    stow --no-folding -R -d config -t ~ {{packages}}
    [ ! -x "{{rex_bin}}" ] || { mkdir -p ~/.local/bin && ln -sfn "{{rex_bin}}" ~/.local/bin/rex; }

relink:
    cd config && find . -mindepth 2 \( -type f -o -type l \) -print0 | while IFS= read -r -d '' f; do t="$HOME/${f#./*/}"; if [ -L "$t" ] && [ ! -e "$t" ]; then rm "$t"; fi; done
    just link

etc:
    grep -qx /opt/homebrew/bin/fish /etc/shells || echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells >/dev/null
    sudo mkdir -p /etc/homebrew
    printf 'HOMEBREW_CACHE=%s/.cache/homebrew\nHOMEBREW_UPGRADE_GREEDY=1\nHOMEBREW_XDG_CONFIG_HOME=%s/.config\n' "$HOME" "$HOME" | sudo tee /etc/homebrew/brew.env >/dev/null
    printf 'auth       sufficient     pam_tid.so\n' | sudo tee /etc/pam.d/sudo_local >/dev/null
    sudo chmod 444 /etc/pam.d/sudo_local
    [ ! -x "{{rex_bin}}" ] || { sudo mkdir -p /usr/local/share/terminfo && "{{rex_bin}}" terminfo show | sudo /usr/bin/tic -x -o /usr/local/share/terminfo /dev/stdin; }
    [ "$(dscl . -read ~ UserShell | cut -d' ' -f2)" = /opt/homebrew/bin/fish ] || chsh -s /opt/homebrew/bin/fish

rex:
    #!/usr/bin/env bash
    set -euo pipefail
    rex="{{rex_bin}}"
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    "$rex" do client.setting.themes.dark.palette value="Rose Pine" 2>/dev/null || { curl -fsSL -o "$tmp/Rose Pine" "{{rex_themes}}/rose-pine" && "$rex" do client.theme.import --args "{\"path\":\"$tmp/Rose Pine\"}" && "$rex" do client.setting.themes.dark.palette value="Rose Pine"; }
    "$rex" do client.setting.themes.light.palette value="Rose Pine Dawn" 2>/dev/null || { curl -fsSL -o "$tmp/Rose Pine Dawn" "{{rex_themes}}/rose-pine-dawn" && "$rex" do client.theme.import --args "{\"path\":\"$tmp/Rose Pine Dawn\"}" && "$rex" do client.setting.themes.light.palette value="Rose Pine Dawn"; }
    "$rex" do client.setting.interface.appearance.scheme value=auto
    "$rex" do client.setting.terminal.typography.font value="Maple Mono NF CN"
    "$rex" do client.setting.terminal.typography.size value=14
    "$rex" do client.setting.terminal.typography.line_height value=24
    "$rex" do client.setting.terminal.keyboard.option value=sends_alt

check: check-docs
    brew bundle check --file brewfile
    ! grep -rlF "{{justfile_directory()}}" config/
    stow --no-folding -n -d config -t ~ {{packages}}

check-docs:
    python3 scripts/check-docs.py

clean:
    brew bundle cleanup --force --file brewfile
