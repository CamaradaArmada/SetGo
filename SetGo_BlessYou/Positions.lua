local _, ns = ...
local LEM = ns.LibEditMode

--------------------------------------------------------------------------------
-- Where BlessYou!'s windows are: the reminder and the minimized reminders.
-- Moved in Edit Mode only, each by a box of its own (LibEditMode) that stands
-- for the window while Edit Mode is open; the real ones are hidden meanwhile. A box snaps as SetGo!'s own
-- bars do (its EditBoxes.lua): to the screen, the grid and the other frames. The places are options like the others (ns.PlaceSettings), so
-- SetGo! keeps them for each Edit Mode layout.
--   Kept in SetGoBlessDB.pos and miniPos: { point, point, x, y };
--   none: where it starts.
--------------------------------------------------------------------------------

local DB = { button = "pos", mini = "miniPos" }
local START = {
	button = { point = "CENTER", x = 0, y = -180 },
	mini = { point = "CENTER", x = 170, y = -180 },
}
local POINTS = { CENTER = true, TOP = true, BOTTOM = true, LEFT = true, RIGHT = true,
	TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true }

local frames, movers = {}, {}
ns.movers = movers -- for SetGo!'s Edit Mode menu, which hides them while it's closed

local function PlaceOne(f, key, set)
	local pos = SetGoBlessDB and SetGoBlessDB[DB[key]]
	f:ClearAllPoints()
	if type(pos) == "table" and POINTS[pos[1]] then
		f:SetPoint(pos[1], UIParent, POINTS[pos[2]] and pos[2] or pos[1], tonumber(pos[3]) or 0, tonumber(pos[4]) or 0)
	elseif key == "mini" and set.button then
		-- never moved: right of the reminder
		f:SetPoint("LEFT", set.button, "RIGHT", 6, 0)
	else
		local s = START[key]
		f:SetPoint(s.point, UIParent, s.point, s.x, s.y)
	end
end

local function Place(key)
	-- the reminder can't move in combat (it casts)
	if InCombatLockdown() then
		return
	end
	if frames[key] then
		PlaceOne(frames[key], key, frames)
	end
	if movers[key] then
		PlaceOne(movers[key], key, movers)
	end
end

local function Round(v)
	return math.floor((tonumber(v) or 0) + 0.5)
end

local function Keep(key, point, x, y)
	SetGoBlessDB[DB[key]] = { point, point, Round(x), Round(y) }
	Place(key)
end

-- a window, once it's made
function ns.AddWindow(key, frame)
	frames[key] = frame
	frame:SetClampedToScreen(true)
	Place(key)
end

-- The places as options, one text each ("CENTER:0:-180", or "" where it
-- starts), for SetGo! to keep
function ns.PlaceSettings()
	local list = {}
	for _, key in ipairs({ "button", "mini" }) do
		local s = SetGo.Pseudo("SETGO_BLESS_POS_" .. key, "", "", "", function()
			local pos = SetGoBlessDB[DB[key]]
			if type(pos) ~= "table" or not POINTS[pos[1]] then
				return ""
			end
			return ("%s:%d:%d"):format(pos[1], Round(pos[3]), Round(pos[4]))
		end, function(v)
			local point, x, y = tostring(v):match("^(%u+):(%-?%d+):(%-?%d+)$")
			if point and POINTS[point] then
				Keep(key, point, x, y)
			else
				SetGoBlessDB[DB[key]] = nil
				Place(key)
			end
		end)
		s.smNoDefault = true -- the page's defaults leave the windows in place
		list[#list + 1] = s
	end
	return list
end

-- let go: where it snaps, if anywhere
local function Snap(key, mover)
	local point, _, _, x, y = mover:GetPoint(1)
	if not point then
		return
	end
	local dx, dy = SetGo.SnapDelta(mover)
	if dx ~= 0 or dy ~= 0 then
		Keep(key, point, x + dx, y + dy)
	end
end

-- list = { { key, name, width, height, draw = function(box) } };
-- onEdit(open): Edit Mode opened or closed
function ns.SetupEditMode(list, onEdit)
	if not (LEM and LEM.AddFrame) then
		return
	end
	for _, e in ipairs(list) do
		local key = e.key
		local m = CreateFrame("Frame", nil, UIParent)
		m:SetSize(e.width, e.height)
		m:SetFrameStrata("MEDIUM")
		m:SetClampedToScreen(true)
		e.draw(m)
		m:Hide()
		movers[key] = m
		table.insert(SetGo.snapFrames, m)
		Place(key)
		LEM:AddFrame(m, function(_, _, point, x, y)
			Keep(key, point, x, y)
		end, START[key], e.name)
		local sel = LEM.frameSelections and LEM.frameSelections[m]
		if sel then
			sel:HookScript("OnDragStart", function()
				if not InCombatLockdown() then
					SetGo.SnapLines(m)
				end
			end)
			sel:HookScript("OnDragStop", function()
				SetGo.SnapLines(nil)
				if not InCombatLockdown() then
					Snap(key, m)
				end
			end)
			-- too small for its name: the box's own window says it
			if e.width < 60 and sel.Label then
				sel.Label:SetAlpha(0)
			end
		end
	end
	local function Edit(open)
		ns.editing = open
		SetGo.SnapLines(nil)
		for _, m in pairs(movers) do
			m:SetShown(open)
		end
		onEdit(open)
	end
	LEM:RegisterCallback("enter", function()
		Edit(true)
	end)
	LEM:RegisterCallback("exit", function()
		Edit(false)
	end)
end
