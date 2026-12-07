local _, ns = ...

--------------------------------------------------------------------------------
-- Bar art (an Edit Mode option, per layout), drawn as Blizzard's action bar
-- 1 is: the frame around the bar, the slot art in each button, and the
-- divider between buttons while the padding is at its minimum (within each
-- row or column). Flyouts always have the frame, slot art and dividers.
--   No end caps: Forever has those as an option of bar 1.
--   The pieces (atlases, sizes, the frame, the slots, the dividers) are the
--   core's (SetGo!'s Art.lua), shared with the UI Tweaks.
--   Only the look is shared with bar 1: padding, size, rows and the art
--   toggle stay Fetch!'s own.
--   Anchored to the bag bar there is no art, only the slot background, so
--   the bags don't show through empty buttons.
--------------------------------------------------------------------------------

local Art = SetGo.Art
local Slots, PlaceDivider, HideAll = Art.Slots, Art.PlaceDivider, Art.HideAll
local MIN_SPACING = Art.MIN_SPACING

function ns.ArtOn(layout)
	layout = layout or ns.Layout()
	return layout.barArt == true and not ns.Anchored(layout)
end

local frameArt
local function FrameArt(bar)
	if frameArt == nil then
		frameArt = Art.FrameTexture(bar) or false
	end
	return frameArt or nil
end

--------------------------------------------------------------------------------
-- Dividers
--------------------------------------------------------------------------------

-- The bar: buttons run left to right (horizontal) or top to bottom
-- (vertical), in rows (columns) of perLine.
local barDividers = {}
local function ApplyDividers(bar, mains, layout, on)
	local keep = {}
	local show = on and (tonumber(layout.spacing) or MIN_SPACING) <= MIN_SPACING
	if show then
		local count = ns.Count(layout)
		local lines = math.max(1, math.min(count, tonumber(layout.rows) or 1))
		local perLine = math.ceil(count / lines)
		local side = ns.Orientation(layout) == "VERTICAL" and "TOP" or "LEFT"
		local scale = (tonumber(layout.scale) or 100) / 100
		for i = 2, count do
			-- not the first button of a row
			if (i - 1) % perLine ~= 0 then
				local d = PlaceDivider(barDividers, bar, i, mains[i], side)
				if d then
					d:SetScale(scale)
					keep[d] = true
				end
			end
		end
	end
	HideAll(barDividers, keep)
end

--------------------------------------------------------------------------------
-- Flyouts: bar 1's art, always (so the flyout stands out), padding 2
--------------------------------------------------------------------------------

-- the side of each next slot that faces the one before it
local FLY_SIDE = { UP = "BOTTOM", DOWN = "TOP", LEFT = "RIGHT", RIGHT = "LEFT" }

function ns.FlyoutFrameArt(fly)
	local frame = Art.FrameTexture(fly)
	if not frame then
		return false
	end
	frame:Show()
	fly.art = { frame = frame }
	fly.dividers = {}
	return true
end

--------------------------------------------------------------------------------
-- Wheel: round slots, each in a ring, and no frame or dividers
--------------------------------------------------------------------------------

-- Blizzard's round mask (portraits)
local CIRCLE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
-- the gamepad's round flyout slot: a ring per slot in three states, each
-- checked with AtlasExists; without them, the minimap button border
local RING = {
	default = "gamepad-flyout-circular-slot-normal",
	focus = "gamepad-flyout-circular-slot-over",
	selected = "gamepad-flyout-circular-slot-selected",
}
local RING_FILE = "Interface\\Minimap\\MiniMap-TrackingBorder"
-- The wheel's proportions, open to tuning by hand while the wheel is open:
--   /run SetGoFetchNS.wheelArt.ring=1.3 SetGoFetchNS.RefreshWheel()
--   size: the icon against the slot (1: the slot's size, 1.3: 30% bigger)
--   zoom: the picture inside the circle (1: all of it, 1.5: 50% closer;
--         1 to 3)
--   ring: the round slot's width against the icon's (its height follows the
--         atlas's own proportions, so it is never stretched)
--   x, y: the round slot moved off the icon's centre, in icon sizes (for an
--         atlas whose hole is not in its middle)
--   inner: the space between the middle slot and the others (Bar.lua)
--   gap: the space between each two of the others (Bar.lua)
--   (inner and gap in slot sizes, the button's size without its ring)
ns.wheelArt = { size = 0.8, zoom = 1.1, ring = 1.9, x = 0, y = 0, inner = 0.2, gap = 0.4 }

-- The round mask: the first of these atlases the client has (CircleMask is
-- Forever's), else the portraits' mask file. ns.wheelArt.mask (an atlas or
-- a file) overrides them all, to try others by hand.
local CIRCLE_ATLASES = { "CircleMask", "CircleMaskScalable" }
local function SetCircle(mask)
	local name = ns.wheelArt.mask
	if name and Art.AtlasExists(name) then
		mask:SetAtlas(name)
		return
	elseif name then
		mask:SetTexture(name, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		return
	end
	for _, atlas in ipairs(CIRCLE_ATLASES) do
		if Art.AtlasExists(atlas) then
			mask:SetAtlas(atlas)
			return
		end
	end
	mask:SetTexture(CIRCLE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
end

local function RingAtlas()
	if Art.AtlasExists(RING.default) then
		return RING.default
	end
end

local function RoundParts(fb)
	local r = fb.fpRound
	if r then
		return r
	end
	r = {}
	local icon = fb.fpIcon or fb
	r.mask = fb:CreateMaskTexture()
	SetCircle(r.mask)
	r.mask:SetAllPoints(fb)
	-- the round slot, behind the icon
	r.ring = fb:CreateTexture(nil, "BACKGROUND", nil, -1)
	r.atlas = RingAtlas()
	if r.atlas then
		r.ring:SetAtlas(r.atlas)
		-- height against width, from the atlas itself
		local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(r.atlas)
		if info and info.width and info.width > 0 and info.height and info.height > 0 then
			r.aspect = info.height / info.width
		end
	else
		r.ring:SetTexture(RING_FILE)
	end
	r.ring:Hide()
	fb.fpRound = r
	return r
end

-- a region's anchors, kept to put back
local function SavePoints(region)
	local list = {}
	for i = 1, region:GetNumPoints() do
		list[i] = { region:GetPoint(i) }
	end
	return list
end

local function RestorePoints(region, list)
	region:ClearAllPoints()
	for _, p in ipairs(list) do
		region:SetPoint(unpack(p))
	end
end

-- the button's square states (highlight, pressed, checked, equipped border):
-- hidden on the wheel, whose round slot shows them instead
local function Squares(fb)
	return { fb:GetHighlightTexture(), fb:GetPushedTexture(), fb.GetCheckedTexture and fb:GetCheckedTexture(),
		fb:GetNormalTexture(), fb.fpBorder }
end

-- a slot round (the wheel) or square again (the line); out of combat
function ns.SetRound(fb, on)
	local r = on and RoundParts(fb) or fb.fpRound
	if not r then
		return
	end
	local icon, cd = fb.fpIcon, fb.fpCooldown
	if on ~= (r.on or false) then
		if on then
			-- the icon (and its cooldown) bigger than the slot, cut round
			r.iconPoints = icon and SavePoints(icon)
			r.cdPoints = cd and SavePoints(cd)
			if icon then
				-- the template's own (square) mask off: with it on, the
				-- round one doesn't cut (one mask per texture, it seems)
				r.oldMasks = {}
				for i = icon:GetNumMaskTextures(), 1, -1 do
					local m = icon:GetMaskTexture(i)
					if m and m ~= r.mask then
						r.oldMasks[#r.oldMasks + 1] = m
						icon:RemoveMaskTexture(m)
					end
				end
				icon:AddMaskTexture(r.mask)
			end
		else
			if icon then
				icon:RemoveMaskTexture(r.mask)
				for _, m in ipairs(r.oldMasks or {}) do
					icon:AddMaskTexture(m)
				end
				r.oldMasks = nil
				RestorePoints(icon, r.iconPoints or {})
			end
			if cd and r.cdPoints then
				RestorePoints(cd, r.cdPoints)
			end
		end
		r.on = on
	end
	for _, tex in pairs(Squares(fb)) do
		tex:SetAlpha(on and 0 or 1)
	end
	local w = ns.wheelArt
	if icon then
		if on then
			-- zoom 1 shows it all; past 1, each side is cut off evenly
			local zoom = math.max(1, math.min(3, tonumber(w.zoom) or 1))
			local z = (1 - 1 / zoom) / 2
			icon:SetTexCoord(z, 1 - z, z, 1 - z)
		else
			icon:SetTexCoord(0, 1, 0, 1)
		end
	end
	if on then
		ns.SetRing(fb, "default")
		SetCircle(r.mask)
		local size = fb:GetWidth()
		-- the icon: square, centred on the slot
		local iconSize = size * math.max(0.2, tonumber(w.size) or 1)
		if icon then
			-- held by two corners, past the button's edge (or inside it):
			-- SetSize alone doesn't stick on the template's icon
			local out = (iconSize - size) / 2
			icon:ClearAllPoints()
			icon:SetPoint("TOPLEFT", fb, "TOPLEFT", -out, out)
			icon:SetPoint("BOTTOMRIGHT", fb, "BOTTOMRIGHT", out, -out)
			-- the mask the same, on the button (not on the icon)
			r.mask:ClearAllPoints()
			r.mask:SetPoint("TOPLEFT", fb, "TOPLEFT", -out, out)
			r.mask:SetPoint("BOTTOMRIGHT", fb, "BOTTOMRIGHT", out, -out)
			if cd then
				cd:ClearAllPoints()
				cd:SetAllPoints(icon)
			end
		end
		r.ring:ClearAllPoints()
		if r.atlas then
			-- the round slot: centred on the icon, in the atlas's proportions
			local ringW = iconSize * (w.ring or 1)
			r.ring:SetSize(ringW, ringW * (r.aspect or 1))
			r.ring:SetPoint("CENTER", fb, "CENTER", iconSize * (w.x or 0), iconSize * (w.y or 0))
		else
			-- the minimap border: a 50 px ring around an 18 px icon, its
			-- middle 16 px right of and 15 px below the texture's corner
			local k = size / 18
			r.ring:SetSize(50 * k, 50 * k)
			r.ring:SetPoint("TOPLEFT", fb, "CENTER", -16 * k, 15 * k)
		end
	end
	r.ring:SetShown(on)
	if cd and cd.SetSwipeTexture then
		cd:SetSwipeTexture(on and CIRCLE or "Interface\\Buttons\\WHITE8X8")
		if cd.SetUseCircularEdge then
			cd:SetUseCircularEdge(on)
		end
	end
end

-- a wheel slot's ring: "default", "focus" (mouse over it) or "selected"
-- (picked with the mouse while the key is held)
function ns.SetRing(fb, state)
	local r = fb.fpRound
	if not (r and r.atlas) then
		return
	end
	local name = RING[state] or RING.default
	if not Art.AtlasExists(name) then
		name = RING.default
	end
	r.ring:SetAtlas(name)
end

-- After the flyout is laid out (fly.visible: its shown slots, in order).
function ns.ApplyFlyoutArt(fly, dir)
	local frame = fly.art and fly.art.frame
	if fly.wheel then
		if frame then
			frame:Hide()
		elseif fly.SetBackdropColor then
			fly:SetBackdropColor(0, 0, 0, 0)
			fly:SetBackdropBorderColor(0, 0, 0, 0)
		end
		if fly.dividers then
			HideAll(fly.dividers, {})
		end
		for _, fb in ipairs(fly.buttons) do
			Slots(fb).art:Hide()
			Slots(fb).background:Hide()
			ns.SetRound(fb, true)
		end
		if fly.center then
			-- the template's square slot background off (Slots hides both)
			local slots = Slots(fly.center)
			slots.art:Hide()
			slots.background:Hide()
			ns.SetRound(fly.center, true)
		end
		return
	end
	if frame then
		frame:Show()
	elseif fly.SetBackdropColor then
		fly:SetBackdropColor(0, 0, 0, 0.8)
		fly:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
	end
	for _, fb in ipairs(fly.buttons) do
		ns.SetRound(fb, false)
	end
	local keep = {}
	local side = FLY_SIDE[dir] or "BOTTOM"
	for n, fb in ipairs(fly.visible or {}) do
		Slots(fb).art:Show()
		if n > 1 and fly.dividers then
			local d = PlaceDivider(fly.dividers, fly, n, fb, side)
			if d then
				keep[d] = true
			end
		end
	end
	if fly.dividers then
		HideAll(fly.dividers, keep)
	end
end

-- Redraws the open wheels after a change to ns.wheelArt (by hand, with /run).
function ns.RefreshWheel()
	if InCombatLockdown() then
		return
	end
	for i = 1, ns.MAX_BUTTONS do
		local fly = ns.mains[i] and ns.mains[i].fpFlyout
		if fly and fly.wheel then
			ns.ApplyFlyoutArt(fly)
		end
	end
end

-- Flyouts stay in DIALOG whatever the bar's strata (for clients without
-- fixed strata).
function ns.FixFlyStrata(mains)
	for i = 1, ns.MAX_BUTTONS do
		local fly = mains[i] and mains[i].fpFlyout
		if fly and fly:GetFrameStrata() ~= "DIALOG" then
			fly:SetFrameStrata("DIALOG")
		end
	end
end

--------------------------------------------------------------------------------

-- Out of combat (from ApplyLayout): textures and plain frames only.
function ns.ApplyArt(bar, mains)
	local layout = ns.Layout()
	local on = ns.ArtOn(layout)
	local anchored = ns.Anchored(layout)
	local frame = FrameArt(bar)
	if frame then
		frame:SetShown(on)
	end
	for i = 1, ns.MAX_BUTTONS do
		local slots = Slots(mains[i])
		slots.art:SetShown(on)
		slots.background:SetShown(anchored and not on)
	end
	ApplyDividers(bar, mains, layout, on)
end
