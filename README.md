# dotfiles

My macOS config. This repo started as a fork of
[linkarzu/dotfiles-latest](https://github.com/linkarzu/dotfiles-latest). On 2026-12-01 I
moved my own files into this new repo. No file here loads a file from his repo, so his
changes cannot affect my setup.

## What is here

| Folder | Linked to | Notes |
| --- | --- | --- |
| `zsh/zshrc` | `~/.zshrc` | zsh themes in `zsh/themes/` |
| `tmux/tmux.conf.sh` | `~/.tmux.conf` | tools in `tmux/tools/`, layouts in `tmux/layouts/` |
| `colorscheme/active-colorscheme.sh` | (read by tmux) | The `linkarzu_color*` values. A frozen copy, change it here. |
| `wezterm/` | `~/.config/wezterm` | On Windows, loaded by `%USERPROFILE%\.wezterm.lua` |
| `starship/starship.toml` | `~/.config/starship.toml` | |
| `nvim/` | `~/.config/nvim` | |
| `herdr/` | `~/.config/herdr` | |
| `ccstatusline/` | `~/.config/ccstatusline` | `settings.work.json` is the work laptop version |
| `amethyst/` | `~/.config/amethyst` | Setup details in `amethyst/README.md` |
| `aerospace/` | `~/.config/aerospace/aerospace.toml` (optional) | Replaced by Amethyst |
| `hammerspoon/`, `ghostty/`, `warp/` | not linked | Kept for reference |
| `upstream-sync/` | | Notes from comparisons with linkarzu's repo |

## Set up a new Mac

1. Clone the repo:

   ```sh
   git clone https://github.com/sratsamy/dotfiles.git ~/code/dotfiles
   ```

2. Run the bootstrap script. It installs the apps and creates every link. An existing
   file or folder at a link path moves to `<path>.bak-<date>` first.

   ```sh
   bash ~/code/dotfiles/bootstrap.sh
   ```

3. Do the manual Amethyst steps: Accessibility permission and "Start at login". See
   `amethyst/README.md`, "Set up on a new Mac", steps 5 to 7.

## Set up Windows (WSL, Ubuntu)

1. Install WezTerm on Windows, and install the MesloLGS Nerd Font Mono font on
   Windows (WezTerm renders on the Windows side, so the font must be there).
2. In the Ubuntu (WSL) shell, clone the repo to `~/code/dotfiles` and run
   `bash ~/code/dotfiles/bootstrap.wsl.sh`. It installs with `apt` (it asks for your
   sudo password), creates the links, and makes zsh your login shell.
3. Make `%USERPROFILE%\.wezterm.lua` a loader for the repo config, so Windows and macOS
   share one `wezterm/wezterm.lua`. Its Windows-only block opens Ubuntu in `~`, sets the
   font size and window buttons, and uses Alt+d / Alt+Shift+d to split. The loader:

   ```lua
   local wezterm = require("wezterm")
   local repo = [[\\wsl.localhost\Ubuntu\home\sratsamy\code\dotfiles\wezterm\wezterm.lua]]
   local ok, config = pcall(dofile, repo)
   if ok and type(config) == "table" then
     wezterm.add_to_config_reload_watch_list(repo)
     return config
   end
   wezterm.log_error("could not load " .. repo .. ": " .. tostring(config))
   local fallback = wezterm.config_builder()
   fallback.default_domain = "WSL:Ubuntu"
   return fallback
   ```

4. Open a new WezTerm window.

## Move a Mac from the old fork (`dotfiles-latest`)

Use these steps on a Mac where `~/.dotfiles` points at `~/code/dotfiles-latest`.

1. Commit or copy anything in `~/code/dotfiles-latest` that is not pushed. Run
   `git -C ~/code/dotfiles-latest status` to check.
2. Clone this repo:

   ```sh
   git clone https://github.com/sratsamy/dotfiles.git ~/code/dotfiles
   ```

3. Look at the current links before you change them:

   ```sh
   ls -la ~/.dotfiles ~/.zshrc ~/.tmux.conf ~/.config/{wezterm,starship.toml,nvim,herdr,ccstatusline,amethyst} 2>&1
   ```

4. Compare `~/.zshrc` with `~/code/dotfiles/zsh/zshrc`. If `~/.zshrc` has lines that the
   repo copy does not have, add them to the repo copy first. On the work laptop, the
   work `~/.zshrc` probably differs. Keep the work-only lines in `~/.zshrc.local` (see
   below), not in the repo.
5. On the work laptop, `~/.config/ccstatusline` is a real folder with the Warp Mode
   config. To keep it, remove `ccstatusline` from the `link` list in `bootstrap.sh`
   before step 7, or skip that link.
6. Copy the local state that git does not track. herdr keeps its sessions and
   plugin list in `herdr/`, and git ignores those files, so the clone does not
   have them. Quit herdr first, then run:

   ```sh
   git -C ~/code/dotfiles-latest status --short --ignored
   cp -Rn ~/code/dotfiles-latest/herdr/{session.json,session-snapshots,.plugins.lock,release-notes.json} ~/code/dotfiles/herdr/ 2>/dev/null
   ```

   The `status` command lists every untracked (`??`) and ignored (`!!`) file. Copy
   any other file there that an app needs.
7. Change the links. Either run `bash ~/code/dotfiles/bootstrap.sh`, or only the
   link part:

   ```sh
   rm ~/.dotfiles && ln -s ~/code/dotfiles ~/.dotfiles
   ```

   All links that go through `~/.dotfiles` then point at the new repo. Links with an
   absolute path to `dotfiles-latest` must be changed one by one. Find them with:

   ```sh
   find ~ ~/.config -maxdepth 2 -type l -exec sh -c 'readlink "$1" | grep -q dotfiles-latest && echo "$1 -> $(readlink "$1")"' _ {} \;
   ```

8. Reload: open a new terminal, run `tmux source-file ~/.tmux.conf`, and press
   `alt+shift+z` for Amethyst.
9. Check that nothing still points at the old repo:

   ```sh
   grep -rn 'dotfiles-latest' ~/.zshrc ~/.tmux.conf ~/.config/wezterm/ 2>/dev/null
   ```

   The command must print nothing.

When every Mac uses this repo, archive `sratsamy/dotfiles-latest` on GitHub
(Settings > General > Danger Zone > Archive this repository).

## Machine-only settings

`zsh/zshrc` loads `~/.zshrc.local` if it exists. Put work-only or secret settings there.
That file is not in the repo. Never commit tokens or passwords.

## Compare with linkarzu's repo

His repo is a plain clone next to this one, for reference only:

```sh
git clone https://github.com/linkarzu/dotfiles-latest.git ~/code/linkarzu-dotfiles-latest
git -C ~/code/linkarzu-dotfiles-latest pull
```

Nothing here points into that clone. To compare, ask an agent to diff a file, for
example "compare my tmux config with linkarzu's". Save the result as a new note in
`upstream-sync/`. Copy changes by hand.
