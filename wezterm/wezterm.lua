local wezterm = require("wezterm")

local config = wezterm.config_builder()

-- kun chen config
config.font = wezterm.font("MesloLGS Nerd Font Mono")
-- config.font = wezterm.font("JetBrainsMono Nerd Font")
-- config.font = wezterm.font("Hack Nerd Font")
config.font_size = 15
--config.window_background_opacity = 0.8
--config.macos_window_background_blur = 50 
config.hide_tab_bar_if_only_one_tab = true
-- config.enable_tab_bar = true 
config.window_decorations = "RESIZE"
config.window_close_confirmation = "NeverPrompt"
-- Draw up to 120 frames per second, for smoother scrolling.
config.max_fps = 120

config.keys = {
  { key = "d", mods = "CMD", action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "d", mods = "CMD|SHIFT", action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }) },
}

-- define named scheme(s)
config.color_schemes = {
  ["Josean"] = {
    foreground = "#CBE0F0",
    background = "#011423",
    cursor_bg = "#47FF9C",
    cursor_border = "#47FF9C",
    cursor_fg = "#011423",
    selection_bg = "#033259",
    selection_fg = "#CBE0F0",
    ansi = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#0FC5ED", "#a277ff", "#24EAF7", "#24EAF7" },
    brights = { "#214969", "#E52E2E", "#44FFB1", "#FFE073", "#A277FF", "#a277ff", "#24EAF7", "#24EAF7" },
  },
}

config.color_scheme = "Josean"
-- config.color_scheme = "rose-pine-moon"
-- config.color_scheme = "Nord (Gogh)"
-- config.color_scheme = 'Aardvark Blue'
-- config.color_scheme = "iTerm2 Dark Background"
-- config.color_scheme = "iTerm2 Default"
-- config.color_scheme = "Builtin Solarized Dark"
-- config.color_scheme = "Builtin Dark"

-- Windows + WSL. Loaded on Windows by C:\Users\<you>\.wezterm.lua (see README).
-- Everything above is shared with macOS; this block only changes what differs.
if wezterm.target_triple:find("windows") then
  local act = wezterm.action

  -- Open Ubuntu (WSL), starting in the Linux home instead of /mnt/c/Users/...
  -- Must match a name from `wsl -l -v`.
  config.default_domain = "WSL:Ubuntu"
  local wsl_domains = wezterm.default_wsl_domains()
  for _, dom in ipairs(wsl_domains) do
    dom.default_cwd = "~"
  end
  config.wsl_domains = wsl_domains

  -- Windows renders point sizes larger than macOS
  config.font_size = 12

  -- "RESIZE" alone removes the title bar and its buttons on Windows. Integrated
  -- buttons live in the tab bar, so the tab bar has to stay visible.
  config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"
  config.hide_tab_bar_if_only_one_tab = false

  -- New tabs always start in the WSL home
  local new_tab_home = act.SpawnCommandInNewTab({ domain = "CurrentPaneDomain", cwd = "~" })
  wezterm.on("new-tab-button-click", function(window, pane, button)
    if button == "Left" then
      window:perform_action(new_tab_home, pane)
      return false
    end
  end)

  -- CMD is the Win key here, and Windows keeps Win+D, so split with Alt instead
  config.keys = {
    { key = "d", mods = "ALT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    { key = "d", mods = "ALT|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
    { key = "t", mods = "CTRL|SHIFT", action = new_tab_home },
  }
end

return config
