# Upstream sync from linkarzu, 2026-12-01

This note records the merge of `linkarzu/dotfiles-latest` into this fork, and the
upstream changes that I looked at but did not take. Use it to revisit them later.

- My `main` before the merge: `61a00530`
- `upstream/main` merged: `ccbf8454`
- Merge commit: `04185b3c` (89 conflicts)

## How the conflicts were resolved

1. 82 conflicted files were only edited upstream. The merge takes his version.
2. 7 files I edit in place. The merge keeps my whole file: `tmux/tmux.conf.sh`,
   `wezterm/wezterm.lua`, `aerospace/aerospace.toml`, `hammerspoon/init.lua`,
   `ghostty/config`, `kitty/kitty.conf`. `neovim/neobean/lua/plugins/snacks.lua` takes
   his version (I do not use neobean).
3. My `touy` folders and `*.touy` files do not exist upstream, so the merge does not
   touch them.

To see everything he changed in one of my files:

```sh
git remote add upstream https://github.com/linkarzu/dotfiles-latest.git  # once
git fetch upstream
git diff 61a00530 ccbf8454 -- tmux/tmux.conf.sh
```

Most of the differences in my files are path changes (`~/github/dotfiles-latest` to
`~/.dotfiles`, `tools/prime` or `tools/linkarzu` to `tools/touy`). The items below
are the real changes.

## Taken (commit `06536803`)

```diff
# tmux/tmux.conf.sh: copy the mouse selection on release, stay in copy mode
-unbind -T copy-mode-vi MouseDragEnd1Pane
+bind-key -T copy-mode-vi MouseDragEnd1Pane send -X copy-selection

# wezterm/wezterm.lua: smoother scrolling
+config.max_fps = 120
```

## Not taken yet, worth a look

### tmux: sort sessions by last use

`prefix+s` sorts by creation time in my config. His sorts by last use.

```diff
-bind s choose-tree -Zs -O creation -F "#{session_windows}"
+bind s choose-tree -Zs -O time -F "#{session_windows}"
```

### WezTerm: compose key on left Alt

Left Alt types special characters in WezTerm. Skip while Amethyst uses Alt.

```lua
config.send_composed_key_when_left_alt_is_pressed = true
```

### zsh prompt without starship

`zshrc/modules/prompt.sh` is a pure-zsh prompt. He says starship costs about 27ms per
prompt in a git repo, and this prompt forks no processes. It has no git or language
modules, and it prints his logo glyph (U+E000), which I would remove.

```sh
git show ccbf8454:zshrc/modules/prompt.sh
```

### fzf colors that match the tmux colorscheme

`colorscheme/active/active-fzf-colors.sh` builds `FZF_DEFAULT_OPTS` colors from
`active-colorscheme.sh`. Change its `~/github/dotfiles-latest` path to `~/.dotfiles`.

```sh
git show ccbf8454:colorscheme/active/active-fzf-colors.sh
```

## Open decisions

### tmux colors

`~/.tmux.conf` loads `colorscheme/active/active-colorscheme.sh`, which is his file. The
merge changes it from my dark blue to his dark gray:

```diff
@@ -39,17 +39,17 @@ linkarzu_color06=#05ff23
 
 # Colors to the right from https://www.colorhexa.com
 # Terminal and neovim background
-linkarzu_color10=#0D1116
+linkarzu_color10=#0a0a0a
 # Lualine across, 1 color to the right of background
-linkarzu_color17=#141b22
+linkarzu_color17=#141414
 # Markdown codeblock, 2 to the right of background
-linkarzu_color07=#141b22
+linkarzu_color07=#1f1f1f
 # Background of inactive tmux pane, 3 to the right of background
-linkarzu_color25=#232e3b
+linkarzu_color25=#292929
 # line across cursor, 5 to the right of background
-linkarzu_color13=#232e3b
+linkarzu_color13=#3d3d3d
 # Tmux inactive windows, 7 colors to the right of background
-linkarzu_color15=#013e4a
+linkarzu_color15=#525252
 
 # Comments
 linkarzu_color09=#b7bfce
```

To keep my colors: `git checkout 61a00530 -- colorscheme/active/active-colorscheme.sh`.

### Bugs in my tmux config (not from upstream)

1. `alt+s` popup: commit `325fee43` broke `tmux list-sessions` into a blank line plus
   `mux list-sessions`. His file has the correct line.
2. `prefix+C-l`, `prefix+M-l` and `prefix+M-L` run
   `~/github/dotfiles-latest/tmux/layouts/...`, which does not exist on this Mac. The
   layouts are in `~/.dotfiles/tmux/layouts/`.

## New upstream items that I skipped

| Item | Why skipped |
| --- | --- |
| `claude/` (SketchyBar hook, status line, Neovim ideas MCP server) | Needs kitty, SketchyBar or neobean. ccstatusline does more. |
| `opencode/`, `hex/`, `rex/`, `emacs/`, `bookmarks/` | His apps and his links |
| neobean plugins and modules (`fff.lua`, `org.lua`, tasks, daily note, claude ideas) | I use `nvim/` and mostly vi |
| `hammerspoon/*.lua` (clipboard feedback, DND, popups, QAT border) | Need SketchyBar or his private repo. Hammerspoon is not installed here. |
| `scripts/macos/mac/**` (49 new) | OBS, kitty quick-access and skhd |
| `aerospace/aerospace.toml` | SketchyBar gaps. I moved to Amethyst. |
| `kitty/`, `ghostty/` | Not installed here |

To list the new files again: `git diff --name-only --diff-filter=A 61a00530 ccbf8454`.
