local _, ns = ...
local Try = ns.Try
local TW = ns.TW
local LEM = ns.LibEditMode

--------------------------------------------------------------------------------
-- SetGo!'s own bars (the game menu, the experience bar) in Edit Mode: a box
-- to drag and a window with their options (LibEditMode), and Blizzard's bars
-- out of sight meanwhile.
--   Where a bar is goes with its other options, per Edit Mode layout, as a
--   text: "BOTTOM:0:4", in UIParent's units. Until it is moved it sits where
--   Blizzard's own is (b.start).
--   Blizzard's bars only go invisible and stop taking the mouse: they stay
--   where they are, as Blizzard lays other bars out around them.
--------------------------------------------------------------------------------

local POINTS = { CENTER = true, TOP = true, BOTTOM = true, LEFT = true, RIGHT = true,
	TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true }
local RANGE = 10 -- how close, in UIParent's units, before a box snaps

local boxes = {} -- frame = { var, name, start, settings, onEdit, default }

function ns.ScaleOf(frame)
	local s, u = frame:GetEffectiveScale(), UIParent:GetEffectiveScale()
	return s and u and u > 0 and s / u or 1
end

-- where Blizzard's bar is, as an anchor for one of ours w x h (UIParent's
-- units) over its middle: from the nearest side of the screen, so ours grows
-- away from it
function ns.StartOver(frame, w, h)
	local l, b, fw, fh = frame:GetRect()
	if not (l and fw and fw > 0) then
		return nil
	end
	local s = ns.ScaleOf(frame)
	l, b, fw, fh = l * s, b * s, fw * s, fh * s
	local W, H = UIParent:GetSize()
	local cx, cy = l + fw / 2, b + fh / 2
	local px, x, py, y = "", cx - W / 2, "", cy - H / 2
	if cx > W * 2 / 3 then
		px, x = "RIGHT", l + fw - W
	elseif cx < W / 3 then
		px, x = "LEFT", l
	end
	if cy > H * 2 / 3 then
		py, y = "TOP", cy + h / 2 - H
	elseif cy < H / 3 then
		py, y = "BOTTOM", cy - h / 2
	end
	local point = py .. px
	return point ~= "" and point or "CENTER", x, y
end

local function Saved(b)
	local v = ns.db and TW.Store(b.var)[b.var]
	local point, x, y = tostring(v or ""):match("^(%u+):(%-?[%d%.]+):(%-?[%d%.]+)$")
	x, y = tonumber(x), tonumber(y)
	if point and POINTS[point] and x and y then
		return point, x, y
	end
end

function ns.PlaceBox(frame)
	local b = boxes[frame]
	if not b or (frame:IsProtected() and InCombatLockdown()) then
		return
	end
	local scale = frame:GetScale()
	local sp, sx, sy = b.start()
	-- Reset Position goes back over Blizzard's
	b.default.point, b.default.x, b.default.y = sp or "CENTER", (sx or 0) / scale, (sy or 0) / scale
	local point, x, y = Saved(b)
	if not point then
		point, x, y = sp or "CENTER", sx or 0, sy or 0
	end
	frame:ClearAllPoints()
	frame:SetPoint(point, UIParent, point, x / scale, y / scale)
end

-- x, y: in the frame's own units, as SetPoint takes them
local function Keep(frame, point, x, y)
	local b = boxes[frame]
	local d = b.default
	if not ns.db then
		return
	end
	local text
	if not (point == d.point and math.abs(x - d.x) < 0.01 and math.abs(y - d.y) < 0.01) then
		local scale = frame:GetScale()
		text = ("%s:%.1f:%.1f"):format(point, x * scale, y * scale)
	end
	TW.Store(b.var, true)[b.var] = text
end

--------------------------------------------------------------------------------
-- Snapping, as Fetch!'s bar does (its Snap.lua), while Blizzard's "Snap"
-- option is on: to the grid while it shows, to the screen's edges and centre,
-- and to the other frames, side by side or lined up. Where they are is only
-- read, so nothing of Blizzard's is touched. A line shows where it will snap;
-- it snaps on release.
--------------------------------------------------------------------------------

ns.snapFrames = {} -- the modules' boxes (BlessYou!'s), to snap to as well

local ghosts = {} -- frame = { on, alpha: the one Blizzard wants }

local function Call(obj, method, ...)
	if obj and type(obj[method]) == "function" then
		local ok, value = pcall(obj[method], obj, ...)
		if ok then
			return value
		end
	end
end

-- Blizzard's "Snap" checkbox. If this client doesn't say, snap.
local function SnapOn()
	local manager = EditModeManagerFrame
	local value = Call(manager, "IsSnapEnabled")
	if value == nil then
		local check = manager and manager.EnableSnapCheckButton
		value = Call(check, "IsControlChecked")
		if value == nil and check and check.Button then
			value = Call(check.Button, "GetChecked")
		end
	end
	return value ~= false
end

-- The grid's spacing while it is shown, or nil.
local function GridSpacing()
	local manager = EditModeManagerFrame
	local grid = manager and manager.Grid
	if not grid or not grid:IsShown() then
		return nil
	end
	local spacing = Call(grid, "GetGridSpacing") or grid.gridSpacing or Call(manager, "GetGridSpacing")
	if type(spacing) == "number" and spacing > 0 then
		return spacing
	end
end

-- a frame's sides in UIParent's units, or nil if it has no place on screen
local function Sides(frame)
	local l, b, w, h = frame:GetRect()
	if not l or not w or w <= 0 or h <= 0 then
		return nil
	end
	local s = ns.ScaleOf(frame)
	l, b, w, h = l * s, b * s, w * s, h * s
	return { l = l, r = l + w, b = b, t = b + h, cx = l + w / 2, cy = b + h / 2 }
end

-- a bar of Blizzard's that ours stands in for: not there to be seen
local function Ghostly(frame)
	local g, s = ghosts[frame], frame.Selection and ghosts[frame.Selection]
	return g and g.on or s and s.on or frame.GetEffectiveAlpha and frame:GetEffectiveAlpha() == 0
end

-- Blizzard's Edit Mode frames on screen, our other bars and Fetch!'s
local function Targets(me)
	local list, seen = {}, {}
	local function Add(frame)
		if frame and frame ~= me and not seen[frame] and frame.IsVisible and frame:IsVisible() then
			seen[frame] = true
			local r = not Ghostly(frame) and Sides(frame)
			if r then
				list[#list + 1] = r
			end
		end
	end
	local manager = EditModeManagerFrame
	if manager and type(manager.registeredSystemFrames) == "table" then
		for _, frame in ipairs(manager.registeredSystemFrames) do
			Add(frame)
		end
	end
	local magnet = EditModeMagnetismManager
	if magnet and type(magnet.magneticFrames) == "table" then
		for frame in pairs(magnet.magneticFrames) do
			if type(frame) == "table" then
				Add(frame)
			end
		end
	end
	for frame in pairs(boxes) do
		Add(frame)
	end
	Add(SetGoFetchNS and SetGoFetchNS.bar)
	for _, frame in ipairs(ns.snapFrames) do
		Add(frame)
	end
	return list
end

-- Closest snap on one axis: candidates are { from = our edge, to = line }.
local function Best(candidates)
	local delta, line
	for _, c in ipairs(candidates) do
		local d = c.to - c.from
		if math.abs(d) <= RANGE and (not delta or math.abs(d) < math.abs(delta)) then
			delta, line = d, c.to
		end
	end
	return delta or 0, line
end

-- How far to move the bar to snap, and the lines it snaps to.
local function SnapDelta(bar)
	if not SnapOn() then
		return 0, 0
	end
	local me = Sides(bar)
	if not me then
		return 0, 0
	end
	local W, H = UIParent:GetSize()
	local xs, ys = {}, {}
	local function X(from, to)
		xs[#xs + 1] = { from = from, to = to }
	end
	local function Y(from, to)
		ys[#ys + 1] = { from = from, to = to }
	end

	-- screen edges and centre
	X(me.l, 0); X(me.r, W); X(me.cx, W / 2)
	Y(me.b, 0); Y(me.t, H); Y(me.cy, H / 2)

	-- grid lines, outwards from the centre of the screen
	local spacing = GridSpacing()
	if spacing then
		for _, edge in ipairs({ me.l, me.r, me.cx }) do
			X(edge, W / 2 + math.floor((edge - W / 2) / spacing + 0.5) * spacing)
		end
		for _, edge in ipairs({ me.b, me.t, me.cy }) do
			Y(edge, H / 2 + math.floor((edge - H / 2) / spacing + 0.5) * spacing)
		end
	end

	-- Blizzard's frames: only those beside us (within range on the other axis)
	for _, o in ipairs(Targets(bar)) do
		if me.b < o.t + RANGE and me.t > o.b - RANGE then
			X(me.l, o.r); X(me.r, o.l)
			X(me.l, o.l); X(me.r, o.r); X(me.cx, o.cx)
		end
		if me.l < o.r + RANGE and me.r > o.l - RANGE then
			Y(me.b, o.t); Y(me.t, o.b)
			Y(me.b, o.b); Y(me.t, o.t); Y(me.cy, o.cy)
		end
	end

	local dx, lineX = Best(xs)
	local dy, lineY = Best(ys)
	return dx, dy, lineX, lineY
end

local overlay, lineX, lineY, dragged
local function Drag(frame)
	dragged = frame
	if not overlay then
		if not frame then
			return
		end
		overlay = CreateFrame("Frame", nil, UIParent)
		overlay:SetAllPoints(UIParent)
		overlay:SetFrameStrata("TOOLTIP")
		overlay:Hide()
		lineX = overlay:CreateTexture(nil, "OVERLAY")
		lineX:SetColorTexture(1, 0.82, 0, 0.8)
		lineX:SetWidth(2)
		lineY = overlay:CreateTexture(nil, "OVERLAY")
		lineY:SetColorTexture(1, 0.82, 0, 0.8)
		lineY:SetHeight(2)
		local elapsed = 0
		overlay:SetScript("OnUpdate", function(self, dt)
			if InCombatLockdown() or not dragged then
				dragged = nil
				self:Hide()
				return
			end
			elapsed = elapsed + dt
			if elapsed < 0.05 then
				return
			end
			elapsed = 0
			local _, _, x, y = SnapDelta(dragged)
			lineX:SetShown(x ~= nil)
			if x then
				lineX:ClearAllPoints()
				lineX:SetPoint("TOP", UIParent, "TOPLEFT", x, 0)
				lineX:SetPoint("BOTTOM", UIParent, "BOTTOMLEFT", x, 0)
			end
			lineY:SetShown(y ~= nil)
			if y then
				lineY:ClearAllPoints()
				lineY:SetPoint("LEFT", UIParent, "BOTTOMLEFT", 0, y)
				lineY:SetPoint("RIGHT", UIParent, "BOTTOMRIGHT", 0, y)
			end
		end)
	end
	if frame then
		lineX:Hide()
		lineY:Hide()
	end
	overlay:SetShown(frame ~= nil)
end

-- for the modules' own boxes: BlessYou!'s
ns.SnapDelta, ns.SnapLines = SnapDelta, Drag

-- let go after a drag (the library has placed and saved it already)
local function Snap(frame)
	local point, _, _, x, y = frame:GetPoint(1)
	if not point then
		return
	end
	local dx, dy = SnapDelta(frame)
	if dx ~= 0 or dy ~= 0 then
		local scale = frame:GetScale()
		x, y = x + dx / scale, y + dy / scale
		frame:ClearAllPoints()
		frame:SetPoint(point, UIParent, point, x, y)
		Keep(frame, point, x, y)
	end
	if boxes[frame].onMove then
		Try(boxes[frame].onMove)
	end
end

-- def = { var, name, start = function() return point, x, y end,
--   settings = LibEditMode's list, onEdit, onMove = function() end (optional) }
function ns.AddBox(frame, def)
	def.default = { point = "CENTER", x = 0, y = 0 }
	boxes[frame] = def
	frame:SetClampedToScreen(true)
end

-- the options changed on SetGo!'s page: Edit Mode's window shows them too
function ns.RefreshBox(frame)
	if ns.boxesEditing and LEM and LEM.RefreshFrameSettings then
		Try(LEM.RefreshFrameSettings, LEM, frame)
	end
end

local function Setup()
	if not (LEM and LEM.AddFrame) then
		return
	end
	for frame, b in pairs(boxes) do
		LEM:AddFrame(frame, function(f, _, point, x, y)
			Keep(f, point, x, y)
			if b.onMove then
				Try(b.onMove)
			end
		end, b.default, b.name)
		LEM:AddFrameSettings(frame, b.settings)
		local sel = LEM.frameSelections and LEM.frameSelections[frame]
		if sel then
			sel:HookScript("OnDragStart", function()
				if not InCombatLockdown() then
					Drag(frame)
				end
			end)
			sel:HookScript("OnDragStop", function()
				Drag(nil)
				if not InCombatLockdown() then
					Snap(frame)
				end
			end)
		end
	end
	local function Edit(on)
		ns.boxesEditing = on
		Drag(nil)
		for _, b in pairs(boxes) do
			if b.onEdit then
				Try(b.onEdit)
			end
		end
	end
	LEM:RegisterCallback("enter", function()
		Edit(true)
	end)
	LEM:RegisterCallback("exit", function()
		Edit(false)
	end)
end

--------------------------------------------------------------------------------
-- Blizzard's bars out of sight
--------------------------------------------------------------------------------

local setting = false

function ns.Ghost(frame, on)
	if not frame then
		return
	end
	local g = ghosts[frame]
	if not g then
		if not on then
			return
		end
		g = {}
		ghosts[frame] = g
		-- Blizzard giving it an alpha again: kept for later
		hooksecurefunc(frame, "SetAlpha", function(self, alpha)
			if g.on and not setting then
				g.alpha = alpha
				setting = true
				self:SetAlpha(0)
				setting = false
			end
		end)
	end
	if on and not g.on then
		g.on, g.alpha = true, frame:GetAlpha()
		setting = true
		frame:SetAlpha(0)
		setting = false
	elseif not on and g.on then
		g.on = false
		frame:SetAlpha(g.alpha or 1)
	end
end

local mice = {} -- frame = { on, had }
local settingMouse = false

function ns.NoMouse(frame, on)
	if not (frame and frame.EnableMouse) then
		return
	end
	local m = mice[frame]
	if not m then
		if not on then
			return
		end
		m = {}
		mice[frame] = m
		hooksecurefunc(frame, "EnableMouse", function(self, want)
			if m.on and not settingMouse then
				m.had = want and true or false
				settingMouse = true
				self:EnableMouse(false)
				settingMouse = false
			end
		end)
	end
	if on and not m.on then
		m.on, m.had = true, frame:IsMouseEnabled()
		settingMouse = true
		frame:EnableMouse(false)
		settingMouse = false
	elseif not on and m.on then
		m.on = false
		frame:EnableMouse(m.had)
	end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function()
	Try(Setup)
end)
