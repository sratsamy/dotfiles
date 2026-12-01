# tmux.conf.sh Change Log

## 2026-04-07 — Fix startup errors after switching from Ghostty to iTerm2

Three errors appeared when starting a new tmux session in iTerm2:

1. **Line 125 — "invalid style: fg=,bg="**
   - Commented out `set -wgF mode-style "fg=$linkarzu_color02,bg=$linkarzu_color13"` in `tmux.conf.sh`.
   - Root cause: `$linkarzu_color02` etc. are shell variables. Tmux reads `.tmux.conf` as tmux config, not shell — so they expand to empty strings.
   - The mode-style is already correctly set in `tools/linkarzu/set_tmux_colors.sh` (a shell script that expands variables before calling `tmux set`).
   - Also changed `set_tmux_colors.sh` from `-wF` to `-wgF` so mode-style applies globally, not just the current window.

2. **Line 600 — "unknown key: C-S-Click"**
   - Commented out `bind-key -n C-S-Click ...`
   - `C-S-Click` (Ctrl-Shift-Click) is a Ghostty-specific key not recognized by tmux in iTerm2.

3. **Status bar showing `?` instead of icons**
   - iTerm2 needs a Nerd Font to render powerline/icon glyphs. Ghostty has built-in icon rendering so plain "Cascadia Mono" worked there.
   - Fix: Install `font-caskaydia-mono-nerd-font` via brew and set "CaskaydiaMono Nerd Font" in iTerm2 Profiles → Text → Font.
