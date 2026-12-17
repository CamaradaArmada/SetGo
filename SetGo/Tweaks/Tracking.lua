local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Tracking button: a minimap button like the other addons' (on the edge,
-- dragged around it), shaped as they are. Only while the character has a
-- tracking skill. Its icon: the one on, in colour; else the last one used
-- (SetGoCharDB.tracking, per character), in grey.
--   Left click: Blizzard's secure button casts it, or cancels its buff (as a
--   right click on the buff does), in combat too. What it does is set out of
--   combat only; a change during combat is caught up when it ends.
--   Right click: a menu to choose which one (out of combat; a menu can't
--   cast, so the left click then turns it on).
--------------------------------------------------------------------------------

local VAR_TRACK = "SETGO_TWEAK_TRACKING"
-- the tracking skills, as spell IDs (the ones this character knows show)
local TRACKING = {
	2383, -- Find Herbs
	2580, -- Find Minerals
	2481, -- Find Treasure
	1494, -- Track Beasts
	19883, -- Track Humanoids (hunter)
	5225, -- Track Humanoids (druid)
	19884, -- Track Undead
	19885, -- Track Hidden
	19880, -- Track Elementals
	19878, -- Track Demons
	19882, -- Track Giants
	19879, -- Track Dragonkin
	5502, -- Sense Undead
	5500, -- Sense Demons
	43308, -- Find Fish
}

local trackButton
local trackPending = false
local PlaceTrackButton

local function SpellName(id)
	if C_Spell and C_Spell.GetSpellInfo then
		local info = C_Spell.GetSpellInfo(id)
		if info then
			return info.name, info.iconID
		end
	end
end

local function Knows(id)
	if IsPlayerSpell then
		return IsPlayerSpell(id) == true
	end
	return IsSpellKnown and IsSpellKnown(id) == true
end

-- { { id, name, icon } } the character knows
local function KnownTracking()
	local list = {}
	for _, id in ipairs(TRACKING) do
		if Knows(id) then
			local name, icon = SpellName(id)
			if name then
				list[#list + 1] = { id = id, name = name, icon = icon }
			end
		end
	end
	return list
end

local function ActiveTracking(list)
	if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then
		return nil
	end
	for _, t in ipairs(list) do
		if C_UnitAuras.GetPlayerAuraBySpellID(t.id) then
			return t
		end
	end
end

-- the one the left click uses: the one chosen in the menu (or last turned
-- on elsewhere), else the one on, else the first
local function Chosen(list, active)
	local last = ns.charDB and tonumber(ns.charDB.tracking)
	for _, t in ipairs(list) do
		if t.id == last then
			return t
		end
	end
	return active or list[1]
end

-- the one on when last looked: one turned on elsewhere (the spellbook, a
-- macro) becomes the chosen one; the menu's choice stands otherwise
local seenActive

local function UpdateTrack()
	local b = trackButton
	if not b then
		return
	end
	-- in combat the game doesn't always say which tracking is on: the icon
	-- stays as it was and catches up when combat ends
	if InCombatLockdown() then
		trackPending = true
		return
	end
	local list = KnownTracking()
	local active = ActiveTracking(list)
	local activeID = active and active.id or nil
	if activeID and activeID ~= seenActive and ns.charDB then
		ns.charDB.tracking = activeID
	end
	seenActive = activeID
	local t = Chosen(list, active)
	-- on: the chosen one is the one on
	local on = t and active and t.id == active.id
	b.current, b.active = t, on and active or nil
	if t then
		b.icon:SetTexture(t.icon)
		b.icon:SetDesaturated(not on)
		b.icon:SetVertexColor(on and 1 or 0.7, on and 1 or 0.7, on and 1 or 0.7)
	end
	if InCombatLockdown() then
		trackPending = true
		return
	end
	local show = On(VAR_TRACK) and t ~= nil
	if show then
		if on then
			b:SetAttribute("type1", "cancelaura")
			b:SetAttribute("unit1", "player")
			b:SetAttribute("spell1", active.name)
		else
			-- casting it replaces the one on, if another is
			b:SetAttribute("type1", "spell")
			b:SetAttribute("unit1", nil)
			b:SetAttribute("spell1", t.name)
		end
	end
	b:SetShown(show)
end

local function TrackTooltip(self)
	local t = self.current
	if not t then
		return
	end
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	GameTooltip:SetText(t.name, 1, 1, 1)
	if not self.active then
		GameTooltip:AddLine(T.TRACK_OFF, 0.6, 0.6, 0.6)
	end
	GameTooltip:AddLine(T.TRACK_HINT_TOGGLE, 0.8, 0.8, 0.8)
	GameTooltip:AddLine(T.TRACK_HINT_CHOOSE, 0.8, 0.8, 0.8)
	GameTooltip:Show()
end

local function TrackMenu(self)
	if InCombatLockdown() then
		ns.Print(T.TRACK_COMBAT)
		return
	end
	if not (MenuUtil and MenuUtil.CreateContextMenu) then
		return
	end
	local list = KnownTracking()
	MenuUtil.CreateContextMenu(self, function(_, root)
		for _, t in ipairs(list) do
			local function IsSelected()
				return self.current and self.current.id == t.id
			end
			local function SetSelected()
				ns.charDB.tracking = t.id
				UpdateTrack()
			end
			-- the skill's icon in its name, as Blizzard's menus show them
			local label = t.icon and ("|T" .. t.icon .. ":16:16:0:0|t " .. t.name) or t.name
			root:CreateRadio(label, IsSelected, SetSelected)
		end
	end)
end

-- Where it sits on the minimap's edge: an angle (SetGoDB.trackingAngle,
-- for the account), round or square minimap, as the other minimap buttons
local TRACK_ANGLE = 200
local SQUARE = { SQUARE = true, CORNER = true }
--------------------------------------------------------------------------------
-- As the minimap's day and night indicator, when there is one (a frame of
-- MinimapCluster.MinimapContainer with no name: the sun or the moon,
-- UI-HUD-Minimap-DayCycle, under a gold ring, UI-HUD-Minimap-Frame-Cycle,
-- 42 wide): the same ring at the same size, with the tracking icon cut round
-- where the sun is. It sits opposite the sun, as far left of the minimap's
-- middle as the sun is right of it, at the same height, until it is moved:
-- unlocked (its menu), dragged or with the arrow keys over it (1 pixel,
-- Shift: 5). Kept in SetGoDB.trackerAt, from the minimap's middle, in the
-- indicator's pixels; locking it again prints the numbers.
-- TUNE: in the indicator's pixels (its ring is 42 wide, its sun 33).
--------------------------------------------------------------------------------
local TUNE = {
	SIZE = 42, -- the ring
	ICON_SIZE = 33, -- the icon, where the sun is
	ICON_X = 0,
	ICON_Y = 0,
}
local RING_ATLAS = "UI-HUD-Minimap-Frame-Cycle"

-- the day and night indicator: the frame whose ring is RING_ATLAS
local cycleFrame
local function Cycle()
	if cycleFrame then
		return cycleFrame
	end
	local container = MinimapCluster and MinimapCluster.MinimapContainer
	if not (container and container.GetChildren) then
		return nil
	end
	for _, f in ipairs({ container:GetChildren() }) do
		for _, r in ipairs({ Try(f.GetRegions, f) }) do
			local atlas = r.GetAtlas and Try(r.GetAtlas, r)
			if type(atlas) == "string" and atlas:lower() == RING_ATLAS:lower() then
				cycleFrame = f
				return f
			end
		end
	end
	return nil
end

local function HasAtlas(atlas)
	return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) ~= nil
end

-- the button as the day and night indicator (or back to a minimap button's
-- look)
local function TrackArt(b, byCycle)
	if byCycle and HasAtlas(RING_ATLAS) then
		local u = 31 / TUNE.SIZE -- the button's units for one of the indicator's pixels
		b.ring:SetAtlas(RING_ATLAS)
		b.ring:SetAllPoints()
		b.ring:Show()
		b.background:Hide()
		b.border:Hide()
		b.icon:ClearAllPoints()
		b.icon:SetPoint("CENTER", b, "CENTER", TUNE.ICON_X * u, TUNE.ICON_Y * u)
		b.icon:SetSize(TUNE.ICON_SIZE * u, TUNE.ICON_SIZE * u)
		b.icon:SetTexCoord(0, 1, 0, 1)
		if b.iconMask and not b.masked then
			b.icon:AddMaskTexture(b.iconMask)
			b.masked = true
		end
		local hl = b:GetHighlightTexture()
		hl:ClearAllPoints()
		hl:SetPoint("CENTER", b.icon, "CENTER")
		hl:SetSize(TUNE.ICON_SIZE * u, TUNE.ICON_SIZE * u)
	else
		b.ring:Hide()
		b.background:Show()
		b.border:Show()
		b.icon:ClearAllPoints()
		b.icon:SetPoint("CENTER")
		b.icon:SetSize(18, 18)
		b.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
		if b.iconMask and b.masked then
			b.icon:RemoveMaskTexture(b.iconMask)
			b.masked = nil
		end
		local hl = b:GetHighlightTexture()
		hl:ClearAllPoints()
		hl:SetAllPoints()
	end
end

PlaceTrackButton = function(b)
	if InCombatLockdown() then
		return
	end
	local cycle = Cycle()
	-- both values (an "and" chain would keep only the first)
	local cx, cy, mx, my
	if cycle then
		cx, cy = cycle:GetCenter()
	end
	mx, my = Minimap:GetCenter()
	if cycle and cx and cy and mx and my then
		-- the ring's size on screen, whatever the minimap's own scale
		local ce = cycle:GetEffectiveScale()
		local pe = b:GetParent():GetEffectiveScale()
		local me = Minimap:GetEffectiveScale()
		b.byClock = true
		b:SetScale((TUNE.SIZE * ce) / (31 * pe))
		-- from the minimap's middle, in the indicator's pixels: where the
		-- player put it, else opposite the indicator
		-- (it no longer moves: a spot kept from before is forgotten)
		if ns.db then
			ns.db.trackerAt = nil
		end
		local x = -(cx * ce - mx * me) / ce
		local y = (cy * ce - my * me) / ce
		-- offsets in the button's own units
		local k = ce / b:GetEffectiveScale()
		b:ClearAllPoints()
		b:SetPoint("CENTER", Minimap, "CENTER", x * k, y * k)
		TrackArt(b, true)
		return
	end
	TrackArt(b, false)
	b.byClock = nil
	b:SetScale(1)
	local angle = tonumber(ns.db and ns.db.trackingAngle) or TRACK_ANGLE
	local rad = math.rad(angle)
	local x, y = math.cos(rad), math.sin(rad)
	local w = (Minimap:GetWidth() / 2) + 5
	local h = (Minimap:GetHeight() / 2) + 5
	local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
	if SQUARE[shape] or (type(shape) == "string" and shape:find("^SIDE")) then
		-- along the square's edge
		local diag = math.sqrt(2)
		x = math.max(-1, math.min(x * diag, 1))
		y = math.max(-1, math.min(y * diag, 1))
	end
	b:ClearAllPoints()
	b:SetPoint("CENTER", Minimap, "CENTER", x * w, y * h)
end

local function MakeTrackButton()
	if trackButton or not Minimap then
		return trackButton
	end
	-- no global name: minimap button collectors (Leatrix Plus's button bag)
	-- take named buttons into their bag, hide them for good and click a copy,
	-- which can't cast. SetGo.trackButton for the author's tools.
	local b = CreateFrame("Button", nil, Minimap, "SecureActionButtonTemplate")
	ns.trackButton = b
	b:SetSize(31, 31)
	b:SetFrameStrata("MEDIUM")
	b:SetFrameLevel(Minimap:GetFrameLevel() + 8)
	-- down and up: Blizzard's secure buttons act on one or the other, as the
	-- player's "cast on key down" option says
	b:RegisterForClicks("AnyUp", "AnyDown")
	-- it acts when the mouse button is released, whatever the game's "cast
	-- on key down" option says
	b:SetAttribute("useOnKeyDown", false)
	b:SetHighlightTexture(136477) -- Interface\Minimap\UI-Minimap-ZoomButton-Highlight
	-- as the other minimap buttons draw (LibDBIcon's, Blizzard's art)
	local background = b:CreateTexture(nil, "BACKGROUND")
	background:SetTexture(136467) -- Interface\Minimap\UI-Minimap-Background
	background:SetSize(24, 24)
	background:SetPoint("CENTER")
	b.background = background
	-- as the day and night indicator: its gold ring, over the icon
	b.ring = b:CreateTexture(nil, "OVERLAY", nil, 1)
	b.ring:SetAllPoints()
	b.ring:Hide()
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetSize(18, 18)
	b.icon:SetPoint("CENTER")
	b.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
	-- the icon cut round, over the day and night art
	if b.CreateMaskTexture then
		b.iconMask = b:CreateMaskTexture()
		b.iconMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		b.iconMask:SetAllPoints(b.icon)
	end
	local border = b:CreateTexture(nil, "OVERLAY")
	border:SetTexture(136430) -- Interface\Minimap\MiniMap-TrackingBorder
	border:SetSize(50, 50)
	border:SetPoint("TOPLEFT")
	b.border = border
	-- where it was moved to before it was drawn as the day and night
	-- indicator (once): it goes opposite it
	if ns.db then
		ns.db.trackerPos = nil
		if not ns.db.trackerCycle then
			ns.db.trackerAt = nil
			ns.db.trackerCycle = true
		end
	end
	-- on the minimap's edge, dragged around it as the other addons'
	-- buttons (out of combat: a secure button can't move in combat)
	PlaceTrackButton(b)
	b:RegisterForDrag("LeftButton")
	b:SetScript("OnDragStart", function(self)
		if InCombatLockdown() then
			return
		end
		-- next to the calendar: moved freely while unlocked (its menu)
		if self.byClock then
			if self.unlocked then
				self:SetMovable(true)
				self:StartMoving()
				self.moving = true
			end
			return
		end
		self:LockHighlight()
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local px, py = GetCursorPosition()
			local scale = Minimap:GetEffectiveScale()
			if mx and px then
				ns.db.trackingAngle = math.deg(math.atan2(py / scale - my, px / scale - mx)) % 360
				PlaceTrackButton(self)
			end
		end)
	end)
	b:SetScript("OnDragStop", function(self)
		if self.moving then
			self.moving = nil
			self:StopMovingOrSizing()
			-- kept from the minimap's middle, in the day and night
			-- indicator's pixels (for the account), and placed from it again
			local cycle = Cycle()
			local bx, by = self:GetCenter()
			local mx, my = Minimap:GetCenter()
			if cycle and bx and mx then
				local ce, be, me = cycle:GetEffectiveScale(), self:GetEffectiveScale(), Minimap:GetEffectiveScale()
				ns.db.trackerAt = {
					x = (bx * be - mx * me) / ce,
					y = (by * be - my * me) / ce,
				}
			end
			PlaceTrackButton(self)
			return
		end
		self:SetScript("OnUpdate", nil)
		self:UnlockHighlight()
	end)
	-- unlocked: the arrow keys move it, 1 of the day and night button's
	-- pixels a press (Shift: 5), while the mouse is over it. The keys are
	-- bound only then (override bindings, out of combat), so they and every
	-- other key work as usual the rest of the time.
	local nudge = CreateFrame("Button", "SetGoTrackerNudge", UIParent)
	nudge:Hide()
	nudge:SetScript("OnClick", function(_, key)
		if InCombatLockdown() or not b.unlocked then
			return
		end
		local step = IsShiftKeyDown() and 5 or 1
		local dx = (key == "LEFT" and -1) or (key == "RIGHT" and 1) or 0
		local dy = (key == "DOWN" and -1) or (key == "UP" and 1) or 0
		-- from where it is now (opposite the indicator, when never moved)
		local at = ns.db.trackerAt
		if not at then
			local cycle = Cycle()
			local bx, by = b:GetCenter()
			local mx, my = Minimap:GetCenter()
			if not (cycle and bx and mx) then
				return
			end
			local ce, be, me = cycle:GetEffectiveScale(), b:GetEffectiveScale(), Minimap:GetEffectiveScale()
			at = { x = (bx * be - mx * me) / ce, y = (by * be - my * me) / ce }
		end
		ns.db.trackerAt = { x = (tonumber(at.x) or 0) + dx * step, y = (tonumber(at.y) or 0) + dy * step }
		PlaceTrackButton(b)
	end)
	b.ArrowKeys = function(self, on)
		if InCombatLockdown() then
			return
		end
		ClearOverrideBindings(nudge)
		if on then
			for _, key in ipairs({ "UP", "DOWN", "LEFT", "RIGHT" }) do
				SetOverrideBindingClick(nudge, true, key, "SetGoTrackerNudge", key)
				SetOverrideBindingClick(nudge, true, "SHIFT-" .. key, "SetGoTrackerNudge", key)
			end
		end
	end
	b:SetScript("OnEnter", TrackTooltip)
	b:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	-- the arrow keys, while the mouse is over it (after the tooltip's own
	-- scripts, which would replace these)
	b:HookScript("OnEnter", function(self)
		if self.unlocked and self.byClock then
			self:ArrowKeys(true)
		end
	end)
	b:HookScript("OnLeave", function(self)
		self:ArrowKeys(false)
	end)
	b:HookScript("PostClick", function(self, button, down)
		if button == "RightButton" and not down then
			TrackMenu(self)
		end
	end)
	b:Hide()
	trackButton = b
	local watch = CreateFrame("Frame")
	watch:RegisterEvent("SPELLS_CHANGED")
	watch:RegisterEvent("PLAYER_REGEN_ENABLED")
	-- combat: the arrow keys go back to the game first
	watch:RegisterEvent("PLAYER_REGEN_DISABLED")
	-- the day and night button is placed after the login: placed from it again
	watch:RegisterEvent("PLAYER_ENTERING_WORLD")
	pcall(watch.RegisterEvent, watch, "EDIT_MODE_LAYOUTS_UPDATED")
	watch:RegisterUnitEvent("UNIT_AURA", "player")
	watch:SetScript("OnEvent", function(_, event)
		if event == "PLAYER_REGEN_DISABLED" then
			b:ArrowKeys(false)
			return
		end
		if event == "PLAYER_ENTERING_WORLD" or event == "EDIT_MODE_LAYOUTS_UPDATED" then
			C_Timer.After(0, function()
				if not b.moving then
					PlaceTrackButton(b)
				end
			end)
			return
		end
		if event == "PLAYER_REGEN_ENABLED" then
			if trackPending then
				trackPending = false
				Try(UpdateTrack)
			end
			return
		end
		Try(UpdateTrack)
	end)
	return b
end

local function ApplyTracking()
	if not On(VAR_TRACK) and not trackButton then
		return
	end
	if not trackButton then
		if InCombatLockdown() then
			trackPending = true
			return
		end
		MakeTrackButton()
	end
	UpdateTrack()
end

-- for the page and the other UI Tweaks files
TW.ApplyTracking = ApplyTracking
TW.VAR_TRACK = VAR_TRACK
