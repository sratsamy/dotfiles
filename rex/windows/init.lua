-- The zbook has no dotfiles clone. This file is the source of truth.
-- Push changes from ~/code/dotfiles with:
--   rex cp rex/windows/init.lua 'zbook2026:AppData/Roaming/rex/init.lua'
--   rex -S zbook2026 config reload

-- Rex config for the zbook2026 server (Windows only).
-- ctrl+cmd+t opens a "wsl" tab in the session where you press it:
--   wsl.exe, started directly, in C:\code (WSL shows /mnt/c/code).
-- No OS check here: a check at run time failed when a key started the action.
-- This key has no Rex default, so the binding replaces nothing.

rex.action{
  name  = "unix_tab",
  title = "New Unix Shell Tab",
  run   = function(ctx, args)
    return rex.call("session.new_window", {
      session_id   = ctx.session_id,
      window_label = "wsl",
      layout = { block = { flavor = "com.superlogical.terminal.shell",
        options = { shell = "none", command = { "wsl.exe" }, cwd = "C:\\code" } } },
    })
  end,
}

rex.bind("ctrl+cmd+t", "unix_tab")
