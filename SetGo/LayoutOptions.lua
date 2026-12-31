local _, ns = ...
local Try = ns.Try
local TW = ns.TW

--------------------------------------------------------------------------------
-- Options kept per Edit Mode layout: Fetch!'s, Hide!'s, Speak!'s and
-- BlessYou!'s (where its windows are, too), and the UI Tweaks. Each layout has its own; changing layout puts its own on.
--   The modules know nothing of it: they keep one set, the one in use, as
--   always. Here it is read when the layout is left (or at logout) into
--   SetGoDB.layoutOptions[layout], and the next layout's is put on.
--   The UI Tweaks read SetGoDB.tweakLayouts[layout] directly
--   (Tweaks\Core.lua).
--   layout = "preset:2" or "layout:<name>" (Tweaks\Core.lua, LayoutKey).
--
-- The first time, every layout there is starts from what the player had
-- (layoutOptions.default); one made later starts from the one in use.
-- They go with a profile's layout too (Layouts.lua, layoutData.options): this
-- file answers there as a module does (ns.layoutOptions).
-- Which modules are on stays the account's, and so do the options that need
-- a reload (ACCOUNT): changing layout never asks for one.
--------------------------------------------------------------------------------

-- the modules' keys, and how their variables start
ns.LAYOUT_MODULES = { fetch = true, hide = true, chat = true, bless = true }
local PREFIXES = { "^SETGO_FP_", "^SETGO_HIDE_", "^SETGO_SPEAK_", "^SETGO_BLESS_" }
local ACCOUNT = { SETGO_SPEAK_chatSize = true, SETGO_SPEAK_buttons = true }

-- an option of these modules: not a profile's any more
function ns.NotInProfiles(var)
	if type(var) == "string" then
		for _, prefix in ipairs(PREFIXES) do
			if var:find(prefix) then
				return true
			end
		end
	end
	return false
end

local function Kept(var)
	return ns.NotInProfiles(var) and not ACCOUNT[var]
end

local function Simple(v)
	local t = type(v)
	return t == "boolean" or t == "number" or t == "string"
end

local function Copy(t)
	local out = {}
	for k, v in pairs(type(t) == "table" and t or {}) do
		out[k] = type(v) == "table" and Copy(v) or v
	end
	return out
end

-- [variable] = setting, of the modules installed
local function Vars()
	local vars = {}
	for var, setting in pairs(ns.ModuleVars()) do
		if Kept(var) then
			vars[var] = setting
		end
	end
	return vars
end

local owner -- the layout whose options are on now (nil: not known yet)

local function All()
	return ns.db.layoutOptions
end

local function Snapshot()
	local out = {}
	for var, setting in pairs(Vars()) do
		local v = Try(setting.GetValue, setting)
		if Simple(v) then
			out[var] = v
		end
	end
	return out
end

-- what is on now, into its layout (a module not loaded keeps what it had)
local function Save()
	local all = ns.db and All()
	if not (owner and all) then
		return
	end
	local t = type(all[owner]) == "table" and all[owner] or {}
	for var, v in pairs(Snapshot()) do
		t[var] = v
	end
	all[owner] = t
end

-- Puts a layout's options on, only the ones that differ. More than once: an
-- option may change another (a Hide! rule taken away frees its frames); the
-- rules themselves first.
local function Put(want)
	local vars = Vars()
	ns.applyingModules = true
	for _ = 1, 3 do
		local list = {}
		for var, setting in pairs(vars) do
			local v = want[var]
			if v ~= nil and not ns.Same(Try(setting.GetValue, setting), v) then
				list[#list + 1] = var
			end
		end
		if #list == 0 then
			break
		end
		table.sort(list, function(a, b)
			local ra, rb = a:find("_ON$") ~= nil, b:find("_ON$") ~= nil
			if ra ~= rb then
				return ra
			end
			return a < b
		end)
		for _, var in ipairs(list) do
			Try(vars[var].SetValue, vars[var], want[var])
		end
	end
	ns.applyingModules = nil
end

--------------------------------------------------------------------------------
-- Following the layout
--------------------------------------------------------------------------------

-- an option the layouts don't have yet (a new one, a module added): what the
-- player has now, in every layout
local filled = false
local function Fill()
	if filled then
		return
	end
	filled = true
	local now = Snapshot()
	for _, t in pairs(All()) do
		if type(t) == "table" then
			for var, v in pairs(now) do
				if t[var] == nil then
					t[var] = v
				end
			end
		end
	end
end

-- the first time on the account: what the player has now, for everyone; the
-- first time on a character: its layouts start from that
local function Seed()
	if type(ns.db.layoutOptions) ~= "table" then
		ns.db.layoutOptions = { default = Snapshot() }
	end
	if ns.charDB.layoutsSeeded then
		return
	end
	local all = All()
	for _, l in ipairs((ns.GetLayouts())) do
		local key = TW.KeyOf(l)
		if type(all[key]) ~= "table" then
			all[key] = Copy(all.default)
		end
	end
	ns.charDB.layoutsSeeded = true
end

-- One of the player's layouts renamed: its options go with it. Seen as the
-- same list with a single name changed.
local names
local function Renamed()
	local now = {}
	for _, l in ipairs((ns.GetLayouts())) do
		if not l.preset then
			now[#now + 1] = l.name
		end
	end
	local before = names
	names = now
	if not before or #before ~= #now then
		return
	end
	local at
	for i, name in ipairs(now) do
		if name ~= before[i] then
			if at then
				return
			end
			at = i
		end
	end
	if not at then
		return
	end
	local from, to = "layout:" .. tostring(before[at]), "layout:" .. tostring(now[at])
	local all, tweaks = All(), ns.db.tweakLayouts
	if all[to] ~= nil then
		return -- it has its own (a profile's)
	end
	if owner == from then
		Save()
		owner = to
	end
	all[to], all[from] = all[from], nil
	if type(tweaks) == "table" and tweaks[to] == nil then
		tweaks[to], tweaks[from] = tweaks[from], nil
	end
end

local waiting = false -- for combat to end

local function Sync()
	if not (ns.db and ns.charDB) then
		return
	end
	if InCombatLockdown() then
		waiting = true
		return
	end
	waiting = false
	TW.layoutCache.stamp = nil
	local key, sure = TW.LayoutKey()
	-- the game can't say yet: what is on stays, the next event tries again
	if not sure then
		return
	end
	TW.Migrate()
	Seed()
	Fill()
	Renamed()
	if key == owner then
		-- the game can name another layout for a moment (a loading screen, a
		-- spec change): bars laid out just then followed that one's art
		Try(TW.ApplyBars)
		return
	end
	Save()
	local all, tweaks = All(), ns.db.tweakLayouts
	if type(all[key]) == "table" then
		Put(all[key])
	else
		-- a new layout: starts as the one in use
		all[key] = Snapshot()
		if tweaks[key] == nil then
			tweaks[key] = Copy(owner and tweaks[owner] or tweaks.default)
		end
	end
	owner = key
	ns.ApplyTweaks()
	Try(ns.ApplyMinimapButtons)
	if ns.Refresh then
		Try(ns.Refresh)
	end
end

local queued = false
local function Queue()
	if queued then
		return
	end
	queued = true
	-- after Blizzard has laid things out for it
	C_Timer.After(0, function()
		queued = false
		Sync()
	end)
end

--------------------------------------------------------------------------------
-- With a profile's layout (Layouts.lua), by the layout's name: the options
-- and the tweaks together, by variable; tweaks = true: it has the tweaks too
--------------------------------------------------------------------------------

local holder = { key = "options" }
ns.layoutOptions = holder

function holder.GetLayoutData(name)
	local key = "layout:" .. tostring(name)
	if not (ns.db and All()) then
		return nil
	end
	if key == owner then
		Save()
	end
	local t = All()[key]
	if type(t) ~= "table" then
		return nil
	end
	local out = {}
	for var, v in pairs(t) do
		if Kept(var) and Simple(v) then
			out[var] = v
		end
	end
	local tweaks = ns.db.tweakLayouts
	tweaks = type(tweaks) == "table" and (tweaks[key] or tweaks.default) or nil
	for var, v in pairs(tweaks or {}) do
		if type(var) == "string" and Simple(v) then
			out[var] = v
		end
	end
	out.tweaks = tweaks ~= nil or nil
	return out
end

function holder.SetLayoutData(name, data)
	if not ns.db or type(data) ~= "table" then
		return
	end
	TW.Migrate()
	Seed()
	local key = "layout:" .. tostring(name)
	local options, tweaks = {}, {}
	for var, v in pairs(data) do
		if var ~= "tweaks" and Simple(v) then
			if Kept(var) then
				options[var] = v
			elseif not ns.NotInProfiles(var) then
				tweaks[var] = v
			end
		end
	end
	All()[key] = options
	if data.tweaks then
		-- lists (the minimap buttons left out) don't travel: they stay
		local old = ns.db.tweakLayouts[key] or ns.db.tweakLayouts.default
		for var, v in pairs(old or {}) do
			if type(v) == "table" then
				tweaks[var] = Copy(v)
			end
		end
		ns.db.tweakLayouts[key] = tweaks
	end
	-- the one in use: what is on is older now, so it isn't saved over this
	if key == owner then
		owner = nil
	end
	Queue()
end

function holder.CopyLayout(fromName, toName)
	if not (ns.db and All() and fromName and toName) then
		return
	end
	local from, to = "layout:" .. fromName, "layout:" .. toName
	if from == owner then
		Save()
	end
	if type(All()[from]) ~= "table" then
		return
	end
	All()[to] = Copy(All()[from])
	local tweaks = ns.db.tweakLayouts
	if type(tweaks) == "table" and tweaks[from] then
		tweaks[to] = Copy(tweaks[from])
	end
end

function holder.DeleteLayout(name)
	local key = "layout:" .. tostring(name)
	if ns.db and All() and key ~= owner then
		All()[key] = nil
		if type(ns.db.tweakLayouts) == "table" then
			ns.db.tweakLayouts[key] = nil
		end
	end
end

-- A profile from before, which had these options itself: they become its
-- layout's, once
function ns.MoveProfileOptions(p)
	if type(p) ~= "table" or type(p.moduleSettings) ~= "table" then
		return
	end
	local options
	for var, v in pairs(p.moduleSettings) do
		if Kept(var) and Simple(v) then
			options = options or {}
			options[var] = v
		end
	end
	if not options then
		return
	end
	local data = type(p.layoutData) == "table" and p.layoutData or {}
	if p.customModules then
		local has = type(data.options) == "table" and data.options or {}
		for var, v in pairs(options) do
			if has[var] == nil then
				has[var] = v
			end
		end
		data.options = has
		p.layoutData = data
	end
	for var in pairs(options) do
		p.moduleSettings[var] = nil
	end
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

local ticker
local function HookEditMode()
	local m = _G.EditModeManagerFrame
	if not m or holder.hooked then
		return
	end
	holder.hooked = true
	-- while it is open another layout can be picked: looked at twice a second
	-- too, in case the game doesn't tell
	m:HookScript("OnShow", function()
		if not ticker then
			ticker = C_Timer.NewTicker(0.5, function()
				if TW.LayoutKey() ~= owner then
					Sync()
				end
			end)
		end
	end)
	m:HookScript("OnHide", function()
		if ticker then
			ticker:Cancel()
			ticker = nil
		end
		Queue()
		-- Blizzard has drawn its menu again
		C_Timer.After(0.1, function()
			Try(ns.ApplyMicroMenu)
		end)
	end)
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_LOGIN", "PLAYER_LOGOUT", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED",
	"EDIT_MODE_LAYOUTS_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_SPECIALIZATION_CHANGED" }) do
	pcall(events.RegisterEvent, events, event)
end
local ready = false
events:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_LOGOUT" then
		Try(Save)
	elseif event == "PLAYER_LOGIN" then
		HookEditMode()
		-- after the bars are laid out and the graphics settle
		C_Timer.After(1, function()
			ready = true
			Sync()
			if not owner and ns.db then
				ns.ApplyTweaks()
			end
		end)
	elseif not ready then
		return
	elseif event == "PLAYER_REGEN_ENABLED" then
		if waiting then
			Sync()
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		-- a loading screen: Blizzard draws the game menu and the bars again
		C_Timer.After(1, function()
			Sync()
			Try(TW.ApplyBars)
			Try(ns.ApplyMicroMenu)
		end)
	else
		Queue()
	end
end)

--------------------------------------------------------------------------------
-- A change that needs a reload (text: the question). While Edit Mode is open
-- it isn't asked: a "Save & Reload" button covers Blizzard's Save. The game
-- only lets the player's own click reload, so it is a secure button with a
-- macro: Blizzard's Save, then /reload. Leaving Edit Mode without it asks, as
-- does saving some other way. Anywhere else it is asked at once.
--------------------------------------------------------------------------------

local reloadText -- the question, while a reload waits for Edit Mode
local saveReload, saveWatch

local function HideSave()
	if saveReload and not InCombatLockdown() then
		saveReload:Hide()
	end
end

local function AskReloadNow()
	local text = reloadText
	reloadText = nil
	HideSave()
	if text then
		StaticPopup_Show("SETGO_CONFIRM", text, nil, { onAccept = ReloadUI })
	end
end

function ns.ReloadPending()
	return reloadText ~= nil
end

-- Over Blizzard's Save, by its place on the screen: anchored to it, it would
-- make Edit Mode's window protected. Not on Blizzard's own layouts: there
-- Save asks for a new layout's name first.
local function PlaceSave()
	if InCombatLockdown() then
		return
	end
	local save = _G.EditModeManagerFrame.SaveChangesButton
	local l, b, w, h = save:GetRect()
	if not (reloadText and save:IsVisible() and l) or TW.LayoutKey():find("^preset:") then
		saveReload:Hide()
		return
	end
	local k = save:GetEffectiveScale() / UIParent:GetEffectiveScale()
	l, b, w, h = l * k, b * k, w * k, h * k
	local at = ("%.1f:%.1f:%.1f:%.1f"):format(l, b, w, h)
	if saveReload.at ~= at then
		saveReload.at = at
		saveReload:ClearAllPoints()
		saveReload:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l, b)
		saveReload:SetSize(w, h)
	end
	saveReload:SetFrameStrata(save:GetFrameStrata())
	saveReload:SetFrameLevel(math.min(save:GetFrameLevel() + 50, 9000))
	saveReload:Show()
end

local function BuildSave(m)
	-- Blizzard's Save, by a name a macro can click
	local click = CreateFrame("Button", "SetGoEditSave", UIParent, "SecureActionButtonTemplate")
	click:RegisterForClicks("AnyUp")
	click:SetAttribute("useOnKeyDown", false)
	click:SetAttribute("type", "click")
	click:SetAttribute("clickbutton", m.SaveChangesButton)
	click:SetSize(1, 1)
	click:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -50, 50)

	saveReload = CreateFrame("Button", "SetGoEditSaveReload", UIParent, "SecureActionButtonTemplate, UIPanelButtonTemplate")
	saveReload:RegisterForClicks("LeftButtonUp")
	saveReload:SetAttribute("useOnKeyDown", false)
	saveReload:SetAttribute("type", "macro")
	saveReload:SetAttribute("macrotext", "/click SetGoEditSave\n/reload")
	saveReload:SetText(GetLocale() == "ptBR" and "Gravar e recarregar" or "Save & Reload")
	saveReload:Hide()

	saveWatch = CreateFrame("Frame")
	saveWatch:RegisterEvent("PLAYER_REGEN_DISABLED")
	saveWatch:SetScript("OnEvent", HideSave)
	saveWatch:SetScript("OnUpdate", function()
		if reloadText and m:IsShown() then
			PlaceSave()
		end
	end)
	m:HookScript("OnHide", AskReloadNow)
	if type(m.SaveLayouts) == "function" then
		-- saved some other way (a new layout): asked, unless the reload is
		-- already on its way
		hooksecurefunc(m, "SaveLayouts", function()
			if reloadText then
				C_Timer.After(1, AskReloadNow)
			end
		end)
	end
end

function ns.ReloadLater(text)
	local m = _G.EditModeManagerFrame
	reloadText = text
	if not (m and m:IsShown() and m.SaveChangesButton) or InCombatLockdown() then
		AskReloadNow()
		return
	end
	if not saveReload then
		BuildSave(m)
	end
	PlaceSave()
end
