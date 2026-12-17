local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Action bar 1's art on Blizzard's bars 2 to 8 (ns.Art, shared with
-- Fetch!). Textures and plain frames only, out of combat; follows each
-- bar's Edit Mode layout (hooked after Blizzard lays it out). Off: the
-- buttons look as Blizzard draws these bars (no slot art, the wider frame).
--------------------------------------------------------------------------------

local BARS = {
	{ n = 2, frame = "MultiBarBottomLeft" },
	{ n = 3, frame = "MultiBarBottomRight" },
	{ n = 4, frame = "MultiBarRight" },
	{ n = 5, frame = "MultiBarLeft" },
	{ n = 6, frame = "MultiBar5" },
	{ n = 7, frame = "MultiBar6" },
	{ n = 8, frame = "MultiBar7" },
}
local function BarVar(n)
	return "SETGO_TWEAK_BARART_" .. n
end

local art = {} -- [bar frame] = { n, frame (texture), dividers = {}, on }
local queued = {}

local function SetButtonLook(b, on)
	if not (b.SlotArt and b.SlotBackground) then
		return
	end
	b.SlotArt:SetShown(on)
	b.SlotBackground:SetShown(not on)
	-- the border bar 1 has, or the one the other bars have (as Blizzard's
	-- UpdateButtonArt sets them)
	local normal = on and "UI-HUD-ActionBar-IconFrame" or "UI-HUD-ActionBar-IconFrame-AddRow"
	local pushed = on and "UI-HUD-ActionBar-IconFrame-Down" or "UI-HUD-ActionBar-IconFrame-AddRow-Down"
	local w, h = 46, 45
	if not on then
		w, h = 51, 51
	end
	if Art.AtlasExists(normal) and b.SetNormalAtlas and b.NormalTexture then
		Try(b.SetNormalAtlas, b, normal)
		b.NormalTexture:SetDrawLayer("OVERLAY")
		b.NormalTexture:SetSize(w, h)
	end
	if Art.AtlasExists(pushed) and b.SetPushedAtlas and b.PushedTexture then
		Try(b.SetPushedAtlas, b, pushed)
		b.PushedTexture:SetDrawLayer("OVERLAY")
		b.PushedTexture:SetSize(w, h)
	end
end

local function ButtonScale(bar)
	local b = bar.actionButtons and bar.actionButtons[1]
	local c = b and b.container
	return c and tonumber(c:GetScale()) or 1
end

-- the dividers as bar 1 has them: one row, the smallest padding, between
-- buttons shown side by side
local function Dividers(bar, st, on)
	local keep = {}
	local rows = tonumber(bar.numRows) or 1
	local pad = tonumber(bar.buttonPadding) or Art.MIN_SPACING
	local min = tonumber(bar.minButtonPadding) or Art.MIN_SPACING
	if on and rows <= 1 and pad <= min then
		local side = bar.isHorizontal == false and "TOP" or "LEFT"
		local scale = ButtonScale(bar)
		local lastShown = false
		for i, b in ipairs(bar.actionButtons or {}) do
			if b:IsShown() then
				if lastShown then
					local d = Art.PlaceDivider(st.dividers, bar, i, b, side)
					if d then
						d:SetScale(scale)
						keep[d] = true
					end
				end
				lastShown = true
			else
				lastShown = false
			end
		end
	end
	Art.HideAll(st.dividers, keep)
end

local HookBar

local function ApplyBar(bar, n)
	if InCombatLockdown() then
		TW.pendingCombat = true
		return
	end
	local on = On(BarVar(n))
	local st = art[bar]
	if not st then
		if not on then
			-- never touched: Blizzard's own look stays
			return
		end
		st = { n = n, dividers = {} }
		st.frame = Art.FrameTexture(bar)
		art[bar] = st
		HookBar(bar, st)
	end
	if st.frame then
		st.frame:SetScale(ButtonScale(bar))
		st.frame:SetShown(on)
	end
	if on or st.on then
		for _, b in ipairs(bar.actionButtons or {}) do
			SetButtonLook(b, on)
		end
	end
	st.on = on
	Dividers(bar, st, on)
end

-- once per frame at most, after Blizzard is done laying the bar out
local function Queue(bar)
	local st = art[bar]
	if not st or queued[bar] then
		return
	end
	queued[bar] = true
	C_Timer.After(0, function()
		queued[bar] = nil
		Try(ApplyBar, bar, st.n)
	end)
end

HookBar = function(bar, st)
	local function Again()
		Queue(bar)
	end
	for _, method in ipairs({ "UpdateGridLayout", "UpdateShownButtons", "UpdateSystemSettingIconSize", "UpdateSystemSettingIconPadding" }) do
		if type(bar[method]) == "function" then
			hooksecurefunc(bar, method, Again)
		end
	end
	bar:HookScript("OnShow", Again)
	for _, b in ipairs(bar.actionButtons or {}) do
		-- empty buttons come and go (dragging, the grid)
		b:HookScript("OnShow", Again)
		b:HookScript("OnHide", Again)
		-- Blizzard redrawing the button puts its own look back
		if type(b.UpdateButtonArt) == "function" then
			hooksecurefunc(b, "UpdateButtonArt", function(self)
				if st.on then
					SetButtonLook(self, true)
				end
			end)
		end
	end
end

local function ApplyBars()
	for _, def in ipairs(BARS) do
		local bar = _G[def.frame]
		if bar and bar.actionButtons then
			Try(ApplyBar, bar, def.n)
		end
	end
end

-- for the page and the other UI Tweaks files
TW.ApplyBars = ApplyBars
TW.BarVar = BarVar
TW.BARS = BARS
