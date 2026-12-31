local ADDON, ns = ...
local Try = ns.Try

--------------------------------------------------------------------------------
-- Minimap buttons (an Interface Tweak): the other addons' minimap buttons,
-- gathered in the Quick Menu (Quick.lua), right under its row of shortcuts,
-- with no label; the window grows to hold them.
--   Kept with the Edit Mode layout's tweaks (Tweaks\Core.lua, ns.TweaksStore):
--     SETGO_TWEAK_MMB: gathering on (None: off)
--     SETGO_TWEAK_MMB_KEEP: { [id] = true } the ones left on the minimap.
--   What isn't kept is gathered, so a button that shows up later is
--   gathered by itself while any is.
--   LibDBIcon buttons (most addons): hidden on the minimap and drawn again
--   here from their data object (icon, click, tooltip); the addon's own
--   settings are left alone. Other buttons on the minimap: moved here, and
--   put back where they were when let go.
--   Never: Blizzard's (calendar, mail, tracking, zoom, the expansion's,
--   the addon compartment) and SetGo!'s own (it opens the Quick Menu).
--   Gathered and let go out of combat only.
--------------------------------------------------------------------------------

local VAR_ON = "SETGO_TWEAK_MMB"
local VAR_KEEP = "SETGO_TWEAK_MMB_KEEP"

-- as the Quick Menu's (Quick.lua): its width and padding
local FRAME_W = 260
local PAD = 14
local CW = FRAME_W - 2 * PAD - 10
local CELL = 36
local HEAD = 0 -- no label: right under the shortcuts
local BOTTOM = 6

-- names that are Blizzard's (or ours)
local NOT_ADDONS = { "Minimap", "MiniMap", "GameTime", "TimeManager", "QueueStatus", "ExpansionLandingPage",
	"GarrisonLandingPage", "AddonCompartment", "Calendar", "HybridMinimap", "SetGo", "LibDBIcon10_",
	-- Questie's marks on the map (its button is a LibDBIcon one)
	"QuestieFrame" }

local mm = {}
ns.MinimapButtons = mm

local win
local ours = {} -- [id] = our button (LibDBIcon ones)
local moved = {} -- [frame] = { parent, points } (the others, while here)
local hooked = {} -- [LibDBIcon button] = true
local PutBack -- below

local function DBI()
	return LibStub and LibStub("LibDBIcon-1.0", true)
end

local function LDB()
	return LibStub and LibStub("LibDataBroker-1.1", true)
end

local function Store(write)
	return ns.TweaksStore and ns.TweaksStore(write) or {}
end

function mm.On()
	return ns.db ~= nil and Store()[VAR_ON] == true
end

local function Keep()
	local s = Store()
	if type(s[VAR_KEEP]) ~= "table" then
		s[VAR_KEEP] = {}
	end
	return s[VAR_KEEP]
end

local function Gathered(id)
	return mm.On() and not Keep()[id]
end

--------------------------------------------------------------------------------
-- Finding them
--------------------------------------------------------------------------------

local function Blizzard(name)
	for _, prefix in ipairs(NOT_ADDONS) do
		if name:sub(1, #prefix) == prefix then
			return true
		end
	end
	return false
end

-- The marks other addons put on the minimap (quests, herbs, waypoints) are
-- buttons too, but not minimap buttons. HereBeDragons keeps a list of its
-- (minimapPins, by icon): LibStub's copies, and Questie's own (a module of
-- its loader).
local function MapPins()
	local set = {}
	local function Add(lib)
		if type(lib) == "table" and type(lib.minimapPins) == "table" then
			for icon in pairs(lib.minimapPins) do
				set[icon] = true
			end
		end
	end
	if LibStub then
		Add(LibStub("HereBeDragons-Pins-2.0", true))
		Add(LibStub("HereBeDragons-Pins-1.0", true))
	end
	local loader = _G.QuestieLoader
	if type(loader) == "table" and loader.ImportModule then
		local ok, pins = pcall(loader.ImportModule, loader, "HBDPins")
		if ok then
			Add(pins)
		end
	end
	return set
end

-- smaller than this: a mark on the map, not a button (minimap buttons
-- are about 31)
local MIN_SIZE = 20

local function Label(name)
	return (name:gsub("MinimapButton$", ""):gsub("Button$", ""))
end

-- a minimap button of another addon: a named button, not Blizzard's, not
-- protected, not a mark on the map, button sized
local function IsButton(f, pins)
	local name = f.GetName and f:GetName()
	local kind = f.GetObjectType and f:GetObjectType()
	if not name or not (kind == "Button" or kind == "CheckButton") or Blizzard(name) then
		return false
	end
	if (f.IsProtected and f:IsProtected()) or pins[f] then
		return false
	end
	local w, h = f:GetSize()
	return (tonumber(w) or 0) >= MIN_SIZE and (tonumber(h) or 0) >= MIN_SIZE
end

-- the other buttons on the minimap (not LibDBIcon's)
local function OtherButtons()
	local list, seen = {}, {}
	local pins = MapPins()
	local function Look(parent)
		if not parent or not parent.GetChildren then
			return
		end
		for _, f in ipairs({ parent:GetChildren() }) do
			if not seen[f] and IsButton(f, pins) then
				seen[f] = true
				list[#list + 1] = { id = "frame:" .. f:GetName(), label = Label(f:GetName()), frame = f }
			end
		end
	end
	Look(Minimap)
	Look(_G.MinimapBackdrop)
	Look(_G.MinimapCluster)
	-- already moved here: still theirs, unless they turn out not to be
	-- buttons (a mark taken before this check): back where they were
	local wrong = {}
	for f in pairs(moved) do
		if not seen[f] then
			if IsButton(f, pins) then
				seen[f] = true
				list[#list + 1] = { id = "frame:" .. f:GetName(), label = Label(f:GetName()), frame = f }
			else
				wrong[#wrong + 1] = f
			end
		end
	end
	for _, f in ipairs(wrong) do
		PutBack(f)
	end
	return list
end

-- every button there is now: { id, label, ldb or frame }, by name
function mm.List()
	local list = {}
	local icon = DBI()
	local broker = LDB()
	if icon and icon.GetButtonList then
		for _, name in ipairs(icon:GetButtonList() or {}) do
			if name ~= ADDON then
				local obj = broker and broker:GetDataObjectByName(name)
				list[#list + 1] = { id = "ldb:" .. name, label = (obj and obj.label) or name, name = name, obj = obj }
			end
		end
	end
	for _, e in ipairs(OtherButtons()) do
		list[#list + 1] = e
	end
	table.sort(list, function(a, b)
		return tostring(a.label):lower() < tostring(b.label):lower()
	end)
	return list
end

--------------------------------------------------------------------------------
-- Our copy of a LibDBIcon button: LibDBIcon's look, the data object's icon,
-- click and tooltip
--------------------------------------------------------------------------------

local function Icon(b)
	local obj = b.obj
	if not obj then
		return
	end
	b.icon:SetTexture(obj.icon or 134400)
	local c = obj.iconCoords
	if type(c) == "table" then
		b.icon:SetTexCoord(c[1] or 0, c[2] or 1, c[3] or 0, c[4] or 1)
	else
		b.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
	end
	b.icon:SetVertexColor(obj.iconR or 1, obj.iconG or 1, obj.iconB or 1)
end

local function OurButton(e)
	local b = ours[e.id]
	if b then
		b.obj = e.obj or b.obj
		return b
	end
	b = CreateFrame("Button", nil, win.grid)
	b:SetSize(31, 31)
	b:RegisterForClicks("AnyUp")
	local bg = b:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(24, 24)
	bg:SetPoint("CENTER")
	bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetSize(18, 18)
	b.icon:SetPoint("CENTER")
	local border = b:CreateTexture(nil, "OVERLAY")
	border:SetSize(50, 50)
	border:SetPoint("TOPLEFT")
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	b.obj = e.obj
	b:SetScript("OnClick", function(self, button)
		if self.obj and self.obj.OnClick then
			Try(self.obj.OnClick, self, button)
		end
	end)
	b:SetScript("OnEnter", function(self)
		local obj = self.obj
		if not obj then
			return
		end
		if obj.OnTooltipShow then
			GameTooltip:SetOwner(self, "ANCHOR_LEFT")
			Try(obj.OnTooltipShow, GameTooltip)
			GameTooltip:Show()
		elseif obj.OnEnter then
			Try(obj.OnEnter, self)
		end
	end)
	b:SetScript("OnLeave", function(self)
		if self.obj and self.obj.OnLeave then
			Try(self.obj.OnLeave, self)
		end
		GameTooltip:Hide()
	end)
	ours[e.id] = b
	return b
end

-- a LibDBIcon button on the minimap: hidden while gathered (and kept so
-- when its addon shows it again)
local function HideOnMinimap(name, gathered)
	local icon = DBI()
	local button = icon and icon.GetMinimapButton and icon:GetMinimapButton(name)
	if not button then
		return
	end
	if not hooked[button] then
		hooked[button] = true
		hooksecurefunc(button, "Show", function(self)
			if Gathered("ldb:" .. name) and not InCombatLockdown() then
				self:Hide()
			end
		end)
	end
	if gathered then
		button:Hide()
	elseif not (button.db and button.db.hide) then
		-- back, unless its addon hides it
		button:Show()
	end
end

--------------------------------------------------------------------------------
-- The other buttons: moved here and back
--------------------------------------------------------------------------------

local function SavePoints(f)
	local list = {}
	for i = 1, f:GetNumPoints() do
		list[i] = { f:GetPoint(i) }
	end
	return list
end

function PutBack(f)
	local was = moved[f]
	if not was then
		return
	end
	moved[f] = nil
	f:SetParent(was.parent)
	f:ClearAllPoints()
	for _, p in ipairs(was.points) do
		f:SetPoint(unpack(p))
	end
end

--------------------------------------------------------------------------------
-- The window
--------------------------------------------------------------------------------

-- The section: a plain frame with the buttons, under the Quick Menu's
-- shortcuts. Made hidden on UIParent (the other buttons wait in it, off
-- the minimap); in the Quick Menu while it is open.
local function Build()
	win = CreateFrame("Frame", "SetGoMinimapButtons", UIParent)
	win:SetSize(FRAME_W, HEAD + CELL)
	win.grid = CreateFrame("Frame", nil, win)
	win.grid:SetPoint("TOPLEFT", win, "TOPLEFT", PAD, -HEAD)
	win.grid:SetPoint("BOTTOMRIGHT", win, "BOTTOMRIGHT", -PAD, BOTTOM)
	win:Hide()
end

-- the Quick Menu its own size again (no section)
local function Shrink(quick)
	if quick and quick.SetSection then
		quick.SetSection(0)
	end
end

-- the gathered ones in the grid, in rows, as many as fit across; how many
local function Fill()
	local cols = math.max(1, math.floor(CW / CELL))
	local n = 0
	local placed = {}
	for _, e in ipairs(mm.List()) do
		if Gathered(e.id) then
			local b
			if e.name then
				b = OurButton(e)
				Icon(b)
			else
				b = e.frame
				if not moved[b] then
					moved[b] = { parent = b:GetParent() or Minimap, points = SavePoints(b) }
				end
				b:SetParent(win.grid)
			end
			n = n + 1
			placed[n] = b
			b:Show()
		end
	end
	-- each row centred, as the shortcuts above
	for i, b in ipairs(placed) do
		local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
		local inRow = math.min(cols, n - row * cols)
		b:ClearAllPoints()
		b:SetPoint("CENTER", win.grid, "TOP", -1 + (col - (inRow - 1) / 2) * CELL, -(row * CELL + CELL / 2))
	end
	-- ours no longer gathered
	for id, b in pairs(ours) do
		if not Gathered(id) then
			b:Hide()
		end
	end
	win.count = n
	win.rows = math.ceil(n / cols)
	return n
end

-- the minimap as the option says: gathered ones off it (into the hidden
-- window), the rest back; the window again if the Quick Menu is open
function mm.Apply()
	if not ns.db then
		return
	end
	if InCombatLockdown() then
		mm.pending = true
		return
	end
	if not win then
		Build()
	end
	for _, e in ipairs(mm.List()) do
		local gathered = Gathered(e.id)
		if e.name then
			HideOnMinimap(e.name, gathered)
		elseif not gathered then
			PutBack(e.frame)
		end
	end
	Fill()
	local quick = _G.SetGoQuickFrame
	if quick and quick:IsShown() then
		mm.Show(quick)
	else
		win:Hide()
		Shrink(quick)
	end
end

-- the Quick Menu opened: the section under its shortcuts, when anything is
-- gathered and its plus is open; the options go down that much (SetSection)
function mm.Show(quick)
	-- in combat: the ones already here
	local fighting = InCombatLockdown()
	if fighting and not (win and win.count) then
		Shrink(quick)
		return
	end
	if not win then
		Build()
	end
	if not mm.On() or (fighting and win.count or Fill()) == 0 then
		win:Hide()
		-- none gathered: no plus
		quick.SetSection(0)
		return
	end
	-- away, until the plus is clicked
	if not quick.SectionOpen() then
		win:Hide()
		quick.SetSection(0, true)
		return
	end
	-- in the Quick Menu: its scale and strata, and hidden with it
	if win:GetParent() ~= quick then
		win:SetParent(quick)
	end
	win:SetFrameLevel(quick:GetFrameLevel() + 5)
	local h = HEAD + win.rows * CELL + BOTTOM
	win:ClearAllPoints()
	win:SetPoint("TOPLEFT", quick, "TOPLEFT", 0, -quick.sectionTop)
	win:SetSize(FRAME_W, h)
	quick.SetSection(h, true)
	win:Show()
end

--------------------------------------------------------------------------------
-- The option (Interface Tweaks): None, All, then a box per button
--------------------------------------------------------------------------------

function mm.Pick(what)
	local s = Store(true)
	if what == "NONE" then
		s[VAR_ON] = nil
	elseif what == "ALL" then
		s[VAR_ON] = true
		s[VAR_KEEP] = {}
	end
	mm.Apply()
end

function mm.Toggle(id)
	local s = Store(true)
	local list = mm.List()
	if not mm.On() then
		-- from None: only this one
		s[VAR_ON] = true
		local keep = {}
		for _, e in ipairs(list) do
			if e.id ~= id then
				keep[e.id] = true
			end
		end
		s[VAR_KEEP] = keep
	else
		local keep = Keep()
		keep[id] = not keep[id] or nil
		-- none left: None
		local any = false
		for _, e in ipairs(list) do
			if not keep[e.id] then
				any = true
			end
		end
		if not any then
			s[VAR_ON] = nil
			s[VAR_KEEP] = {}
		end
	end
	mm.Apply()
end

function mm.IsGathered(id)
	return Gathered(id)
end

-- the choices, in a menu: the UI Tweaks' dropdown and the menu of
-- SetGo!'s minimap button. done: after each one
function mm.Menu(root, done)
	local function Done()
		if InCombatLockdown() then
			ns.Print(ns.L.MSG_COMBAT)
		end
		done()
	end
	root:CreateRadio(ns.TW.T.MMB_NONE, function()
		return not mm.On()
	end, function()
		mm.Pick("NONE")
		Done()
	end)
	root:CreateRadio(ns.TW.T.MMB_ALL, function()
		if not mm.On() then
			return false
		end
		for _, e in ipairs(mm.List()) do
			if not mm.IsGathered(e.id) then
				return false
			end
		end
		return true
	end, function()
		mm.Pick("ALL")
		Done()
	end)
	local list = mm.List()
	if #list > 0 then
		root:CreateDivider()
	end
	for _, e in ipairs(list) do
		root:CreateCheckbox(tostring(e.label), function()
			return mm.IsGathered(e.id)
		end, function()
			mm.Toggle(e.id)
			Done()
		end)
	end
end

--------------------------------------------------------------------------------

-- the Quick Menu opening (its frame is made the first time)
if ns.ToggleQuick then
	hooksecurefunc(ns, "ToggleQuick", function()
		local quick = _G.SetGoQuickFrame
		if quick and quick:IsShown() then
			mm.Show(quick)
		end
	end)
end

ns.ApplyMinimapButtons = mm.Apply

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_LOGIN" then
		-- after the addons have made their buttons
		C_Timer.After(2, mm.Apply)
		local icon = DBI()
		if icon and icon.RegisterCallback then
			-- a button made later: gathered at once while gathering is on
			icon.RegisterCallback(mm, "LibDBIcon_IconCreated", function()
				C_Timer.After(0, mm.Apply)
			end)
		end
	elseif mm.pending then
		mm.pending = nil
		mm.Apply()
	end
end)
