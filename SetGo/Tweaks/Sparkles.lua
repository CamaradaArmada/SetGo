local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Quest item sparkles: one hidden setting the graphics presets put back to
-- 0, so it is set again when they change it. Out of combat. Switching it
-- off writes 0 once (only if SetGo! turned it on); the sparkles stay until
-- the game restarts.
--------------------------------------------------------------------------------

local SPARKLE_CVAR = "outlineModeShowLootEffectWhenDisabled"
local SPARKLE_WATCH = {
	graphicsquality = true,
	raidgraphicsquality = true,
	[SPARKLE_CVAR:lower()] = true,
}
local VAR_SPARKLES = "SETGO_TWEAK_SPARKLES"
local sparklesShown = false
local writing = false

local function SparkleCVarExists()
	return C_CVar and C_CVar.GetCVar and C_CVar.GetCVar(SPARKLE_CVAR) ~= nil
end

local function WriteSparkles(value)
	if C_CVar.GetCVar(SPARKLE_CVAR) == value then
		return
	end
	writing = true
	Try(C_CVar.SetCVar, SPARKLE_CVAR, value)
	writing = false
end

-- byPlayer: the box was clicked (the restart note)
local function ApplySparkles(byPlayer)
	if not SparkleCVarExists() then
		return
	end
	if InCombatLockdown() then
		TW.pendingCombat = true
		return
	end
	if On(VAR_SPARKLES) then
		WriteSparkles("1")
		ns.db.tweakSparkles = true
		sparklesShown = true
	elseif ns.db.tweakSparkles then
		-- only what SetGo! turned on is turned off
		ns.db.tweakSparkles = nil
		WriteSparkles("0")
		if sparklesShown and byPlayer then
			ns.Print(T.SPARKLES_RESTART)
		end
	end
end

-- at login, once the graphics settle; and again when the graphics presets
-- put it back
local sparkleEvents = CreateFrame("Frame")
sparkleEvents:RegisterEvent("PLAYER_LOGIN")
pcall(sparkleEvents.RegisterEvent, sparkleEvents, "CVAR_UPDATE")
sparkleEvents:SetScript("OnEvent", function(self, event, arg1)
	if event == "PLAYER_LOGIN" then
		C_Timer.After(5, function()
			Try(ApplySparkles)
		end)
	elseif not writing and ns.db and type(arg1) == "string" and SPARKLE_WATCH[arg1:lower()]
		and On(VAR_SPARKLES) then
		C_Timer.After(1, function()
			Try(ApplySparkles)
		end)
	end
end)

-- for the page and the other UI Tweaks files
TW.ApplySparkles = ApplySparkles
TW.SparkleCVarExists = SparkleCVarExists
TW.VAR_SPARKLES = VAR_SPARKLES
