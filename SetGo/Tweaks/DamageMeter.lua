local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Damage Meter Reset Button: on Blizzard's damage meter (its main window),
-- next to the session menu, a button that clears every session through the
-- game's own C_DamageMeter.ResetAllCombatSessions. The window loads on
-- demand: placed when Blizzard_DamageMeter loads.
--------------------------------------------------------------------------------

local VAR_DMRESET = "SETGO_TWEAK_DMRESET"
local dmButton
local titleAlpha = {} -- [window] = its title bar's alpha now (below)

local function DMWindow()
	local dm = DamageMeter
	if not (dm and dm.GetPrimarySessionWindow) then
		return nil
	end
	local ok, w = pcall(dm.GetPrimarySessionWindow, dm)
	return ok and w or nil
end

local function DMResetTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_TOP")
	GameTooltip:SetText(T.DMRESET_TITLE, 1, 1, 1)
	GameTooltip:AddLine(T.DMRESET_HINT, 0.8, 0.8, 0.8, true)
	GameTooltip:Show()
end

local function MakeDMReset()
	if dmButton then
		return dmButton
	end
	local w = DMWindow()
	local menu = w and w.GetSessionDropdown and w:GetSessionDropdown()
	if not menu then
		return nil
	end
	local b = CreateFrame("Button", nil, w)
	-- the same size as the session button next to it, and its very face:
	-- each of its textures copied (atlas or file, colour, size and place),
	-- except the highlight
	b:SetSize(menu:GetSize())
	b:SetPoint("RIGHT", menu, "LEFT", -10, 0)
	b:SetFrameLevel(menu:GetFrameLevel())
	local mx, my = menu:GetCenter()
	local faces = {}
	for _, r in ipairs({ menu:GetRegions() }) do
		-- only what covers the button (its face), not a small icon on it
		local big = r.GetWidth and r:GetWidth() >= 0.8 * (menu:GetWidth() or 0)
		if r.IsObjectType and r:IsObjectType("Texture") and r:IsShown() and big and r:GetDrawLayer() ~= "HIGHLIGHT" then
			local layer, sub = r:GetDrawLayer()
			local t = b:CreateTexture(nil, layer, nil, sub)
			local atlas = r.GetAtlas and r:GetAtlas()
			if atlas and atlas ~= "" then
				t:SetAtlas(atlas)
			else
				t:SetTexture(r:GetTexture())
				t:SetTexCoord(r:GetTexCoord())
			end
			t:SetVertexColor(r:GetVertexColor())
			t:SetSize(r:GetSize())
			local rx, ry = r:GetCenter()
			if rx and mx then
				t:SetPoint("CENTER", b, "CENTER", rx - mx, ry - my)
			else
				t:SetAllPoints()
			end
			faces[#faces + 1] = t
		end
	end
	local h = math.min(b:GetWidth(), b:GetHeight())
	b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	-- the round arrow on it
	local glyph = b:CreateTexture(nil, "OVERLAY", nil, 7)
	glyph:SetPoint("CENTER")
	glyph:SetSize(h * 0.7, h * 0.7)
	glyph:SetTexture("Interface\\Buttons\\UI-RefreshButton")
	local up, over, down
	local face = { SetAtlas = function() end }
	b:SetScript("OnEnter", function(self)
		if over then
			face:SetAtlas(over)
		end
		DMResetTooltip(self)
	end)
	b:SetScript("OnLeave", function()
		if up then
			face:SetAtlas(up)
		end
		GameTooltip:Hide()
	end)
	b:SetScript("OnMouseDown", function()
		if down then
			face:SetAtlas(down)
		end
		glyph:SetPoint("CENTER", 1, -1)
	end)
	b:SetScript("OnMouseUp", function(self)
		local atlas = (self:IsMouseOver() and over) or up
		if atlas then
			face:SetAtlas(atlas)
		end
		glyph:SetPoint("CENTER")
	end)
	b:SetScript("OnClick", function()
		if C_DamageMeter and C_DamageMeter.ResetAllCombatSessions then
			Try(C_DamageMeter.ResetAllCombatSessions)
		end
	end)
	b:SetAlpha(titleAlpha[w] or 1)
	dmButton = b
	return b
end

local dmWatch

local function ApplyDMReset()
	local on = On(VAR_DMRESET)
	if on and not dmButton then
		MakeDMReset()
		-- the window not there yet: when Blizzard's damage meter loads
		if not dmButton and not dmWatch then
			dmWatch = CreateFrame("Frame")
			dmWatch:RegisterEvent("ADDON_LOADED")
			dmWatch:RegisterEvent("PLAYER_ENTERING_WORLD")
			dmWatch:SetScript("OnEvent", function(self)
				C_Timer.After(0, function()
					if On(VAR_DMRESET) and Try(MakeDMReset) then
						self:UnregisterAllEvents()
					end
				end)
			end)
		end
	end
	if dmButton then
		dmButton:SetShown(on)
	end
end

--------------------------------------------------------------------------------
-- Title bar: it, its buttons, the reset button above and the window's
-- background fade away while the mouse isn't over the window (every window of
-- the meter). Only their alpha.
-- Stretch: a handle over the window, there with the mouse over it, makes it
-- taller for as long as it is held; let go, or in combat, it is its own size
-- again. On the upper half of the screen the handle is under the window, and
-- it stretches down. It fades on its own, whether the title bar does or not.
-- Bars: which end of the window they start from, and which comes first.
--   Only frame functions of the game's (SetAlpha, SetPoint), nothing written
-- on Blizzard's frames: its code reads secret numbers in combat. The size
-- never changes in combat, as that redraws the bars.
--------------------------------------------------------------------------------

local VAR_DMTITLE = "SETGO_TWEAK_DMTITLE"
local VAR_DMSTRETCH = "SETGO_TWEAK_DMSTRETCH"
local VAR_DMUP = "SETGO_TWEAK_DMUP" -- the bars grow up from the bottom
local VAR_DMLOW = "SETGO_TWEAK_DMLOW" -- the lowest first
local FADE = 0.2 -- seconds
local TITLE = { "Header", "SessionTimer", "MinimizeButton", "SettingsDropdown", "SessionDropdown", "DamageMeterTypeDropdown" }
local MENUS = { "SettingsDropdown", "SessionDropdown", "DamageMeterTypeDropdown" }

local titleOn, stretchOn, growUp, lowFirst = false, false, false, false
local watch
local drag -- the window held by its handle
local grips = {} -- [window] = its handle

local function EditModeOpen()
	return EditModeManagerFrame ~= nil and EditModeManagerFrame:IsShown()
end

local function Minimized(w)
	return w.MinimizeContainer ~= nil and not w.MinimizeContainer:IsShown()
end

local function MenuOpen(w)
	for _, key in ipairs(MENUS) do
		local menu = w[key]
		if menu and menu.IsMenuOpen and menu:IsMenuOpen() then
			return true
		end
	end
	return false
end

-- the mouse over the window or its handle, or holding it
local function Over(w)
	local grip = grips[w]
	return w:IsMouseOver() or (grip ~= nil and grip:IsShown() and grip:IsMouseOver()) or (drag ~= nil and drag.w == w)
end

-- minimized, the title is all there is
local function WantTitle(w)
	return not titleOn or Over(w)
		or Minimized(w) or EditModeOpen() or MenuOpen(w)
end

local function SetTitleAlpha(w, alpha)
	titleAlpha[w] = alpha
	for _, key in ipairs(TITLE) do
		if w[key] then
			w[key]:SetAlpha(alpha)
		end
	end
	if dmButton and dmButton:GetParent() == w then
		dmButton:SetAlpha(alpha)
	end
end

-- The background has an alpha of its own (Edit Mode's setting), which the
-- game may set again at any time: whatever isn't ours is the new one
local grounds = {} -- [window] = { base = the game's alpha, set = ours }
local function FadeGround(w)
	local bg = w.MinimizeContainer and w.MinimizeContainer.Background
	if not bg then
		return
	end
	local g = grounds[w]
	if not g then
		g = {}
		grounds[w] = g
	end
	local now = bg:GetAlpha()
	if not g.set or math.abs(now - g.set) > 0.005 then
		g.base = now
	end
	local want = g.base * (titleAlpha[w] or 1)
	if math.abs(now - want) > 0.005 then
		bg:SetAlpha(want)
	end
	g.set = bg:GetAlpha()
end

--------------------------------------------------------------------------------
-- Stretch
--------------------------------------------------------------------------------

local function StopDrag()
	local d = drag
	drag = nil
	if not d then
		return
	elseif d.main then
		d.w:SetPoint(d.corner, DamageMeter, d.corner, 0, 0)
	else
		d.w:ClearAllPoints()
		d.w:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", d.left, d.top)
		d.w:SetHeight(d.height)
	end
	grips[d.w].Look()
end

local function StartDrag(w, down)
	local left, top, bottom = w:GetLeft(), w:GetTop(), w:GetBottom()
	if drag or not (left and top and bottom) then
		return
	end
	local scale = w:GetEffectiveScale()
	local _, y = GetCursorPosition()
	drag = {
		w = w, main = w == DamageMeterSessionWindow1, y = y, scale = scale, raised = 0,
		left = left, top = top, height = top - bottom,
		-- the side that moves, and how far: to the edge of the screen
		down = down, corner = down and "BOTTOMRIGHT" or "TOPLEFT",
		room = math.max(0, down and bottom or UIParent:GetTop() * UIParent:GetEffectiveScale() / scale - top),
	}
	-- the main one hangs on Edit Mode's frame by its corners already
	if not drag.main then
		w:ClearAllPoints()
		w:SetPoint(down and "TOPLEFT" or "BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, down and top or bottom)
	end
end

local function Stretch()
	if not IsMouseButtonDown("LeftButton") then
		StopDrag()
		return
	end
	local _, y = GetCursorPosition()
	local moved = (y - drag.y) / drag.scale * (drag.down and -1 or 1)
	local to = math.floor(math.max(0, math.min(drag.room, moved)) + 0.5)
	if to == drag.raised then
		return
	end
	drag.raised = to
	if drag.main then
		drag.w:SetPoint(drag.corner, DamageMeter, drag.corner, 0, drag.down and -to or to)
	else
		drag.w:SetHeight(drag.height + to)
	end
end

-- on the side with more room
local function PlaceGrip(w, grip)
	local _, y = w:GetCenter()
	if drag or not y then
		return
	end
	local down = y * w:GetEffectiveScale() > UIParent:GetHeight() * UIParent:GetEffectiveScale() / 2
	if grip.down ~= down then
		grip.down = down
		grip:ClearAllPoints()
		if down then
			grip:SetPoint("TOP", w, "BOTTOM")
		else
			grip:SetPoint("BOTTOM", w, "TOP")
		end
		grip.Look()
	end
end

local function MakeGrip(w)
	local grip = CreateFrame("Frame", nil, w)
	grips[w] = grip
	grip:SetSize(60, 15)
	grip:SetFrameLevel(w:GetFrameLevel() + 20)
	grip:SetAlpha(0)
	grip:EnableMouse(true)
	-- the scroll bar's arrow, pointing where it stretches
	local arrow = grip:CreateTexture(nil, "ARTWORK")
	arrow:SetPoint("CENTER")
	arrow:SetSize(17, 11)
	function grip.Look()
		local atlas = "minimal-scrollbar-arrow-" .. (grip.down and "bottom" or "top")
		local state = drag and drag.w == w and "-down" or grip:IsMouseOver() and "-over" or ""
		if Art.AtlasExists(atlas .. state) then
			arrow:SetAtlas(atlas .. state)
		elseif Art.AtlasExists(atlas) then
			arrow:SetAtlas(atlas)
		else
			arrow:SetSize(30, 3)
			arrow:SetColorTexture(0.8, 0.8, 0.8, 0.9)
		end
	end
	grip:SetScript("OnEnter", grip.Look)
	grip:SetScript("OnLeave", grip.Look)
	grip:SetScript("OnMouseDown", function(_, button)
		if button == "LeftButton" and not InCombatLockdown() then
			StartDrag(w, grip.down)
			grip.Look()
		end
	end)
	grip:SetScript("OnMouseUp", StopDrag)
	grip:SetScript("OnHide", function()
		if drag and drag.w == w then
			StopDrag()
		end
	end)
	return grip
end

-- there, and how visible (step: how much it can change now); true: changing
local function Grip(w, step)
	local can = stretchOn and not InCombatLockdown() and not w.isNonInteractive and not Minimized(w) and not EditModeOpen()
	local grip = grips[w] or (can and MakeGrip(w))
	if not grip then
		return false
	end
	PlaceGrip(w, grip)
	if grip:IsShown() ~= can then
		grip:SetShown(can)
	end
	local now, want = grip.alpha or 0, can and Over(w) and 1 or 0
	if now == want then
		return false
	end
	grip.alpha = want > now and math.min(1, now + step) or math.max(0, now - step)
	grip:SetAlpha(grip.alpha)
	return true
end

--------------------------------------------------------------------------------
-- The bars' places. Blizzard lays them out from the top, on the list's
-- scrolled part (ScrollTarget), the highest first; here each is put on the
-- list itself (ScrollBox), at the place it has in the other arrangement. One
-- anchored to the scrolled part again was laid out by Blizzard since.
--------------------------------------------------------------------------------

local home = setmetatable({}, { __mode = "k" }) -- [bar] = Blizzard's place, from the scrolled part's top
local arranged = false -- some may be out of Blizzard's places
local rows = {}

local function Secret(v)
	return issecretvalue ~= nil and issecretvalue(v)
end

local function Collect(...)
	local n = 0
	for i = 1, select("#", ...) do
		local row = select(i, ...)
		if row:IsShown() then
			n = n + 1
			rows[n] = row
		end
	end
	for i = n + 1, #rows do
		rows[i] = nil
	end
end

local function PutRow(row, to, y)
	row:SetPoint("TOPLEFT", to, "TOPLEFT", 0, y)
	row:SetPoint("TOPRIGHT", to, "TOPRIGHT", 0, y)
end

local function Arrange(w)
	local list = w.MinimizeContainer
	local box = list and list.ScrollBox
	local target = box and box.ScrollTarget
	if not target then
		return
	end
	local height = box:GetHeight()
	local _, _, _, _, scrolled = target:GetPoint(1)
	if Secret(height) or Secret(scrolled) or not scrolled then
		return
	end
	Collect(target:GetChildren())
	-- where each is by Blizzard's layout, and the room they take
	local fill, over = 0, false
	for _, row in ipairs(rows) do
		local _, to, _, _, y = row:GetPoint(1)
		if Secret(y) then
			return
		end
		if y and to ~= box then
			home[row] = -y
		end
		local top = (home[row] or 0) - scrolled
		local bottom = top + row:GetHeight()
		fill = math.max(fill, bottom)
		over = over or top < -0.5 or bottom > height + 0.5
	end
	fill = over and height or math.min(fill, height)
	-- stretched, Blizzard's own way: the highest under the title bar
	local held = drag ~= nil and drag.w == w and drag.raised > 0
	local up, low = growUp and not held, lowFirst and not held
	local usual = not (up or low)
	local flip = up ~= low -- the highest at the bottom
	for _, row in ipairs(rows) do
		local _, to, _, _, y = row:GetPoint(1)
		if home[row] and usual then
			if to == box then
				PutRow(row, target, -home[row])
			end
		elseif home[row] then
			local top = home[row] - scrolled
			if flip then
				top = (up and height or fill) - top - row:GetHeight()
			else
				top = top + height - fill
			end
			if to ~= box or math.abs(y + top) > 0.05 then
				PutRow(row, box, -top)
			end
		end
	end
	-- the player's own bar, held at an end while it is scrolled out: the
	-- other end when turned over (Blizzard's is 4 off it, ours 5)
	local own = list.LocalPlayerEntry
	if own and own:IsShown() then
		local point, _, _, _, y = own:GetPoint(1)
		if y and not Secret(y) and (math.abs(y) > 4.5) ~= flip then
			local off = flip and 5 or 4
			local side = point == "TOPLEFT" and "BOTTOM" or "TOP"
			off = side == "TOP" and off or -off
			own:ClearAllPoints()
			own:SetPoint(side .. "LEFT", box, side .. "LEFT", 0, off)
			own:SetPoint(side .. "RIGHT", box, side .. "RIGHT", 0, off)
		end
	end
end

-- Blizzard's last step whenever it lays the bars out or scrolls them: put in
-- place right after it, or they would show in its places for a frame (they
-- jumped while the window was stretched)
local followed = {}
local function Follow(w)
	local box = w.MinimizeContainer and w.MinimizeContainer.ScrollBox
	if followed[w] or not (box and type(box.SetScrollTargetOffset) == "function") then
		return
	end
	followed[w] = true
	hooksecurefunc(box, "SetScrollTargetOffset", function()
		if growUp or lowFirst then
			Arrange(w)
		end
	end)
end

--------------------------------------------------------------------------------

local wait = 0
local function Watch(self, elapsed)
	-- every frame too, for the player's own bar, placed apart
	if growUp or lowFirst or arranged then
		arranged = growUp or lowFirst
		for i = 1, 3 do
			local w = _G["DamageMeterSessionWindow" .. i]
			if w and w:IsVisible() then
				Follow(w)
				Arrange(w)
			end
		end
	end
	wait = wait - elapsed
	if wait > 0 then
		return
	end
	local moving = false
	local step = math.min(elapsed, 0.05) / FADE
	for i = 1, 3 do
		local w = _G["DamageMeterSessionWindow" .. i]
		if w then
			local now, want = titleAlpha[w] or 1, WantTitle(w) and 1 or 0
			if now ~= want then
				SetTitleAlpha(w, want > now and math.min(1, now + step) or math.max(0, now - step))
				moving = true
			end
			FadeGround(w)
			moving = Grip(w, step) or moving
		end
	end
	if drag then
		Stretch()
	end
	-- each frame only while something moves
	wait = (moving or drag) and 0 or 0.1
	-- all off, and all as it was
	if not (titleOn or stretchOn or growUp or lowFirst or arranged or moving) then
		self:Hide()
	end
end

local function ApplyDMWindow()
	StopDrag()
	titleOn, stretchOn = On(VAR_DMTITLE), On(VAR_DMSTRETCH)
	growUp, lowFirst = On(VAR_DMUP), On(VAR_DMLOW)
	if not watch then
		if not (titleOn or stretchOn or growUp or lowFirst) then
			return
		end
		watch = CreateFrame("Frame")
		watch:SetScript("OnUpdate", Watch)
		-- just before combat: its own size again
		watch:RegisterEvent("PLAYER_REGEN_DISABLED")
		watch:SetScript("OnEvent", StopDrag)
	end
	wait = 0
	watch:Show()
end

-- for the page and the other UI Tweaks files
TW.ApplyDMReset = ApplyDMReset
TW.VAR_DMRESET = VAR_DMRESET
TW.ApplyDMWindow = ApplyDMWindow
TW.VAR_DMTITLE, TW.VAR_DMSTRETCH = VAR_DMTITLE, VAR_DMSTRETCH
TW.VAR_DMUP, TW.VAR_DMLOW = VAR_DMUP, VAR_DMLOW
