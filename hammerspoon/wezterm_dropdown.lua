-- WezTerm quick-switch on Option+Enter (physical keys: Win + Enter).
--
-- Acts like cmd-` for WezTerm, from anywhere:
--   - Not in WezTerm  -> jump to the last WezTerm window I used
--   - In WezTerm      -> cycle to my next WezTerm window (wraps around)
--   - Only one WezTerm window and already in it -> flip back to the window
--     I came from
--   - WezTerm not running -> launch it
--
-- All window queries/focus go through the AeroSpace CLI because it sees
-- windows on every workspace (Hammerspoon's own window list misses windows
-- AeroSpace has stashed on hidden workspaces). Focusing a window on another
-- workspace switches to it instantly — no hiding/minimizing, no flicker.

local AEROSPACE = "/opt/homebrew/bin/aerospace"
local WEZ_BUNDLE = "com.github.wez.wezterm"

local lastWezId = nil -- WezTerm window I was in most recently
local lastOtherId = nil -- non-WezTerm window I came from

local function aero(args)
	local out = hs.execute(AEROSPACE .. " " .. args)
	return (out or ""):gsub("%s+$", "")
end

local function aerospaceRunning()
	return (hs.execute("/usr/bin/pgrep -x AeroSpace") or "") ~= ""
end

-- sorted ids of all WezTerm windows on all monitors/workspaces
local function wezWindowIds()
	local ids = {}
	local out = aero("list-windows --monitor all --app-bundle-id " .. WEZ_BUNDLE
		.. " --format '%{window-id}'")
	for id in out:gmatch("%d+") do
		table.insert(ids, id)
	end
	table.sort(ids)
	return ids
end

local function contains(list, value)
	for i, v in ipairs(list) do
		if v == value then
			return i
		end
	end
	return nil
end

hs.hotkey.bind({ "alt" }, "return", function()
	if not aerospaceRunning() then
		-- without AeroSpace just do a plain app focus/launch
		hs.application.launchOrFocus("WezTerm")
		return
	end

	local ids = wezWindowIds()
	if #ids == 0 then
		hs.execute("open -na WezTerm")
		return
	end

	local focusedId = aero("list-windows --focused --format '%{window-id}'")
	local idx = contains(ids, focusedId)

	if idx then
		-- I'm in a WezTerm window
		lastWezId = focusedId
		if #ids > 1 then
			-- cycle to the next WezTerm window, cmd-` style
			local nextId = ids[(idx % #ids) + 1]
			aero("focus --window-id " .. nextId)
			lastWezId = nextId
		elseif lastOtherId then
			-- only one WezTerm window: flip back to where I came from
			aero("focus --window-id " .. lastOtherId)
		end
	else
		-- somewhere else: remember it, then jump to WezTerm
		lastOtherId = focusedId
		local target = (contains(ids, lastWezId) and lastWezId) or ids[1]
		aero("focus --window-id " .. target)
		lastWezId = target
	end
end)
