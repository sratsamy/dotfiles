#!/usr/bin/env bash
# Quake-style toggle for WezTerm (like Ghostty's toggle_quick_terminal).
# If WezTerm is frontmost -> hide it. Otherwise -> launch/summon it.

front_app=$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true')

if [[ "$front_app" == "wezterm-gui" || "$front_app" == "WezTerm" ]]; then
  osascript -e "tell application \"System Events\" to set visible of application process \"$front_app\" to false"
else
  open -a WezTerm
fi
