-- OpenMap - Disable Waypoints
--
-- This addon intentionally changes only OpenMap's worldmap module.  It never
-- hooks or replaces C_Map, C_SuperTrack, or any other Blizzard navigation API.

local ADDON_NAME = ...
local installed = false

local function NoWaypoint()
	-- OpenMap's private RefreshWaypoint clears its own waypoint pin set before it
	-- asks this public module method for a point.  Returning nil therefore clears
	-- an existing OpenMap waypoint pin and prevents it from being redrawn on map,
	-- tracking, and zone refreshes.
	return nil
end

local function NoOperation()
	-- Deliberately empty: OpenMap's own waypoint actions are disabled.  Blizzard
	-- and Map Pin Enhanced retain their APIs and event handlers unchanged.
end

local function Install()
	if installed then return true end

	local namespace = _G.OpenMap
	if type(namespace) ~= "table" or type(namespace.GetModule) ~= "function" then
		return false
	end

	local ok, module = pcall(namespace.GetModule, namespace, "worldmap")
	if not ok or type(module) ~= "table" or type(module.db) ~= "table" then
		return false
	end

	-- Do not persist OpenMap setting changes.  WorldMap.lua treats
	-- ctrlClickPin=false as a request to leave Ctrl-click to the game or another
	-- addon, and gamePin=true keeps Blizzard's map-pin button out of OpenMap's
	-- pin mode.  The backing saved variables retain the user's original values,
	-- so disabling this addon restores normal OpenMap behavior after /reload.
	local settings = module.db
	local proxy = {}
	setmetatable(proxy, {
		__index = function(_, key)
			if key == "ctrlClickPin" then return false end
			if key == "gamePin" then return true end
			return settings[key]
		end,
		__newindex = function(_, key, value)
			-- Preserve all unrelated OpenMap settings if its UI or another module
			-- writes through module.db while this compatibility addon is enabled.
			settings[key] = value
		end,
	})
	module.db = proxy

	-- Map/Nav.lua calls module.WaypointPoint from its private refresh routine.
	-- This override causes that routine to clear, rather than redraw, OpenMap's
	-- private waypoint pin set whenever tracking or the map refreshes.
	module.WaypointPoint = NoWaypoint

	-- These are OpenMap's public entry points for its own waypoint state.  Keep
	-- its pin button and menu from creating, tracking, clearing, or managing an
	-- OpenMap waypoint.  Do not override C_Map/C_SuperTrack: other addons keep
	-- full access to Blizzard's underlying waypoint functionality.
	module.DropWaypoint = NoOperation
	module.TrackPoint = NoOperation
	module.ClearPin = NoOperation
	module.SetPinMode = NoOperation
	module.PinMode = function() return false end

	installed = true
	return true
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event)
	if installed then
		self:UnregisterAllEvents()
		return
	end

	-- OpenMap initializes its modules at PLAYER_LOGIN.  Deferring one frame
	-- avoids ordering assumptions without using a recurring ticker or polling.
	if C_Timer and C_Timer.After then
		C_Timer.After(0, function()
			if Install() then frame:UnregisterAllEvents() end
		end)
	else
		if Install() then self:UnregisterAllEvents() end
	end
end)
