local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Better XP bar: Blizzard's experience and reputation bars
-- (StatusTrackingBarManager: the main container has experience, the second
-- one reputation; at max level reputation moves to the main one).
--   Width: only the bars inside each container and its frame art get
--   narrower, centred. The containers keep their size: Blizzard lays the
--   action bars out around them, and changing that from here would taint it.
--   Unified Bar: while both show, the second one's bars go invisible (not
--   hidden: the layout stays as it is) and its reputation bar sits over the
--   main one; a right click switches which of the two shows. Each container
--   keeps updating its own bar as Blizzard has it. Back to experience at
--   every login.
--------------------------------------------------------------------------------

local VAR_XP = "SETGO_TWEAK_XPBAR"
local VAR_XP_WIDTH = "SETGO_TWEAK_XPBAR_WIDTH"
local VAR_XP_UNIFIED = "SETGO_TWEAK_XPBAR_UNIFIED"
local XP_MIN, XP_MAX, XP_STEP = 0.8, 1, 0.01
local showRep = false
local xpHooked = false
local xpQueued = false

local function Enum_()
	return StatusTrackingBarInfo and StatusTrackingBarInfo.BarsEnum
end

local function Containers()
	local m = StatusTrackingBarManager
	return m and m.MainStatusTrackingBarContainer, m and m.SecondaryStatusTrackingBarContainer
end

local function XPWidth()
	if not On(VAR_XP) then
		return 1
	end
	local w = Value(VAR_XP_WIDTH, 1)
	return math.max(XP_MIN, math.min(XP_MAX, w))
end

-- Each bar as Blizzard placed it in its container (its anchor and width,
-- read the first time): only the width changes, and the bar moves right by
-- half of what it lost, so it stays centred. rel: the container it is
-- drawn against (the main one, for the Unified Bar's reputation bar).
local function BarBase(bar)
	if not bar.sgBase then
		local point, relTo, relPoint, x, y = bar:GetPoint(1)
		local w = bar:GetWidth()
		if not (point and w and w > 0) then
			return nil
		end
		bar.sgBase = { point = point, relPoint = relPoint, x = x or 0, y = y or 0, w = w, home = relTo }
	end
	return bar.sgBase
end

local function PlaceBar(bar, c, pct)
	local b = BarBase(bar)
	if not b then
		return
	end
	local w = b.w * pct
	bar:SetWidth(w)
	if bar.StatusBar then
		bar.StatusBar:SetWidth(w)
	end
	-- against its own container, or the one it is shown over
	local rel = c
	if b.home and b.home ~= bar:GetParent() and c == bar:GetParent() then
		rel = b.home
	end
	bar:ClearAllPoints()
	bar:SetPoint(b.point, rel, b.relPoint, b.x + (b.w - w) / 2, b.y)
end

-- the frame art: narrower, sliced so its ends keep their shape. It keeps
-- Blizzard's own anchor (only its width changes), so it stays exactly
-- where it was against the bar; an anchor on one side only (it would not
-- stay centred) is replaced by its top edge, in whole pixels.
local function PlaceFrameArt(c, pct)
	local tex = c.BarFrameTexture
	if not tex then
		return
	end
	if not tex.sgBase then
		local w, h = tex:GetWidth(), tex:GetHeight()
		if not (w and w > 0) then
			return
		end
		local points = {}
		for i = 1, tex:GetNumPoints() do
			points[i] = { tex:GetPoint(i) }
		end
		local base = { w = w, h = h, points = points }
		-- one centred anchor keeps the art centred as it narrows
		local p1 = points[1] and points[1][1]
		base.keep = #points == 1 and (p1 == "CENTER" or p1 == "TOP" or p1 == "BOTTOM")
		if not base.keep then
			local tx = tex:GetCenter()
			local cx = c:GetCenter()
			local top, ctop = tex:GetTop(), c:GetTop()
			if not (tx and cx and top and ctop) then
				return
			end
			base.x = math.floor(tx - cx + 0.5)
			base.top = math.floor(top - ctop + 0.5)
		end
		tex.sgBase = base
	end
	local b = tex.sgBase
	if pct < 1 and not tex.sgSliced and tex.SetTextureSliceMargins then
		tex.sgSliced = pcall(tex.SetTextureSliceMargins, tex, 24, 0, 24, 0)
		if tex.sgSliced and tex.SetTextureSliceMode then
			pcall(tex.SetTextureSliceMode, tex, 0)
		end
	end
	if b.keep then
		-- Blizzard's anchor, as it was
		tex:ClearAllPoints()
		for _, pt in ipairs(b.points) do
			tex:SetPoint(unpack(pt))
		end
	elseif pct < 1 or #b.points == 0 then
		tex:ClearAllPoints()
		tex:SetPoint("TOP", c, "TOP", b.x, b.top)
	else
		-- full width: Blizzard's anchors back
		tex:ClearAllPoints()
		for _, pt in ipairs(b.points) do
			tex:SetPoint(unpack(pt))
		end
	end
	tex:SetSize(b.w * pct, b.h)
end

-- The dividers this client draws over the bars: small frames of one
-- texture, anchored to the container's left at fixed places. Their places
-- are scaled around the container's middle, as the bars are.
local function PlaceDividers(c, pct)
	local cw = c:GetWidth()
	if not (cw and cw > 0) then
		return
	end
	local isBar = {}
	for _, bar in pairs(c.bars or {}) do
		isBar[bar] = true
	end
	for _, f in ipairs({ c:GetChildren() }) do
		if not isBar[f] and f ~= c.Selection and f:GetNumChildren() == 0 and f:GetNumRegions() == 1 then
			if not f.sgX then
				local point, rel, relPoint, x, y = f:GetPoint(1)
				if point == "LEFT" and rel == c and relPoint == "LEFT" then
					f.sgX, f.sgY = x or 0, y or 0
				end
			end
			if f.sgX then
				f:ClearAllPoints()
				f:SetPoint("LEFT", c, "LEFT", cw / 2 + (f.sgX - cw / 2) * pct, f.sgY)
			end
		end
	end
end

local function ShowBar(bar, on)
	bar:SetAlpha(on and 1 or 0)
	bar:EnableMouse(on)
end

-- the bar a container shows: Blizzard's index, read from the container,
-- its own method, or the bar shown (clients differ)
local function ShownIndex(c)
	if c.shownBarIndex ~= nil then
		return c.shownBarIndex
	end
	local shown
	if c.GetShownBar then
		local ok, bar = pcall(c.GetShownBar, c)
		shown = ok and bar or nil
	end
	for index, bar in pairs(c.bars or {}) do
		if (shown and bar == shown) or (not shown and bar:IsShown()) then
			return index
		end
	end
end

-- While one container shows experience and the other reputation (either
-- way round: the clients differ): the main container's bar, the second
-- one's, and the main one's index. nil otherwise.
local function Pair()
	local E = Enum_()
	local main, second = Containers()
	if not (E and main and second and On(VAR_XP) and On(VAR_XP_UNIFIED) and second:IsShown()) then
		return nil
	end
	local mi, si = ShownIndex(main), ShownIndex(second)
	if (mi == E.Experience and si == E.Reputation) or (mi == E.Reputation and si == E.Experience) then
		return main.bars[mi], second.bars[si], mi
	end
end

local function UnifiedActive()
	return Pair() ~= nil
end

local HookXP

-- the right click: our own invisible button over the main bar (the bars
-- don't take the mouse on every client). It passes the mouse over on to
-- the bar showing, for its tooltip and text.
local catcher
local function VisibleBar()
	local mainBar, otherBar = Pair()
	if not mainBar then
		return nil
	end
	return mainBar:GetAlpha() > 0 and mainBar or otherBar
end

local function Catcher(main)
	if catcher then
		return catcher
	end
	catcher = CreateFrame("Button", nil, main)
	catcher:SetAllPoints(main)
	catcher:SetFrameStrata("MEDIUM")
	catcher:SetFrameLevel(main:GetFrameLevel() + 20)
	catcher:RegisterForClicks("RightButtonUp")
	-- left clicks go on to the bar. Blizzard blocks this call in combat,
	-- so then it waits for combat to end
	if catcher.SetPassThroughButtons then
		local function PassLeft()
			pcall(catcher.SetPassThroughButtons, catcher, "LeftButton")
		end
		if InCombatLockdown() then
			local wait = CreateFrame("Frame")
			wait:RegisterEvent("PLAYER_REGEN_ENABLED")
			wait:SetScript("OnEvent", function(self)
				self:UnregisterAllEvents()
				PassLeft()
			end)
		else
			PassLeft()
		end
	end
	catcher:SetScript("OnClick", function(self)
		if UnifiedActive() then
			local bar = VisibleBar()
			local leave = bar and bar:GetScript("OnLeave")
			if leave then
				pcall(leave, bar)
			end
			showRep = not showRep
			Try(ns.ApplyXPBarNow)
			bar = VisibleBar()
			local enter = bar and bar:GetScript("OnEnter")
			if enter and self:IsMouseOver() then
				pcall(enter, bar)
			end
		end
	end)
	catcher:SetScript("OnEnter", function()
		local bar = VisibleBar()
		local enter = bar and bar:GetScript("OnEnter")
		if enter then
			pcall(enter, bar)
		end
	end)
	catcher:SetScript("OnLeave", function()
		local bar = VisibleBar()
		local leave = bar and bar:GetScript("OnLeave")
		if leave then
			pcall(leave, bar)
		elseif GameTooltip then
			GameTooltip:Hide()
		end
	end)
	catcher:Hide()
	return catcher
end

local function ApplyXPBar()
	local E = Enum_()
	local main, second = Containers()
	if not (E and main and second and main.bars and second.bars) then
		return
	end
	local on = On(VAR_XP)
	if not on and not xpHooked then
		-- never touched: Blizzard's own look stays
		return
	end
	HookXP()
	local pct = XPWidth()
	-- what the Unified Bar made invisible besides the bars (this client's
	-- dividers): back as it was
	for _, f in ipairs({ second:GetChildren() }) do
		if f.sgAlpha then
			f:SetAlpha(f.sgAlpha)
			f.sgAlpha = nil
		end
	end
	for _, c in ipairs({ main, second }) do
		for _, bar in pairs(c.bars) do
			-- its own size back (the Unified Bar scales the second one)
			if bar:GetScale() ~= 1 then
				bar:SetScale(1)
			end
			PlaceBar(bar, c, pct)
			ShowBar(bar, true)
		end
		PlaceFrameArt(c, pct)
		Try(PlaceDividers, c, pct)
		if c.BarFrameTexture then
			c.BarFrameTexture:SetAlpha(1)
		end
		Try(c.UpdateBarTick, c)
	end
	local mainBar, otherBar, mi = Pair()
	if mainBar and otherBar then
		-- the second container: nothing of it shows
		for _, bar in pairs(second.bars) do
			ShowBar(bar, false)
		end
		if second.BarFrameTexture then
			second.BarFrameTexture:SetAlpha(0)
		end
		-- and the rest of what it draws (this client adds dividers of its
		-- own), but Edit Mode's selection
		local isBar = {}
		for _, bar in pairs(second.bars) do
			isBar[bar] = true
		end
		for _, f in ipairs({ second:GetChildren() }) do
			if not isBar[f] and f ~= second.Selection then
				f.sgAlpha = f:GetAlpha()
				f:SetAlpha(0)
			end
		end
		-- its bar over the main one; experience or reputation shows
		-- at the main bar's size and place, whatever size Edit Mode gives
		-- the second container
		local me, se = main:GetEffectiveScale(), second:GetEffectiveScale()
		if me and se and se > 0 then
			otherBar:SetScale(me / se)
		end
		local mb = BarBase(mainBar)
		if mb then
			local w = mb.w * pct
			otherBar:SetWidth(w)
			if otherBar.StatusBar then
				otherBar.StatusBar:SetWidth(w)
			end
			if otherBar.sgBase then
				otherBar.sgBase.home = otherBar.sgBase.home or second
			end
			otherBar:ClearAllPoints()
			otherBar:SetPoint(mb.point, main, mb.relPoint, mb.x + (mb.w - w) / 2, mb.y)
		else
			PlaceBar(otherBar, main, pct)
		end
		otherBar:SetFrameLevel(math.max(mainBar:GetFrameLevel(), 1) + 1)
		local mainIsRep = mi == E.Reputation
		local showMain = showRep == mainIsRep
		ShowBar(mainBar, showMain)
		ShowBar(otherBar, not showMain)
		Catcher(main):Show()
	elseif catcher then
		catcher:Hide()
	end
end
ns.ApplyXPBarNow = ApplyXPBar

local function QueueXP()
	if xpQueued then
		return
	end
	xpQueued = true
	C_Timer.After(0, function()
		xpQueued = false
		Try(ApplyXPBar)
	end)
end

HookXP = function()
	if xpHooked then
		return
	end
	xpHooked = true
	local main, second = Containers()
	if StatusTrackingBarManager and StatusTrackingBarManager.UpdateBarsShown then
		hooksecurefunc(StatusTrackingBarManager, "UpdateBarsShown", QueueXP)
	end
	for _, c in ipairs({ main, second }) do
		if type(c.ApplyPendingBarToShow) == "function" then
			hooksecurefunc(c, "ApplyPendingBarToShow", QueueXP)
		end
		c:HookScript("OnShow", QueueXP)
		c:HookScript("OnHide", QueueXP)
	end
end

-- for the page and the other UI Tweaks files
TW.ApplyXPBar = ApplyXPBar
TW.VAR_XP = VAR_XP
TW.VAR_XP_WIDTH = VAR_XP_WIDTH
TW.VAR_XP_UNIFIED = VAR_XP_UNIFIED
TW.XP_MIN = XP_MIN
TW.XP_MAX = XP_MAX
TW.XP_STEP = XP_STEP

-- the page's boxes: the experience bar first again
function TW.ResetRep()
	showRep = false
end
