local ADDON, ns = ...

local mains = {}
ns.mains = mains
local bar

local PAD = 0 -- inner padding of the flyout (none: the art frames the buttons, as on bar 1)
local STRIP_SCALE = 0.9
local STRIP_ALPHA = 0.85

-- Where a flyout (and the cooldown strip) grows from its main button.
local DIRS = {
	UP = { point = "BOTTOM", rel = "TOP", dx = 0, dy = 1 },
	DOWN = { point = "TOP", rel = "BOTTOM", dx = 0, dy = -1 },
	LEFT = { point = "RIGHT", rel = "LEFT", dx = -1, dy = 0 },
	RIGHT = { point = "LEFT", rel = "RIGHT", dx = 1, dy = 0 },
}

local function Entry(i)
	return ns.db.buttons[i]
end

local function HasFlyContent(i)
	local fly = Entry(i).fly
	for f = 1, ns.MAX_FLY do
		if fly[f] then
			return true
		end
	end
	return false
end
ns.HasFlyContent = HasFlyContent

--------------------------------------------------------------------------------
-- Native flyout arrow (inherited from Blizzard's flyout button template)
--------------------------------------------------------------------------------

local ARROW = {
	UP = { "TOP", 0, 1, 0 },
	DOWN = { "BOTTOM", 0, -1, 180 },
	LEFT = { "LEFT", -1, 0, 270 },
	RIGHT = { "RIGHT", 1, 0, 90 },
}

-- Out of combat only: it changes only when content, layout or open state do.
function ns.UpdateArrow(main)
	local arrow = main.Arrow
	if not arrow or InCombatLockdown() then
		return
	end
	local has = HasFlyContent(main.fpIndex) and main:IsShown()
	arrow:SetShown(has)
	local open = main.fpFlyout:IsShown()
	if main.BorderShadow then
		main.BorderShadow:SetShown(has and open)
	end
	if not has then
		return
	end
	local a = ARROW[ns.FlyDir(ns.Layout())]
	local offset = open and (main.openArrowOffset or 3) or (main.closedArrowOffset or 5)
	arrow:SetSize(main.arrowMainAxisSize or 15, main.arrowCrossAxisSize or 6)
	arrow:ClearAllPoints()
	arrow:SetPoint(a[1], main, a[1], a[2] * offset, a[3] * offset)
	arrow:SetAtlas(main.arrowNormalTexture or "UI-HUD-ActionBar-Flyout", false)
	local rotation = a[4]
	if open then
		rotation = (rotation + 180) % 360
	end
	if SetClampedTextureRotation then
		SetClampedTextureRotation(arrow, rotation)
	end
end

function ns.UpdateArrows()
	for i = 1, ns.MAX_BUTTONS do
		ns.UpdateArrow(mains[i])
	end
end

--------------------------------------------------------------------------------
-- Updates (coalesced to once per frame)
--------------------------------------------------------------------------------

local updatePending = false

function ns.RequestUpdate()
	if updatePending then
		return
	end
	updatePending = true
	C_Timer.After(0, function()
		updatePending = false
		ns.UpdateAll()
	end)
end

-- "Show empty buttons" off: empty buttons are see-through (alpha, so it
-- works in combat) unless in Edit Mode or while carrying an action to drop.
local function UpdateEmpty(main)
	local layout = ns.Layout()
	local entry = Entry(main.fpIndex)
	-- with the bar art on, empty slots show their background, as on
	-- Blizzard's main bar
	local show = layout.showEmpty ~= false or ns.inEditMode or entry.action ~= nil or ns.ArtOn(layout)
		or HasFlyContent(main.fpIndex) or ns.CursorAction() ~= nil
	main:SetAlpha(show and 1 or 0)
end

function ns.UpdateAll()
	-- hidden (the bar's visibility setting): nothing to draw; it all
	-- updates once when the bar shows again
	if not bar or not bar:IsVisible() then
		return
	end
	for i = 1, ns.MAX_BUTTONS do
		local main = mains[i]
		UpdateEmpty(main)
		if main:IsShown() then
			ns.UpdateButton(main)
			if main.fpFlyout:IsShown() then
				for f = 1, ns.MAX_FLY do
					ns.UpdateButton(main.fpFlyout.buttons[f])
				end
				if main.fpFlyout.wheel then
					ns.UpdateButton(main.fpFlyout.center)
				end
			end
		end
		ns.UpdateStrip(main)
	end
end

function ns.UpdateRanges()
	for i = 1, ns.MAX_BUTTONS do
		if mains[i]:IsShown() then
			ns.UpdateRange(mains[i])
		end
	end
end

-- Range has no event for buttons that aren't action slots, so while there is
-- a target and the bar can be seen it is checked five times a second, as the
-- native bars used to. With no target, or the bar hidden, nothing runs.
local rangeTicker
function ns.WatchRange()
	local need = bar and bar:IsVisible() and UnitExists("target")
	if need and not rangeTicker then
		rangeTicker = C_Timer.NewTicker(0.2, ns.UpdateRanges)
	elseif not need and rangeTicker then
		rangeTicker:Cancel()
		rangeTicker = nil
	end
end

function ns.UpdateHotkeys()
	for i = 1, ns.MAX_BUTTONS do
		ns.UpdateHotkey(mains[i])
	end
end

--------------------------------------------------------------------------------
-- Placing and removing actions (out of combat only, like native bars)
--------------------------------------------------------------------------------

function ns.SetSlot(btn, action)
	local entry = Entry(btn.fpIndex)
	if btn.fpFly then
		entry.fly[btn.fpFly] = action
	else
		entry.action = action
	end
	btn.fpAction = action
	ns.ApplyAttributes(btn)
	ns.UpdateButton(btn)
	local main = mains[btn.fpIndex]
	-- the main button and the wheel's middle hold the same action
	if not btn.fpFly then
		for _, b in ipairs({ main, main.fpFlyout.center }) do
			if b ~= btn then
				b.fpAction = action
				ns.ApplyAttributes(b)
				ns.UpdateButton(b)
			end
		end
	end
	if main.fpFlyout:IsShown() then
		ns.LayoutFlyout(main)
	end
	ns.UpdateStrip(main)
	ns.UpdateArrow(main)
	-- SetGo! keeps the contents with the profile in use (its bar slots)
	if SetGo and SetGo.ModuleContentsChanged then
		SetGo.ModuleContentsChanged()
	end
end

-- Dropping on a filled slot swaps: the old action goes to the cursor.
function ns.DropOn(btn)
	if InCombatLockdown() then
		return
	end
	local new = ns.CursorAction()
	if not new then
		return
	end
	local old = btn.fpAction
	ClearCursor()
	ns.SetSlot(btn, new)
	if old then
		ns.Pickup(old)
	end
end

-- Same rule as the Blizzard bars: free drag when "Lock Action Bars" is off,
-- otherwise only with the pick up modifier (Shift by default).
function ns.DragFrom(btn)
	if InCombatLockdown() or not btn.fpAction then
		return
	end
	if GetCVarBool("lockActionBars") and not IsModifiedClick("PICKUPACTION") then
		return
	end
	local old = btn.fpAction
	btn.fpDeferred = nil
	ns.SetSlot(btn, nil)
	ns.Pickup(old)
end

--------------------------------------------------------------------------------
-- Flyouts
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Flyout frame: bar 1's art, always on (Art.lua). Falls back to a plain dark
-- backdrop if the art is missing.
--------------------------------------------------------------------------------

function ns.CreateFlyoutArt(fly)
	return ns.FlyoutFrameArt(fly)
end

--------------------------------------------------------------------------------
-- Wheel (Flyout style): opens around the mouse. In the middle, a
-- big slot with the main button's action (fly.center). The filled slots go
-- above, in a half moon around the middle, opening downward: one sits
-- straight on top, two side by side, and so on up to six from left to
-- right. Kept on the screen near an edge.
--------------------------------------------------------------------------------

local CENTER_SCALE = 1.4 -- the middle slot, against the others

-- The half moon from ns.wheelArt (Art.lua; tunable by hand): "inner", the
-- space between the middle slot and the others, and "gap", the space
-- between each two of the others, both in slot sizes. Gives the radius
-- (middle to each slot's centre) and the angle between slots.
local function WheelArc(size)
	local w = ns.wheelArt or {}
	local inner = math.max(0, tonumber(w.inner) or 0.2)
	local gap = math.max(0, tonumber(w.gap) or 0.4)
	local r = size * (CENTER_SCALE / 2 + inner + 0.5)
	-- the straight line between two neighbours' centres: a slot and a gap
	local half = math.min(1, size * (1 + gap) / (2 * r))
	return r, 2 * math.deg(math.asin(half))
end

-- how far below the middle's centre the wheel reaches
local function WheelBelow(size)
	return size * CENTER_SCALE / 2
end

local function LayoutWheel(main, fly, size)
	local grid = ns.CursorAction() ~= nil or ns.inEditMode or not HasFlyContent(main.fpIndex)
	-- the slots shown, in order; then each one's place on the half moon
	fly.visible = {}
	for f = 1, ns.MAX_FLY do
		local fb = fly.buttons[f]
		if grid or fb.fpAction then
			fly.visible[#fly.visible + 1] = fb
			fb:Show()
		else
			fb:Hide()
		end
	end
	local n = #fly.visible
	local r, step = WheelArc(size)
	local below = WheelBelow(size)
	fly.wheel, fly.step = true, step
	for k, fb in ipairs(fly.visible) do
		-- centred on straight up, left to right
		local angle = 90 + ((n - 1) / 2 - (k - 1)) * step
		fb.fpAngle = angle % 360
		local rad = math.rad(angle)
		fb:ClearAllPoints()
		fb:SetPoint("CENTER", fly, "BOTTOM", r * math.cos(rad), below + r * math.sin(rad))
	end
	local center = fly.center
	center:SetScale(CENTER_SCALE)
	center:ClearAllPoints()
	-- a scaled frame's offsets are in its own scale
	center:SetPoint("CENTER", fly, "BOTTOM", 0, below / CENTER_SCALE)
	center:Show()
	-- wide enough for the half moon's ends, tall from Cancel to its top
	local top = n > 0 and (r + size / 2) or (size * CENTER_SCALE / 2)
	fly:SetSize(2 * (r + size / 2), below + top)
	fly:ClearAllPoints()
	-- the middle where the mouse was when it opened (OpenFlyout)
	local at = fly.at
	if at then
		local s = fly:GetEffectiveScale()
		fly:SetPoint("BOTTOM", UIParent, "BOTTOMLEFT", at[1] / s, at[2] / s - below)
	else
		fly:SetPoint("BOTTOM", main, "CENTER", 0, -below)
	end
	fly:SetClampedToScreen(true)
	-- clicks go through the gaps between the slots
	fly:EnableMouse(false)
	ns.ApplyFlyoutArt(fly, ns.FlyDir(ns.Layout()))
end

-- Wheel opened with a held key: the mouse picks. Moving it toward a slot
-- lights that slot, and letting go of the key uses it. In the middle: the
-- main action ("center"); toward no slot (down, for one) ("none"): nothing.
local function WheelChoice(main)
	local fly = main.fpFlyout
	-- from the middle slot, in its own units
	local center = fly.center
	local x, y = center:GetCenter()
	if not x then
		return "center"
	end
	local s = center:GetEffectiveScale()
	local cx, cy = GetCursorPosition()
	local dx, dy = cx / s - x, cy / s - y
	local dead = center:GetWidth() * 0.6
	if dx * dx + dy * dy <= dead * dead then
		return "center"
	end
	local angle = math.deg(math.atan2(dy, dx)) % 360
	local best, bestDiff
	for _, fb in ipairs(fly.visible or {}) do
		if fb.fpAction then
			local diff = math.abs((angle - fb.fpAngle + 180) % 360 - 180)
			if not bestDiff or diff < bestDiff then
				best, bestDiff = fb, diff
			end
		end
	end
	if best and bestDiff <= (fly.step or 60) * 0.75 then
		return best
	end
	return "none"
end

local function Lit(fly, choice, on)
	local b = type(choice) == "table" and choice or (choice == "center" and fly.center)
	if b then
		if on then
			b:LockHighlight()
		else
			b:UnlockHighlight()
		end
		ns.SetRing(b, on and "selected" or "default")
	end
end

local function TrackWheel(main, on)
	local fly = main.fpFlyout
	Lit(fly, fly.choice, false)
	fly.choice = nil
	if not on then
		fly:SetScript("OnUpdate", nil)
		return
	end
	fly:SetScript("OnUpdate", function()
		local c = WheelChoice(main)
		if c ~= fly.choice then
			Lit(fly, fly.choice, false)
			Lit(fly, c, true)
			fly.choice = c
		end
	end)
end

function ns.LayoutFlyout(main)
	if InCombatLockdown() then
		return
	end
	local layout = ns.Layout()
	local d = DIRS[ns.FlyDir(layout)]
	local size, spacing = ns.SIZE, 2
	local fly = main.fpFlyout
	-- chosen when it opened (OpenFlyout)
	if fly.useWheel then
		LayoutWheel(main, fly, size)
		return
	end
	fly.wheel, fly.at = false, nil
	fly:SetClampedToScreen(false)
	fly:EnableMouse(true)
	fly.center:Hide()

	-- Filled slots only, packed together. All six while an action is on the
	-- cursor, while in Edit Mode, or when the flyout is still empty.
	local grid = ns.CursorAction() ~= nil or ns.inEditMode or not HasFlyContent(main.fpIndex)
	local n = 0
	fly.visible = {}
	for f = 1, ns.MAX_FLY do
		local fb = fly.buttons[f]
		if grid or fb.fpAction then
			n = n + 1
			fly.visible[n] = fb
			local offset = PAD + (n - 1) * (size + spacing)
			fb:ClearAllPoints()
			fb:SetPoint(d.point, fly, d.point, d.dx * offset, d.dy * offset)
			fb:Show()
		else
			fb:Hide()
		end
	end

	local along = n * size + math.max(n - 1, 0) * spacing + 2 * PAD
	local across = size + 2 * PAD
	if d.dx ~= 0 then
		fly:SetSize(along, across)
	else
		fly:SetSize(across, along)
	end
	local gap = 12
	fly:ClearAllPoints()
	fly:SetPoint(d.point, main, d.rel, d.dx * gap, d.dy * gap)
	ns.ApplyFlyoutArt(fly, ns.FlyDir(layout))
end

function ns.CloseFlyout(main)
	local fly = main.fpFlyout
	if not fly:IsShown() or InCombatLockdown() then
		return
	end
	if fly.how == "key" then
		ns.ReleaseChoiceKeys(main)
	end
	-- (the instant wheel plays its own, as it hides)
	if fly.how ~= "hover" and fly.how ~= "wheel" then
		ns.PlayFlyoutSound(false)
	end
	TrackWheel(main, false)
	fly:Hide()
	fly.how = nil
	ns.UpdateStrip(main)
	ns.UpdateArrow(main)
end

function ns.PlayFlyoutSound(open)
	if ns.Behavior().mute or not SOUNDKIT then
		return
	end
	local id = open and SOUNDKIT.IG_BACKPACK_OPEN or SOUNDKIT.IG_BACKPACK_CLOSE
	if id then
		PlaySound(id)
	end
end

function ns.CloseAll()
	if not bar then
		return
	end
	for i = 1, ns.MAX_BUTTONS do
		ns.CloseFlyout(mains[i])
	end
end

--------------------------------------------------------------------------------
-- "Stays open" mode closes itself after some seconds without activity (Edit
-- Mode setting, 0 = never). Activity: choosing a slot, the key still held, or
-- the mouse over the flyout or button.
--------------------------------------------------------------------------------

function ns.TouchSticky(main)
	local fly = main.fpFlyout
	local layout = ns.Behavior()
	if not fly:IsShown() or fly.how ~= "key" or layout.holdMode ~= "STICKY" then
		return
	end
	local idle = tonumber(layout.stickyClose) or 0
	main.fpIdleGen = (main.fpIdleGen or 0) + 1
	if idle <= 0 then
		return
	end
	local gen = main.fpIdleGen
	C_Timer.After(idle, function()
		if gen ~= main.fpIdleGen or not fly:IsShown() or fly.how ~= "key" then
			return
		end
		if main.fpKeyDown or main:IsMouseOver() or fly:IsMouseOver() then
			ns.TouchSticky(main)
		else
			ns.CloseFlyout(main)
		end
	end)
end

function ns.OpenFlyout(main, how)
	if InCombatLockdown() or not main:IsShown() then
		return
	end
	for i = 1, ns.MAX_BUTTONS do
		if mains[i] ~= main then
			ns.CloseFlyout(mains[i])
		end
	end
	local fly = main.fpFlyout
	main:SetAttribute("fpopen", nil)
	-- the wheel opens around the mouse, where it is now; a right click, or an
	-- action being dragged onto the button, opens the line instead (to see
	-- and fill the slots)
	fly.at = nil
	fly.useWheel = ns.Layout().flyStyle == "WHEEL" and how ~= "click" and ns.CursorAction() == nil
	if fly.useWheel then
		local x, y = GetCursorPosition()
		fly.at = { x, y }
	end
	ns.LayoutFlyout(main)
	for f = 1, ns.MAX_FLY do
		ns.UpdateButton(fly.buttons[f])
	end
	if fly.wheel then
		ns.UpdateButton(fly.center)
	end
	fly.how = how
	fly:Show()
	-- a wheel opened by a held key: the mouse picks too
	if fly.wheel and how == "key" then
		TrackWheel(main, true)
	end
	-- opened on purpose (click or key): a bag sound, so you know without
	-- looking; mouseover opens stay silent
	if how ~= "hover" then
		ns.PlayFlyoutSound(true)
	end
	ns.UpdateStrip(main)
	ns.UpdateArrow(main)
	ns.TouchSticky(main)
end

function ns.ToggleFlyout(main)
	if main.fpFlyout:IsShown() then
		ns.CloseFlyout(main)
	else
		ns.OpenFlyout(main, "click")
	end
end

local function HoverAllowed()
	local layout = ns.Behavior()
	-- not with the wheel, which opens around the mouse
	if not layout.hover or ns.Layout().flyStyle == "WHEEL" then
		return false
	end
	local modifier = layout.modifier
	if modifier == "SHIFT" then
		return IsShiftKeyDown()
	elseif modifier == "CTRL" then
		return IsControlKeyDown()
	elseif modifier == "ALT" then
		return IsAltKeyDown()
	end
	return true
end

local function MaybeHoverOpen(main)
	if InCombatLockdown() or ns.inEditMode or ns.InQuickKeybind() or main.fpFlyout:IsShown() then
		return
	end
	-- Carrying an action always opens it, so the flyout slots can be filled.
	if ns.CursorAction() or HoverAllowed() then
		ns.OpenFlyout(main, "hover")
	end
end

--------------------------------------------------------------------------------
-- Instant wheel (setting "instant"): a button's key opens the wheel at once,
-- in combat too, and letting go uses what the mouse points at. In combat only
-- the game's secure code may show, move or click these frames, so opening,
-- choosing and closing are all done in there. Our own code gets everything
-- ready before (PrepareWheel) and only draws (OnShow, OnHide).
--------------------------------------------------------------------------------

local AREA = 8000 -- the mouse is read against a square this big, centred on the wheel

-- No return value: the click goes on as it is (the main action, on release).
-- false: nothing is used. "slotN": the button's attributes for flyout slot N.
local WHEEL_CLICK = [[
	if button ~= "LeftButton" then
		return
	end
	local fly = self:GetFrameRef("fly")
	if down then
		-- the mouse over the button: a click on it, not its key
		if not self:GetAttribute("fpwheel") or not self:IsVisible() or self:GetMousePosition() then
			if self:GetAttribute("fpopen") then
				-- still open: its key was never seen let go
				self:SetAttribute("fpopen", nil)
				fly:Hide()
				owner:ClearBindings()
			end
			return
		end
		if openFly and openFly ~= fly then
			openFly:Hide()
		end
		openFly, used = fly, nil
		self:SetAttribute("fpopen", 1)
		pressX, pressY = owner:GetMousePosition()
		fly:ClearAllPoints()
		fly:SetPoint("BOTTOM", "$cursor", "BOTTOMLEFT", 0, -self:GetAttribute("fpbelow"))
		fly:Show()
		-- keys 1 to 6 use the slots while it is open
		owner:ClearBindings()
		for k = 1, self:GetAttribute("fpwheel") do
			owner:SetBindingClick(true, "" .. k, self:GetAttribute("fpname" .. k), "LeftButton")
		end
		return
	end
	if not self:GetAttribute("fpopen") then
		return
	end
	local shown = fly:IsShown()
	local x, y = self:GetFrameRef("area"):GetMousePosition()
	fly:Hide()
	self:SetAttribute("fpopen", nil)
	if openFly ~= fly then
		-- another button's wheel took its place, and has the keys now
		return false
	end
	owner:ClearBindings()
	-- a slot was used already, with its key or a click: nothing more
	if used or not shown or not x then
		return false
	end
	-- a tap, the mouse still where it was: the main action, even when the
	-- screen's edge pushed the wheel away from the mouse
	local nowX, nowY = owner:GetMousePosition()
	if pressX and nowX then
		local mx, my = (nowX - pressX) * owner:GetWidth(), (nowY - pressY) * owner:GetHeight()
		if mx * mx + my * my <= 25 then
			return
		end
	end
	local size = self:GetAttribute("fparea")
	x, y = (x - 0.5) * size, (y - 0.5) * size
	local dist = (x * x + y * y) ^ 0.5
	if dist <= self:GetAttribute("fpdead") then
		return
	end
	local best, bestDot
	for k = 1, self:GetAttribute("fpwheel") do
		local dot = x * self:GetAttribute("fpx" .. k) + y * self:GetAttribute("fpy" .. k)
		if not bestDot or dot > bestDot then
			best, bestDot = k, dot
		end
	end
	if best and bestDot >= self:GetAttribute("fpcos") * dist then
		return "slot" .. self:GetAttribute("fpslot" .. best)
	end
	return false
]]

-- on the slots: one was used while the wheel is open
local SLOT_CLICK = [[
	used = true
]]

-- Rings only: they are textures, free to change in combat.
local tracker = CreateFrame("Frame")
tracker:Hide()

local function RingChoice(fly, choice, state)
	local b = type(choice) == "table" and choice or (choice == "center" and fly.center)
	if b then
		ns.SetRing(b, state)
	end
end

local function TrackChoice(fly, choice)
	if choice ~= fly.choice then
		RingChoice(fly, fly.choice, "default")
		RingChoice(fly, choice, "selected")
		fly.choice = choice
	end
end

-- the numbers on the slots, on or off
local function SlotKeys(fly, on)
	local n = 0
	for _, fb in ipairs(fly.visible or {}) do
		local hk = fb.fpHotKey
		if fb.fpAction then
			n = n + 1
		end
		if hk then
			hk:SetText(on and fb.fpAction and tostring(n) or "")
			hk:SetShown(on and fb.fpAction ~= nil)
		end
	end
end

local wheelHeader

local function CursorAt()
	local x, y = GetCursorPosition()
	local s = UIParent:GetEffectiveScale()
	return x / s, y / s
end

-- The wheel works from the moment the key goes down, but shows a bit later
-- (setting "wheelDelay"), so a quick tap doesn't flash it. Only its opacity:
-- free to change in combat. Until then: no sound and no tooltips.
local function Reveal(main)
	local fly = main.fpFlyout
	if fly.revealed then
		return
	end
	fly.revealed = true
	fly:SetAlpha(1)
	ns.PlayFlyoutSound(true)
	ns.UpdateArrow(main)
	-- the slot already under the mouse
	if fly.center:IsMouseOver() then
		ns.ShowTooltip(fly.center)
	end
end

local function WheelShown(main)
	local fly = main.fpFlyout
	if not main:GetAttribute("fpopen") then
		return
	end
	fly.how, fly.used = "wheel", nil
	for f = 1, ns.MAX_FLY do
		ns.UpdateButton(fly.buttons[f])
	end
	ns.UpdateButton(fly.center)
	SlotKeys(fly, true)
	tracker.main = main
	tracker.x, tracker.y = CursorAt()
	tracker:Show()
	ns.UpdateStrip(main)
	local delay = (tonumber(ns.Behavior().wheelDelay) or 0) / 1000
	tracker.showAt = GetTime() + delay
	fly.revealed = nil
	if delay > 0 then
		fly:SetAlpha(0)
	else
		Reveal(main)
	end
end

local function WheelHidden(main)
	local fly = main.fpFlyout
	-- hidden with the whole bar: still open, as far as the flyout goes
	if fly.how ~= "wheel" or fly:IsShown() then
		return
	end
	fly.how = nil
	if tracker.main == main then
		tracker:Hide()
	end
	TrackChoice(fly, nil)
	SlotKeys(fly, false)
	-- closed by our own code (out of combat): keys 1 to 6 go back
	if not InCombatLockdown() then
		ClearOverrideBindings(wheelHeader)
	end
	fly:SetAlpha(1)
	if fly.revealed then
		ns.PlayFlyoutSound(false)
	end
	ns.UpdateStrip(main)
	ns.UpdateArrow(main)
end

tracker:SetScript("OnUpdate", function(self)
	local main = self.main
	if not main.fpFlyout:IsShown() then
		-- let go while the bar was hidden: no OnHide came
		WheelHidden(main)
		return
	end
	if GetTime() >= self.showAt then
		Reveal(main)
	end
	-- a slot was used with its key (or a click): the mouse no longer picks
	if main.fpFlyout.used then
		TrackChoice(main.fpFlyout, nil)
		return
	end
	-- not moved yet: the middle, as in the secure code
	local x, y = CursorAt()
	local dx, dy = x - self.x, y - self.y
	local choice = dx * dx + dy * dy <= 25 and "center" or WheelChoice(main)
	if choice ~= "center" then
		-- the mouse is picking: seen at once
		Reveal(main)
	end
	TrackChoice(main.fpFlyout, choice)
end)

local function WrapWheel(main)
	if main.fpWrapped then
		return
	end
	main.fpWrapped = true
	if not wheelHeader then
		-- as big as the screen: the secure code reads the mouse against it
		wheelHeader = CreateFrame("Frame", nil, UIParent, "SecureHandlerBaseTemplate")
		wheelHeader:SetAllPoints(UIParent)
	end
	local fly = main.fpFlyout
	local area = CreateFrame("Frame", nil, fly, "SecureHandlerBaseTemplate")
	area:SetSize(AREA, AREA)
	area:SetPoint("CENTER", fly.center, "CENTER")
	SecureHandlerSetFrameRef(main, "fly", fly)
	SecureHandlerSetFrameRef(main, "area", area)
	SecureHandlerWrapScript(main, "OnClick", wheelHeader, WHEEL_CLICK)
	for _, fb in ipairs(fly.buttons) do
		SecureHandlerWrapScript(fb, "OnClick", wheelHeader, SLOT_CLICK)
	end
	SecureHandlerWrapScript(fly.center, "OnClick", wheelHeader, SLOT_CLICK)
	fly:SetScript("OnShow", function()
		WheelShown(main)
	end)
	fly:SetScript("OnHide", function()
		WheelHidden(main)
	end)
end

-- Out of combat: lays the closed wheel out and leaves on the button all the
-- secure code needs. Runs on each press, and right before combat starts.
function ns.PrepareWheel(main)
	if InCombatLockdown() then
		return
	end
	local fly = main.fpFlyout
	if not ns.Behavior().instant or main.fpDisabled or ns.inEditMode or ns.CursorAction()
		or not HasFlyContent(main.fpIndex) then
		main:SetAttribute("fpwheel", nil)
		return
	end
	if fly:IsShown() then
		if fly.how == "wheel" then
			return
		end
		ns.CloseFlyout(main)
	end
	WrapWheel(main)
	fly.useWheel, fly.at = true, nil
	ns.LayoutFlyout(main)
	local size = ns.SIZE
	local n = 0
	for _, fb in ipairs(fly.visible) do
		if fb.fpAction then
			n = n + 1
			local rad = math.rad(fb.fpAngle)
			main:SetAttribute("fpx" .. n, math.cos(rad))
			main:SetAttribute("fpy" .. n, math.sin(rad))
			main:SetAttribute("fpslot" .. n, fb.fpFly)
			main:SetAttribute("fpname" .. n, fb:GetName())
		end
	end
	for f = 1, ns.MAX_FLY do
		ns.SetActionAttributes(main, "-slot" .. f, fly.buttons[f].fpAction)
	end
	-- the same limits as WheelChoice, which lights the slots up
	main:SetAttribute("fpcos", math.cos(math.rad(math.min(180, (fly.step or 60) * 0.75))))
	main:SetAttribute("fpdead", size * CENTER_SCALE * 0.6)
	main:SetAttribute("fpbelow", WheelBelow(size))
	main:SetAttribute("fparea", AREA)
	main:SetAttribute("fpwheel", n)
end

function ns.PrepareWheels()
	for i = 1, ns.MAX_BUTTONS do
		ns.PrepareWheel(mains[i])
	end
end

local function KeepOpen(main)
	main.fpGen = (main.fpGen or 0) + 1
end

local function ScheduleClose(main)
	main.fpGen = (main.fpGen or 0) + 1
	local gen = main.fpGen
	C_Timer.After(0.25, function()
		if gen ~= main.fpGen then
			return
		end
		local fly = main.fpFlyout
		if fly:IsShown() and fly.how == "hover" and not main:IsMouseOver() and not fly:IsMouseOver() then
			ns.CloseFlyout(main)
		end
	end)
end

--------------------------------------------------------------------------------
-- Cooldown strip: flyout actions on cooldown, shown next to the main button
--------------------------------------------------------------------------------

local function StripIcon(main, n)
	local strip = main.fpStrip
	local icon = strip[n]
	if not icon then
		icon = CreateFrame("Frame", nil, bar)
		icon:SetFrameLevel(main:GetFrameLevel() + 2)
		icon:SetAlpha(STRIP_ALPHA)
		icon.tex = icon:CreateTexture(nil, "ARTWORK")
		icon.tex:SetAllPoints()
		-- full icon, uncropped, exactly like Blizzard's buff icons
		icon.cd = CreateFrame("Cooldown", nil, icon, "CooldownFrameTemplate")
		icon.cd:SetAllPoints()
		icon.cd:SetScript("OnCooldownDone", function()
			ns.RequestUpdate()
		end)
		-- "x6" when several flyout actions share this cooldown
		local holder = CreateFrame("Frame", nil, icon)
		holder:SetAllPoints()
		holder:SetFrameLevel(icon.cd:GetFrameLevel() + 1)
		icon.count = holder:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
		icon.count:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
		strip[n] = icon
	end
	return icon
end

-- Plain frames, not secure: safe to show, hide and move during combat.
function ns.UpdateStrip(main)
	local strip = main.fpStrip
	local n = 0
	-- off by default: it checks every flyout cooldown on each update
	if ns.Behavior().preview and main:IsShown() and not main.fpFlyout:IsShown() then
		local layout = ns.Layout()
		local d = DIRS[ns.FlyDir(layout)]
		local spacing = layout.spacing
		local size = ns.SIZE * STRIP_SCALE
		local fly = Entry(main.fpIndex).fly

		-- collect, merging actions that report the very same cooldown
		local entries, byKey = {}, {}
		for f = 1, ns.MAX_FLY do
			local a = fly[f]
			if a then
				local kind, id = ns.Resolve(a)
				local cd = kind and ns.GetCooldown(kind, id)
				if ns.IsCoolingDown(cd) then
					-- secret cooldowns can't be compared: never merged
					local key = cd.start and ("%.2f:%.2f"):format(cd.start, cd.duration)
					local e = key and byKey[key]
					if e then
						e.count = e.count + 1
					else
						e = { action = a, cd = cd, count = 1 }
						entries[#entries + 1] = e
						if key then
							byKey[key] = e
						end
					end
				end
			end
		end

		for _, e in ipairs(entries) do
			n = n + 1
			local icon = StripIcon(main, n)
			local offset = spacing + (n - 1) * (size + spacing)
			icon:SetScale(main:GetScale())
			icon:SetSize(size, size)
			icon:ClearAllPoints()
			icon:SetPoint(d.point, main, d.rel, d.dx * offset, d.dy * offset)
			icon.tex:SetTexture(ns.GetIcon(e.action) or ns.QUESTION_MARK)
			icon.count:SetText(e.count > 1 and ("\195\151" .. e.count) or "")
			ns.ApplyCooldown(icon.cd, e.cd)
			icon:Show()
		end
	end
	for k = n + 1, #strip do
		strip[k]:Hide()
	end
end

--------------------------------------------------------------------------------
-- Layout
--------------------------------------------------------------------------------

-- Errors here were silent in 0.2.0; report them in chat instead.
local reported = {}
function ns.Report(err)
	err = tostring(err)
	ns.lastError = err
	if not reported[err] then
		reported[err] = true
		print("|cffff4040Fetch!:|r " .. err)
	end
end

local DoApplyLayout

function ns.ApplyLayout()
	if not bar then
		return
	end
	if InCombatLockdown() then
		ns.pendingLayout = true
		return
	end
	local ok, err = pcall(DoApplyLayout)
	if not ok then
		ns.Report(err)
	end
end

-- Bar visibility, like Blizzard's bars. The state driver shows and hides
-- the bar from secure code, so it works in combat.
local VISIBILITY = {
	ALWAYS = "show",
	COMBAT = "[combat] show; hide",
	NOCOMBAT = "[combat] hide; show",
	HIDDEN = "hide",
}

function ns.ApplyVisibility()
	if ns.UpdateKeyToggle then
		ns.UpdateKeyToggle()
	end
	if not bar or InCombatLockdown() then
		return
	end
	if ns.inEditMode then
		-- always visible while editing
		UnregisterStateDriver(bar, "visibility")
		bar:Show()
		return
	end
	local layout = ns.Layout()
	if (ns.bagPeek or ns.bagOnCursor) and ns.Anchored(layout) then
		-- put away with a right click on the keyring, or while a bag is on
		-- the cursor, to reach the bags
		RegisterStateDriver(bar, "visibility", "hide")
		return
	end
	RegisterStateDriver(bar, "visibility", VISIBILITY[layout.visibility] or "show")
end

function DoApplyLayout()
	local layout = ns.Layout()
	if not layout.bagAnchor then
		ns.bagPeek = false
	end
	-- Anchored to the bag bar: one button per bag, on top of it. The bar's
	-- own place, size and button count stay saved for when it is undone.
	local slots, _, pos = nil, nil, nil
	if layout.bagAnchor then
		slots, _, pos = ns.BagSlots()
	end
	if slots then
		ns.ApplyBagLayout(bar, mains, slots, pos)
		ns.ApplyArt(bar, mains)
		ns.ApplyVisibility()
		ns.PrepareWheels()
		ns.UpdateArrows()
		ns.RequestUpdate()
		return
	end
	ns.ResetBagLevels(bar, mains)
	-- As on Blizzard's bars: Icon Size scales each button (and its flyout),
	-- Icon Padding stays the same at any size, and the bar itself isn't scaled.
	local scale = (tonumber(layout.scale) or 100) / 100
	local size, spacing = ns.SIZE * scale, layout.spacing
	local count = math.max(1, math.min(ns.MAX_BUTTONS, layout.numButtons))
	local vertical = layout.orientation == "VERTICAL"
	-- rows (columns on a vertical bar), filled like Blizzard's bars
	local lines = math.max(1, math.min(count, tonumber(layout.rows) or 1))
	local perLine = math.ceil(count / lines)
	local step = size + spacing

	bar:SetScale(1)
	bar:ClearAllPoints()
	bar:SetPoint(layout.point, UIParent, layout.point, layout.x, layout.y)
	local long = perLine * size + (perLine - 1) * spacing
	local short = lines * size + (lines - 1) * spacing
	if vertical then
		bar:SetSize(short, long)
	else
		bar:SetSize(long, short)
	end

	for i = 1, ns.MAX_BUTTONS do
		local main = mains[i]
		ns.CloseFlyout(main)
		main:ClearAllPoints()
		local along, across = (i - 1) % perLine, math.floor((i - 1) / perLine)
		-- a scaled frame's offsets are in its own scale: divide back
		main:SetScale(scale)
		main.fpFlyout:SetScale(scale)
		if vertical then
			main:SetPoint("TOPLEFT", bar, "TOPLEFT", across * step / scale, -along * step / scale)
		else
			main:SetPoint("TOPLEFT", bar, "TOPLEFT", along * step / scale, -across * step / scale)
		end
		-- Hidden buttons keep their contents but lose their action, so a
		-- keybind can't fire something you can't see.
		local enabled = i <= count
		main.fpDisabled = not enabled
		main:SetShown(enabled)
		ns.ApplyAttributes(main)
	end
	ns.ApplyArt(bar, mains)
	ns.ApplyVisibility()
	ns.PrepareWheels()
	ns.UpdateArrows()
	ns.RequestUpdate()
end

--------------------------------------------------------------------------------
-- Building
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Tooltip: beside the bar, never over a flyout.
-- Right half of the screen: left of the bar; left half: right of it.
-- Bottom half: bottoms aligned, grows up; top half: tops aligned, grows down.
--------------------------------------------------------------------------------

local TIP_GAP = 4

function ns.AnchorTooltip(owner)
	local tip = GameTooltip
	tip:SetOwner(owner, "ANCHOR_NONE")
	tip:ClearAllPoints()

	local layout = ns.Layout()
	local count = ns.Count(layout)
	local first, last = mains[1], mains[count]
	local bx, by = bar:GetCenter()
	local ux, uy = UIParent:GetCenter()
	if not bx or not ux then
		tip:SetPoint("BOTTOMRIGHT", owner, "TOPLEFT")
		return
	end
	local bs, us = bar:GetEffectiveScale(), UIParent:GetEffectiveScale()
	local onRight = bx * bs > ux * us
	local onBottom = by * bs < uy * us

	local v = onBottom and "BOTTOM" or "TOP"
	local tipPoint = v .. (onRight and "RIGHT" or "LEFT")
	local relPoint = v .. (onRight and "LEFT" or "RIGHT")
	local x = onRight and -TIP_GAP or TIP_GAP

	local anchor
	if ns.Orientation(layout) == "VERTICAL" then
		-- a sideways flyout or cooldown strip may sit on the tooltip's side
		local main = mains[owner.fpIndex]
		local dir = ns.FlyDir(layout)
		local towardTip = (onRight and dir == "LEFT") or (not onRight and dir == "RIGHT")
		if towardTip and main.fpFlyout:IsShown() then
			anchor = main.fpFlyout
		elseif towardTip then
			local strip = main.fpStrip
			for k = #strip, 1, -1 do
				if strip[k]:IsShown() then
					anchor = strip[k]
					break
				end
			end
		end
		anchor = anchor or (onBottom and last or first)
	else
		anchor = onRight and first or last
	end
	tip:SetPoint(tipPoint, anchor, relPoint, x, 0)
end

--------------------------------------------------------------------------------
-- Hold a keybind to open the flyout; keys 1 to 6 pick a slot meanwhile.
--------------------------------------------------------------------------------

local keyOwner = CreateFrame("Frame")
local cancel = CreateFrame("Button", "SetGoFetchKeyCancel", UIParent)
cancel:SetScript("OnClick", function()
	ns.CloseAll()
end)

function ns.BindChoiceKeys(main)
	if InCombatLockdown() then
		return
	end
	ClearOverrideBindings(keyOwner)
	local list = main.fpFlyout.visible or {}
	for n = 1, math.min(6, #list) do
		local fb = list[n]
		if fb.fpAction then
			local key = tostring(n)
			SetOverrideBindingClick(keyOwner, true, key, fb:GetName(), "LeftButton")
			if fb.fpHotKey then
				fb.fpHotKey:SetText(key)
				fb.fpHotKey:Show()
			end
		end
	end
	SetOverrideBindingClick(keyOwner, true, "ESCAPE", "SetGoFetchKeyCancel", "LeftButton")
end

function ns.ReleaseChoiceKeys(main)
	if InCombatLockdown() then
		return
	end
	ClearOverrideBindings(keyOwner)
	for f = 1, ns.MAX_FLY do
		local hk = main.fpFlyout.buttons[f].fpHotKey
		if hk then
			hk:SetText("")
			hk:Hide()
		end
	end
end

local function IsKeyPress()
	return not IsMouseButtonDown("LeftButton")
end

-- Called from PreClick of a main button. Returns true when the click must
-- not fire its action.
local function HandleHold(main, down)
	local mode = ns.Behavior().holdMode
	if mode ~= "HOLD" and mode ~= "STICKY" then
		return false
	end
	local fly = main.fpFlyout
	if down then
		if not IsKeyPress() then
			return false
		end
		if fly:IsShown() and fly.how == "key" then
			-- pressing the key again closes a flyout left open
			main.fpCloseOnUp = true
			return false
		end
		if not HasFlyContent(main.fpIndex) then
			return false
		end
		main.fpHoldGen = (main.fpHoldGen or 0) + 1
		local gen = main.fpHoldGen
		main.fpKeyDown = true
		main.fpUsedSlot = nil
		C_Timer.After((ns.Behavior().holdDelay or 250) / 1000, function()
			if gen == main.fpHoldGen and main.fpKeyDown and not InCombatLockdown() then
				main.fpHeld = true
				ns.OpenFlyout(main, "key")
				ns.BindChoiceKeys(main)
			end
		end)
		return false
	end
	-- key released
	main.fpKeyDown = false
	main.fpHoldGen = (main.fpHoldGen or 0) + 1
	if main.fpCloseOnUp then
		main.fpCloseOnUp = nil
		ns.CloseFlyout(main)
		return true
	end
	if main.fpHeld then
		main.fpHeld = nil
		-- a slot was used with keys 1 to 6 while held: the release is only
		-- the end of the hold, never the main action
		local usedSlot = main.fpUsedSlot
		main.fpUsedSlot = nil
		local fly = main.fpFlyout
		if fly.wheel and fly:IsShown() then
			local choice = fly.choice
			TrackWheel(main, false)
			-- a slot already used (keys 1 to 6, or a click): letting go
			-- uses nothing, not even the slot under the mouse
			if usedSlot then
				if mode == "HOLD" then
					ns.CloseFlyout(main)
				end
				return true
			end
			if type(choice) == "table" then
				-- this very click uses the chosen slot instead of the button
				-- (put back in PostClick)
				main.fpRedirect = choice.fpAction
				ns.ApplyAttributes(main)
				ns.CloseFlyout(main)
				-- safety net, as in Suppress
				C_Timer.After(1, function()
					if main.fpRedirect and not InCombatLockdown() then
						main.fpRedirect = nil
						ns.ApplyAttributes(main)
					end
				end)
				return false
			elseif choice == "center" or choice == nil then
				-- the middle: the main action; "Stays open" keeps the wheel
				-- for a click instead. Not after a slot used with a key.
				if usedSlot then
					if mode == "HOLD" then
						ns.CloseFlyout(main)
					end
					return true
				end
				if mode == "HOLD" then
					ns.CloseFlyout(main)
					return false
				end
				return true
			end
			ns.CloseFlyout(main)
			return true
		end
		if mode == "HOLD" then
			ns.CloseFlyout(main)
		end
		return true
	end
	return false
end

local function Suppress(self)
	self.fpSuppress = true
	self:SetAttribute("*type1", nil)
	self:SetAttribute("fpwheel", nil)
	-- safety net in case the button up never reaches us
	C_Timer.After(1, function()
		if self.fpSuppress and not InCombatLockdown() then
			self.fpSuppress = nil
			ns.ApplyAttributes(self)
		end
	end)
end

-- this click acts on the button's release, not its press; back to normal in
-- PostClick, when a drag starts (SetSlot), or after a while
local function Defer(self)
	self.fpDeferred = true
	self:SetAttribute("useOnKeyDown", false)
	C_Timer.After(5, function()
		if self.fpDeferred and not InCombatLockdown() then
			self.fpDeferred = nil
			ns.ApplyAttributes(self)
		end
	end)
end

--------------------------------------------------------------------------------
-- Button scripts
--------------------------------------------------------------------------------

local function OnEnter(self)
	local main = mains[self.fpIndex]
	if self.fpIsMain and ns.InQuickKeybind() and self.QuickKeybindButtonOnEnter then
		self:QuickKeybindButtonOnEnter()
		return
	end
	-- (none while the wheel is still unseen)
	if main.fpFlyout.how ~= "wheel" or main.fpFlyout.revealed then
		ns.ShowTooltip(self)
	end
	KeepOpen(main)
	ns.TouchSticky(main)
	-- a wheel slot under the mouse: its ring lights up
	if self ~= main and main.fpFlyout.wheel and main.fpFlyout.choice ~= self
		and not (main.fpFlyout.how == "wheel" and main.fpFlyout.used) then
		ns.SetRing(self, "focus")
	end
	if self == main then
		MaybeHoverOpen(main)
	end
end

local function OnLeave(self)
	if self.fpIsMain and self.QuickKeybindButtonOnLeave then
		self:QuickKeybindButtonOnLeave()
	end
	GameTooltip:Hide()
	ScheduleClose(mains[self.fpIndex])
	ns.TouchSticky(mains[self.fpIndex])
	local fly = mains[self.fpIndex].fpFlyout
	if not self.fpIsMain and fly.wheel and fly.choice ~= self then
		ns.SetRing(self, "default")
	end
end

local function PreClick(self, button, down)
	if down then
		-- remember whether this click came from the mouse or a key
		self.fpMouseClick = IsMouseButtonDown("LeftButton")
	end
	if InCombatLockdown() or self.fpSuppress then
		return
	end
	if button ~= "LeftButton" then
		return
	end
	-- Quick Keybind mode: clicks bind keys, they never cast.
	if ns.InQuickKeybind() then
		Suppress(self)
		return
	end
	-- Carrying an action: place it instead of casting.
	if ns.CursorAction() then
		Suppress(self)
		ns.DropOn(self)
		return
	end
	-- A mouse press that may become a drag (bars unlocked, or the pick up
	-- key held): with "cast on key down" it would use the action at once,
	-- a potion drunk while picking it up. This one click acts on release.
	if down and self.fpMouseClick and self.fpAction
		and (not GetCVarBool("lockActionBars") or IsModifiedClick("PICKUPACTION")) then
		Defer(self)
		return
	end
	if self.fpIsMain and ns.Behavior().instant then
		-- the secure click, right after this, opens the wheel
		if down and not self:IsMouseOver() then
			ns.PrepareWheel(self)
		end
	elseif self.fpIsMain and HandleHold(self, down) then
		Suppress(self)
	end
end

local function PostClick(self, button, down)
	ns.UpdateChecked(self)
	-- as the secure code has it (SLOT_CLICK)
	if not self.fpIsMain and button == "LeftButton" and mains[self.fpIndex].fpFlyout.how == "wheel" then
		mains[self.fpIndex].fpFlyout.used = true
		ns.SetRing(self, "default")
	end
	if down and self.fpIsMain and self.QuickKeybindButtonOnClick and ns.InQuickKeybind() then
		self:QuickKeybindButtonOnClick(button, down)
	end
	if down then
		return
	end
	-- a wheel slot chosen with the mouse was used through this button, or
	-- this click waited for the release
	if self.fpRedirect or self.fpDeferred then
		self.fpRedirect, self.fpDeferred = nil, nil
		ns.ApplyAttributes(self)
	end
	if self.fpSuppress then
		self.fpSuppress = nil
		ns.ApplyAttributes(self)
		return
	end
	if InCombatLockdown() or ns.InQuickKeybind() then
		return
	end
	local main = mains[self.fpIndex]
	if self == main then
		if button == "RightButton" then
			ns.ToggleFlyout(main)
		end
	elseif button == "LeftButton" then
		local fly = main.fpFlyout
		if fly.how == "wheel" then
			-- open until its key is let go, as in combat
			return
		elseif fly.how ~= "key" then
			ns.CloseFlyout(main)
		elseif self.fpMouseClick and ns.Behavior().holdMode == "STICKY" then
			-- opened by a key: keys 1 to 6 keep it open, a mouse click closes it
			ns.CloseFlyout(main)
		else
			-- a slot chosen with a key counts as activity
			ns.TouchSticky(main)
			-- and, while the button's key is held, letting go of it no
			-- longer uses the main action (HandleHold)
			if main.fpHeld then
				main.fpUsedSlot = true
			end
		end
	end
end

-- A drag let go here: the button's up click comes right after, and would
-- fire what was just dropped (a potion drunk), so it is held off as in PreClick.
local function OnReceiveDrag(self)
	if not InCombatLockdown() and ns.CursorAction() and not self.fpSuppress then
		Suppress(self)
	end
	ns.DropOn(self)
end

local function OnDragStart(self)
	ns.DragFrom(self)
end

local function Hook(btn)
	btn:SetScript("OnEnter", OnEnter)
	btn:SetScript("OnLeave", OnLeave)
	btn:SetScript("PreClick", PreClick)
	btn:SetScript("PostClick", PostClick)
	btn:SetScript("OnReceiveDrag", OnReceiveDrag)
	btn:SetScript("OnDragStart", OnDragStart)
end

function ns.BuildBar()
	bar = CreateFrame("Frame", "SetGoFetchBar", UIParent)
	bar:SetClampedToScreen(true)
	bar:SetSize(1, 1)
	ns.bar = bar
	bar:SetScript("OnShow", function()
		ns.RequestUpdate()
		ns.WatchRange()
	end)
	bar:SetScript("OnHide", function()
		ns.WatchRange()
	end)

	for i = 1, ns.MAX_BUTTONS do
		local main = ns.CreateActionButton("SetGoFetchButton" .. i, bar, true)
		main.fpIndex = i
		Hook(main)

		local fly = CreateFrame("Frame", "SetGoFetchFlyout" .. i, bar, "BackdropTemplate")
		-- above every bar, and kept there: a parent's strata change (the bar
		-- anchoring to the bags) would otherwise carry it along
		fly:SetFrameStrata("DIALOG")
		if fly.SetFixedFrameStrata then
			fly:SetFixedFrameStrata(true)
		end
		fly:EnableMouse(true)
		fly:Hide()
		if not ns.CreateFlyoutArt(fly) and fly.SetBackdrop then
			fly:SetBackdrop({
				bgFile = "Interface\\Buttons\\WHITE8x8",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
				edgeSize = 8,
				insets = { left = 2, right = 2, top = 2, bottom = 2 },
			})
			fly:SetBackdropColor(0, 0, 0, 0.8)
			fly:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
		end
		fly:SetScript("OnEnter", function()
			KeepOpen(main)
			ns.TouchSticky(main)
		end)
		fly:SetScript("OnLeave", function()
			ScheduleClose(main)
			ns.TouchSticky(main)
		end)
		fly.buttons = {}
		for f = 1, ns.MAX_FLY do
			local fb = ns.CreateActionButton("SetGoFetchFlyout" .. i .. "Button" .. f, fly, false)
			fb.fpIndex = i
			fb.fpFly = f
			Hook(fb)
			fly.buttons[f] = fb
		end
		-- the wheel's middle: the main button's action, as a slot of its own
		-- (a drop on it changes the main button)
		local center = ns.CreateActionButton("SetGoFetchFlyout" .. i .. "Center", fly, false)
		center.fpIndex = i
		center.fpCenter = true
		Hook(center)
		center:Hide()
		fly.center = center

		main.fpFlyout = fly
		main.fpStrip = {}
		mains[i] = main
	end

	local size = mains[1]:GetWidth()
	ns.SIZE = (size and size >= 1) and size or 45
	-- where the bar sits among other frames, for when it leaves the bag bar
	ns.baseStrata, ns.baseLevel = bar:GetFrameStrata(), bar:GetFrameLevel()

	if EventRegistry and QuickKeybindButtonTemplateMixin then
		local function ModeChanged(enabled)
			if enabled then
				ns.CloseAll()
			end
			for i = 1, ns.MAX_BUTTONS do
				local main = mains[i]
				if main.DoModeChange then
					pcall(main.DoModeChange, main, enabled)
				end
				if main.UpdateMouseWheelHandler then
					pcall(main.UpdateMouseWheelHandler, main)
				end
			end
		end
		EventRegistry:RegisterCallback("QuickKeybindFrame.QuickKeybindModeEnabled", function()
			ModeChanged(true)
		end, ns)
		EventRegistry:RegisterCallback("QuickKeybindFrame.QuickKeybindModeDisabled", function()
			ModeChanged(false)
		end, ns)
	end
end

function ns.LoadActions()
	for i = 1, ns.MAX_BUTTONS do
		local entry = Entry(i)
		local main = mains[i]
		main.fpAction = entry.action
		ns.ApplyAttributes(main)
		for f = 1, ns.MAX_FLY do
			local fb = main.fpFlyout.buttons[f]
			fb.fpAction = entry.fly[f]
			ns.ApplyAttributes(fb)
		end
		main.fpFlyout.center.fpAction = entry.action
		ns.ApplyAttributes(main.fpFlyout.center)
	end
	ns.PrepareWheels()
	ns.UpdateHotkeys()
	ns.UpdateArrows()
	ns.RequestUpdate()
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

local events = CreateFrame("Frame")

-- pcall: an event the Forever client doesn't know would otherwise error
local function Register(event, unit)
	if unit then
		pcall(events.RegisterUnitEvent, events, event, unit)
	else
		pcall(events.RegisterEvent, events, event)
	end
end

local handlers = {}

function handlers.PLAYER_REGEN_DISABLED()
	-- Last moment before the lockdown: flyouts are secure, close them now.
	-- An instant wheel stays: letting go of its key closes it in combat too.
	for i = 1, ns.MAX_BUTTONS do
		if mains[i].fpFlyout.how ~= "wheel" then
			ns.CloseFlyout(mains[i])
		end
	end
	ns.PrepareWheels()
end

function handlers.PLAYER_REGEN_ENABLED()
	-- a bag picked up or dropped in combat
	ns.CheckBagOnCursor()
	if ns.pendingLayout then
		ns.pendingLayout = false
		ns.ApplyLayout()
	end
	if ns.pendingAttributes then
		ns.pendingAttributes = false
		for i = 1, ns.MAX_BUTTONS do
			ns.ApplyAttributes(mains[i])
			for f = 1, ns.MAX_FLY do
				ns.ApplyAttributes(mains[i].fpFlyout.buttons[f])
			end
			ns.ApplyAttributes(mains[i].fpFlyout.center)
		end
		ns.PrepareWheels()
	end
	ns.UpdateArrows()
	ns.RequestUpdate()
end

function handlers.PLAYER_ENTERING_WORLD()
	-- the bag buttons have their place on screen by now
	if ns.Layout().bagAnchor then
		ns.ApplyLayout()
	end
	ns.UpdateHotkeys()
	ns.UpdateArrows() -- the bar's half of the screen is known by now
	ns.RequestUpdate()
end

-- the bag bar's place on screen changes with the UI scale
function handlers.UI_SCALE_CHANGED()
	ns.BagRelayout()
end
handlers.DISPLAY_SIZE_CHANGED = handlers.UI_SCALE_CHANGED

function handlers.UPDATE_BINDINGS()
	ns.UpdateHotkeys()
end

function handlers.PLAYER_TARGET_CHANGED()
	ns.UpdateRanges()
	ns.WatchRange()
end

function handlers.MODIFIER_STATE_CHANGED()
	for i = 1, ns.MAX_BUTTONS do
		local main = mains[i]
		if main:IsShown() and main:IsMouseOver() then
			MaybeHoverOpen(main)
		end
	end
end

-- Only a left click outside closes an open flyout. The right button never
-- does (holding it turns the camera); a right click on the flyout's own
-- button still toggles it, through PostClick. "While held" ignores the
-- mouse; only releasing the key closes it.
function handlers.GLOBAL_MOUSE_DOWN(button)
	if button ~= "LeftButton" then
		return
	end
	local sticky = ns.Behavior().holdMode == "STICKY"
	for i = 1, ns.MAX_BUTTONS do
		local main = mains[i]
		local fly = main.fpFlyout
		if fly:IsShown() then
			if fly.how == "click" then
				if not main:IsMouseOver() and not fly:IsMouseOver() then
					ns.CloseFlyout(main)
				end
			elseif fly.how == "key" and sticky then
				if not fly:IsMouseOver() then
					ns.CloseFlyout(main)
				end
			end
		end
	end
end

function handlers.CURSOR_CHANGED()
	-- empty buttons show while an action is carried
	ns.RequestUpdate()
	if InCombatLockdown() then
		return
	end
	ns.CheckBagOnCursor()
	for i = 1, ns.MAX_BUTTONS do
		local main = mains[i]
		if main.fpFlyout:IsShown() then
			ns.LayoutFlyout(main)
		elseif main:IsShown() and main:IsMouseOver() then
			MaybeHoverOpen(main)
		end
	end
end

local REFRESH = {
	"SPELL_UPDATE_COOLDOWN", "BAG_UPDATE_COOLDOWN", "ACTIONBAR_UPDATE_COOLDOWN",
	"SPELL_UPDATE_USABLE", "ACTIONBAR_UPDATE_USABLE", "SPELL_UPDATE_CHARGES",
	"BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED", "UPDATE_MACROS", "SPELLS_CHANGED",
	"CURRENT_SPELL_CAST_CHANGED", "START_AUTOREPEAT_SPELL", "STOP_AUTOREPEAT_SPELL",
	"UPDATE_SHAPESHIFT_FORM",
}

local function RegisterEvents()
	for event in pairs(handlers) do
		Register(event)
	end
	for _, event in ipairs(REFRESH) do
		Register(event)
	end
	Register("UNIT_INVENTORY_CHANGED", "player")
	events:SetScript("OnEvent", function(_, event, ...)
		local handler = handlers[event]
		if handler then
			handler(...)
		else
			ns.RequestUpdate()
		end
	end)
	ns.WatchRange()
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
	if name ~= ADDON then
		return
	end
	self:UnregisterEvent("ADDON_LOADED")
	ns.InitDB()
	ns.WatchLayouts()
	-- switched off in SetGo!: no bar, only the settings page
	if SetGo and SetGo.ModuleOn and not SetGo.ModuleOn("fetch") then
		return
	end
	ns.BuildBar()
	ns.HookBags()
	ns.SetupEditMode()
	ns.ApplyLayout()
	ns.LoadActions()
	RegisterEvents()
end)
