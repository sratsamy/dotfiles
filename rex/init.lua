-- Rex config for this iMac. Rex.app runs key actions on THIS server,
-- even for tabs on other hosts, so this file must handle every host.
-- ctrl+cmd+t opens a "Unix shell" tab in the session where you press it:
--   zbook2026 session: asks the zbook server to run its own unix_tab,
--     which opens wsl.exe in C:\code (WSL shows /mnt/c/code).
--   Any other session (this Mac, thack2): default login shell in ~.
-- This key has no Rex default, so the binding replaces nothing.

local REX = os.getenv("HOME") ..
  "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"

-- True when the session lives on the zbook2026 server (2 s limit if the zbook is off).
local function on_zbook(session_id)
  local r = rex.exec{ REX, "-S", "zbook2026", "ls", "-q", "--short=false", "--timeout", "2s" }
  return r ~= nil and r.ok and r.stdout:find(session_id, 1, true) ~= nil
end

rex.action{
  name  = "unix_tab",
  title = "New Unix Shell Tab",
  run   = function(ctx, args)
    if on_zbook(ctx.session_id) then
      local r, err = rex.exec{ REX, "-S", "zbook2026", "do", "unix_tab", "-s", ctx.session_id }
      if not r then error("unix_tab: " .. tostring(err)) end
      if not r.ok then error("unix_tab: " .. r.stderr .. r.stdout) end
      return
    end
    return rex.call("session.new_window", {
      session_id = ctx.session_id,
      layout = { block = { flavor = "com.superlogical.terminal.shell",
        options = { cwd = os.getenv("HOME") } } },
    })
  end,
}

rex.bind("ctrl+cmd+t", "unix_tab")
