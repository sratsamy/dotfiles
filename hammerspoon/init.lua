-- ~/.hammerspoon/init.lua (symlinked to ~/.dotfiles/hammerspoon)
-- Each require() loads one module from this folder.

-- Leftovers from linkarzu's dotfiles (this repo's upstream) — not used:
-- require("cursor_escape")
-- require("lgtv_init")
-- require("move_mouse_to_corner") -- moves mouse when Zen Browser focuses; I don't use Zen

-- Command-line access to Hammerspoon (installs the `hs` CLI) so config
-- issues can be debugged from a terminal with: hs -c "<lua>"
require("hs.ipc")
hs.ipc.cliInstall()

-- WezTerm quick-switch on Option+Enter (physical: Win + Enter)
-- Disabled — didn't work reliably with AeroSpace; using Cmd+N instead.
-- Script kept in wezterm_dropdown.lua if I want to revisit it.
-- require("wezterm_dropdown")
