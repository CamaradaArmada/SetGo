local ADDON = ...

--------------------------------------------------------------------------------
-- Switch!: loadouts. Each one has a name and says which talent spec, which
-- equipment set (the game's own Equipment Manager) and which SetGo! profile
-- to change to; any of them can be left as it is.
--   Used from the Quick Menu, or its page.
--   One thing after the other: the spec first (it has a cast, and nothing
--   else changes when that fails), then the equipment, then the profile,
--   which asks first, as it may reload.
--   Kept per character, as specs and sets are:
--   SetGoLoadoutsDB = { list = { { name, spec, set, profile } }, edit }
--   spec: 1 or 2; set: its name; profile: its id. nil: not changed.
--   last = true: the one whose equipment is on.
--   Another piece of equipment put on by hand: it asks to save it to the set
--   of that loadout (noAsk = true: never).
--------------------------------------------------------------------------------

local KEY = "switch"
local Try = SetGo.Try
local W = SetGo.Widgets
local C = C_EquipmentSet
local S = C_SpecializationInfo

local L = {
	TITLE = "Switch!",
	NOTE = "A loadout changes your spec, your equipment and your profile with one click. Choose it in the Quick Menu (a click on the minimap button).",
	LOADOUT = "Loadout",
	LOADOUT_DESC = "The loadout shown below. They are kept for this character.",
	NEW = "New",
	RENAME = "Rename",
	DELETE = "Delete",
	USE = "Use now",
	SPEC = "Spec",
	SPEC_DESC = "The talent spec to change to.",
	EQUIPMENT = "Equipment",
	EQUIPMENT_DESC = "One of the equipment sets you saved in the game's character window.",
	PROFILE = "Profile",
	PROFILE_DESC = "The SetGo! profile to change to, with its layout, keys and options. You are asked first, as it may reload the interface.",
	KEEP = "Don't change",
	GONE = "%s (missing)",
	EDIT = "Edit loadouts",
	QUICK_DESC = "Changes your spec, your equipment and your profile to the ones of the loadout you choose.",
	NONE = "None in use",
	ASK_NAME = "Name of the loadout:",
	ASK_DELETE = "Delete the loadout %s?",
	TAKEN = "There is already a loadout called %s.",
	COMBAT = "You can't change loadouts in combat.",
	EMPTY = "%s doesn't change anything yet: choose what in its options.",
	NO_SPEC = "This character doesn't have that spec. Nothing was changed.",
	NO_SET = "The equipment set %s is gone. Nothing was changed.",
	NO_PROFILE = "The profile of this loadout is gone. Nothing was changed.",
	FAILED = "The spec didn't change, so nothing else was changed.",
	ASK_SAVE = "Your equipment changed:\n%s\n\nSave it to the loadout %s?",
	SAVE = "Save",
	NOT_NOW = "Not now",
	ASK = "Ask to save equipment changes",
	ASK_DESC = "When you put on another piece, asks if it should be saved to the equipment set of the loadout in use. After Not now, it doesn't ask again about that piece until you change loadout or reload.",
}
if GetLocale() == "ptBR" then
	L.NOTE = "Um loadout muda a spec, o equipamento e o perfil com um clique. Escolhe-se no Menu rápido (um clique no botão do minimapa)."
	L.LOADOUT_DESC = "O loadout que aparece aqui em baixo. Ficam guardados para esta personagem."
	L.NEW = "Novo"
	L.RENAME = "Mudar nome"
	L.DELETE = "Apagar"
	L.USE = "Usar agora"
	L.SPEC_DESC = "A spec para a qual muda."
	L.EQUIPMENT = "Equipamento"
	L.EQUIPMENT_DESC = "Um dos sets de equipamento que gravaste na janela da personagem."
	L.PROFILE = "Perfil"
	L.PROFILE_DESC = "O perfil do SetGo! para o qual muda, com o seu layout, teclas e opções. Pergunta primeiro, porque pode recarregar a interface."
	L.KEEP = "Não mudar"
	L.GONE = "%s (já não existe)"
	L.EDIT = "Editar loadouts"
	L.QUICK_DESC = "Muda a spec, o equipamento e o perfil para os do loadout que escolheres."
	L.NONE = "Nenhum em uso"
	L.ASK_NAME = "Nome do loadout:"
	L.ASK_DELETE = "Apagar o loadout %s?"
	L.TAKEN = "Já existe um loadout chamado %s."
	L.COMBAT = "Não é possível trocar de loadout em combate."
	L.EMPTY = "%s ainda não muda nada: escolhe o quê nas opções dele."
	L.NO_SPEC = "Esta personagem não tem essa spec. Nada foi mudado."
	L.NO_SET = "O set de equipamento %s já não existe. Nada foi mudado."
	L.NO_PROFILE = "O perfil deste loadout já não existe. Nada foi mudado."
	L.FAILED = "A spec não mudou, por isso nada mais foi mudado."
	L.ASK_SAVE = "O teu equipamento mudou:\n%s\n\nGravar no loadout %s?"
	L.SAVE = "Gravar"
	L.NOT_NOW = "Agora não"
	L.ASK = "Perguntar se grava o equipamento"
	L.ASK_DESC = "Quando pões outra peça, pergunta se a queres gravar no set de equipamento do loadout em uso. Depois de Agora não, não volta a perguntar por essa peça até mudares de loadout ou recarregares."
end

local db = { list = {} }

--------------------------------------------------------------------------------
-- What there is to choose from
--------------------------------------------------------------------------------

local function SpecNow()
	return S and S.GetActiveSpecGroup and tonumber((Try(S.GetActiveSpecGroup))) or 1
end

local function SpecCount()
	if not (S and S.SetActiveSpecGroup and GetNumSpecGroups) then
		return 1
	end
	return tonumber((Try(GetNumSpecGroups))) or 1
end

local function SpecName(i)
	return i == 1 and (DUAL_SPEC_PRIMARY or "Primary") or i == 2 and (DUAL_SPEC_SECONDARY or "Secondary") or tostring(i)
end

-- a set by its name: its id, icon, and whether it is on
local function SetInfo(name)
	local id = name and C and Try(C.GetEquipmentSetID, name)
	if not id then
		return nil
	end
	local _, icon, _, worn = C.GetEquipmentSetInfo(id)
	return id, icon, worn
end

local function SetNames()
	local list = {}
	for _, id in ipairs(C and Try(C.GetEquipmentSetIDs) or {}) do
		local name = C.GetEquipmentSetInfo(id)
		if name then
			list[#list + 1] = name
		end
	end
	return list
end

local function ProfileName(id)
	for name, p in pairs(id and SetGo.db and SetGo.db.profiles or {}) do
		if type(p) == "table" and p.id == id then
			return name
		end
	end
end

--------------------------------------------------------------------------------
-- The loadout whose equipment is on, and the pieces not to ask about
--------------------------------------------------------------------------------

local declined = {} -- ["slot:item id"] = true, for the loadout in use

local function Last()
	for _, l in ipairs(db.list) do
		if l.last then
			return l
		end
	end
end

local function SetLast(l)
	if l and l.last then
		return
	end
	wipe(declined)
	for _, other in ipairs(db.list) do
		other.last = nil
	end
	if l then
		l.last = true
	end
end

--------------------------------------------------------------------------------
-- The change, one step after the other
--------------------------------------------------------------------------------

local job -- the one under way: { set, profile, spec, waits }
local events = CreateFrame("Frame")

local function Finish(msg)
	job = nil
	events:UnregisterAllEvents()
	if msg then
		SetGo.Print(msg)
	end
end

-- func after a while, if the same change is still under way (and, with
-- waits, still at that point)
local function Later(seconds, func, waits)
	local mine = job
	C_Timer.After(seconds, function()
		if job == mine and mine and (not waits or mine.waits == waits) then
			func()
		end
	end)
end

-- in combat the rest waits for its end
local function Held(func)
	if not InCombatLockdown() then
		return false
	end
	job.waits, job.resume = "combat", func
	events:RegisterEvent("PLAYER_REGEN_ENABLED")
	return true
end

local function DoProfile()
	if Held(DoProfile) then
		return
	end
	local name = ProfileName(job.profile)
	Finish()
	if name and name ~= SetGo.ActiveProfile() then
		SetGo.ConfirmApply(name)
	end
end

-- a new spec's action bars take a moment to settle (Skills.lua, in SetGo!)
local function Settle()
	job.waits = "settle"
	Later(job.newSpec and 2 or 0.2, DoProfile, "settle")
end

local function DoSet()
	if Held(DoSet) then
		return
	end
	local id, _, worn = SetInfo(job.set)
	if id then
		SetLast(job.loadout)
	end
	if not id or worn then
		Settle()
		return
	end
	job.waits = "set"
	events:RegisterEvent("EQUIPMENT_SWAP_FINISHED")
	-- the game says itself what it couldn't put on
	Later(4, Settle, "set")
	Try(C.UseEquipmentSet, id)
end

events:SetScript("OnEvent", function(self, event)
	if not job then
		return
	end
	if event == "PLAYER_REGEN_ENABLED" then
		self:UnregisterEvent(event)
		if job.waits == "combat" then
			job.waits = nil
			job.resume()
		end
	elseif event == "EQUIPMENT_SWAP_FINISHED" then
		if job.waits == "set" then
			Settle()
		end
	elseif job.waits ~= "spec" then
		return
	elseif event == "ACTIVE_TALENT_GROUP_CHANGED" then
		if SpecNow() == job.spec then
			job.waits, job.newSpec = "geared", true
			Later(0.5, DoSet, "geared")
		end
	elseif event == "UNIT_SPELLCAST_INTERRUPTED" then
		Finish(L.FAILED)
	end
end)

local function Use(l)
	if InCombatLockdown() then
		SetGo.Print(L.COMBAT)
		return
	end
	-- all of it checked first, so it never stops halfway for something gone
	if not (l.spec or l.set or l.profile) then
		SetGo.Print(L.EMPTY:format(l.name))
		return
	elseif l.spec and l.spec > SpecCount() then
		SetGo.Print(L.NO_SPEC)
		return
	elseif l.set and not SetInfo(l.set) then
		SetGo.Print(L.NO_SET:format(l.set))
		return
	elseif l.profile and not ProfileName(l.profile) then
		SetGo.Print(L.NO_PROFILE)
		return
	end
	Finish()
	job = { loadout = l, spec = l.spec, set = l.set, profile = l.profile }
	if l.spec and l.spec ~= SpecNow() then
		job.waits = "spec"
		events:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
		events:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "player")
		Later(15, function()
			Finish(L.FAILED)
		end, "spec")
		S.SetActiveSpecGroup(l.spec)
	else
		DoSet()
	end
end

-- everything it chooses is what is in use now
local function InUse(l)
	if not (l.spec or l.set or l.profile) then
		return false
	end
	if l.spec and l.spec ~= SpecNow() then
		return false
	end
	if l.set and not select(3, SetInfo(l.set)) then
		return false
	end
	return not l.profile or ProfileName(l.profile) == SetGo.ActiveProfile()
end

--------------------------------------------------------------------------------
-- Another piece put on by hand: saved to the loadout in use, after asking
--------------------------------------------------------------------------------

local MAIN, OFF = INVSLOT_MAINHAND or 16, INVSLOT_OFFHAND or 17
local FISHING_POLE = 20 -- weapon subclass
local quiet = 0 -- no asking until then (a loading screen)

StaticPopupDialogs.SETGO_SWITCH_SAVE = {
	text = "%s",
	button1 = L.SAVE,
	button2 = L.NOT_NOW,
	OnAccept = function(_, data)
		data.save()
	end,
	OnCancel = function(_, data, reason)
		if data and reason ~= "override" then
			for _, key in ipairs(data.keys) do
				declined[key] = true
			end
		end
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

-- What is on and isn't the set's: the item links, and their keys. nil when
-- there is nothing to save: the same items, or a piece only taken off.
local function Changes(id)
	local ids, ignored = Try(C.GetItemIDs, id), Try(C.GetIgnoredSlots, id)
	if type(ids) ~= "table" then
		return nil
	end
	ignored = type(ignored) == "table" and ignored or {}
	local links, keys, offGone, mainNew = {}, {}, false, false
	for slot = 1, 19 do
		if not ignored[slot] then
			local was, now = tonumber(ids[slot]) or 0, tonumber((GetInventoryItemID("player", slot))) or 0
			was = was > 1 and was or 0
			if was ~= now then
				if now == 0 and slot ~= OFF then
					return nil
				elseif now == 0 then
					offGone = true
				else
					mainNew = mainNew or slot == MAIN
					links[#links + 1] = GetInventoryItemLink("player", slot) or ("item:" .. now)
					keys[#keys + 1] = slot .. ":" .. now
					-- only to fish for a while
					local class, sub = select(6, C_Item.GetItemInfoInstant(now))
					if slot == MAIN and class == 2 and sub == FISHING_POLE then
						return nil
					end
				end
			end
		end
	end
	-- an empty off hand only comes with a new weapon (a two-hander)
	if #keys == 0 or (offGone and not mainNew) then
		return nil
	end
	return links, keys
end

-- the slots the set leaves alone stay that way
local function Save(l)
	local id = SetInfo(l.set)
	if not id or not l.last then
		return
	elseif InCombatLockdown() then
		SetGo.Print(L.COMBAT)
		return
	end
	C.ClearIgnoredSlotsForSave()
	for slot, ignored in pairs(Try(C.GetIgnoredSlots, id) or {}) do
		if ignored then
			C.IgnoreSlotForSave(slot)
		end
	end
	C.SaveEquipmentSet(id)
	C.ClearIgnoredSlotsForSave()
end

local function CheckEquipment()
	if job or db.noAsk or GetTime() < quiet then
		return
	end
	local l = Last()
	if l and select(3, SetInfo(l.set)) then
		return -- all of it on
	end
	-- another set put on whole (in the game's own window): its loadout is the
	-- one in use now, or none is
	local other = false
	for _, o in ipairs(db.list) do
		if o.set and (not o.spec or o.spec == SpecNow()) and select(3, SetInfo(o.set)) then
			SetLast(o)
			return
		end
	end
	for _, name in ipairs(SetNames()) do
		other = other or select(3, SetInfo(name))
	end
	if other then
		SetLast(nil)
		return
	end
	local id = l and SetInfo(l.set)
	if not id or (l.spec and l.spec ~= SpecNow()) then
		return
	end
	local links, keys = Changes(id)
	local new = false
	for _, key in ipairs(keys or {}) do
		new = new or not declined[key]
	end
	if new then
		StaticPopup_Show("SETGO_SWITCH_SAVE", L.ASK_SAVE:format(table.concat(links, "\n"), l.name), nil,
			{ keys = keys, save = function()
				Save(l)
			end })
	end
end

-- a few pieces one after the other: asked once, when they are all on
local token = 0
local function CheckSoon()
	token = token + 1
	local mine = token
	C_Timer.After(2, function()
		if mine == token and not InCombatLockdown() then
			CheckEquipment()
		end
	end)
end

local function WatchEquipment()
	local watch = CreateFrame("Frame")
	watch:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	watch:RegisterEvent("PLAYER_REGEN_ENABLED")
	watch:RegisterEvent("PLAYER_ENTERING_WORLD")
	local changed = false
	watch:SetScript("OnEvent", function(_, event)
		if event == "PLAYER_ENTERING_WORLD" then
			quiet = GetTime() + 5
			-- no loadout used yet: the one whose set is on already counts
			C_Timer.After(6, function()
				if not Last() and not InCombatLockdown() then
					CheckEquipment()
				end
			end)
		elseif event == "PLAYER_REGEN_ENABLED" then
			if changed then
				changed = false
				CheckSoon()
			end
		elseif not job then
			-- what it asked about isn't what is on any more
			StaticPopup_Hide("SETGO_SWITCH_SAVE")
			if InCombatLockdown() then
				changed = true
			else
				CheckSoon()
			end
		end
	end)
end

--------------------------------------------------------------------------------
-- In the Quick Menu
--------------------------------------------------------------------------------

-- what a loadout changes to, in words: the one place it can be seen without
-- opening the page
local function Summary(l)
	local set = l.set and (SetInfo(l.set) and l.set or L.GONE:format(l.set))
	local profile = l.profile and (ProfileName(l.profile) or L.GONE:format(L.PROFILE))
	return ("%s: %s\n%s: %s\n%s: %s"):format(L.SPEC, l.spec and SpecName(l.spec) or L.KEEP,
		L.EQUIPMENT, set or L.KEEP, L.PROFILE, profile or L.KEEP)
end

-- close: the Quick Menu's
local function FillMenu(menu, close)
	for _, l in ipairs(db.list) do
		local _, icon = SetInfo(l.set)
		local entry = menu:CreateRadio((icon and "|T" .. icon .. ":16|t " or "") .. l.name, function()
			return InUse(l)
		end, function()
			close()
			Use(l)
			return MenuResponse and MenuResponse.CloseAll
		end)
		if entry and entry.SetTooltip then
			entry:SetTooltip(function(tooltip)
				GameTooltip_SetTitle(tooltip, l.name)
				GameTooltip_AddNormalLine(tooltip, Summary(l))
			end)
		end
	end
	if SetGo.OpenModules then
		if #db.list > 0 then
			menu:CreateDivider()
		end
		menu:CreateButton(L.EDIT, function()
			close()
			SetGo.OpenModules(KEY)
		end)
	end
end

--------------------------------------------------------------------------------
-- The page: a loadout to pick, and what it changes to
--------------------------------------------------------------------------------

local pages = {}

local function Current()
	local l = db.list[db.edit or 1] or db.list[1]
	return l
end

local function Redraw()
	-- next frame: a menu may still be closing
	C_Timer.After(0, function()
		for _, page in ipairs(pages) do
			for _, refresh in ipairs(page.refreshers or {}) do
				refresh()
			end
		end
	end)
end

-- the page opens on the loadout in use, so it isn't another one that gets
-- changed (the one it was on, when that is in use too, or when none is)
local function PickInUse()
	local l = Current()
	if l and InUse(l) then
		return
	end
	for i, other in ipairs(db.list) do
		if InUse(other) then
			db.edit = i
			return
		end
	end
end

local function Taken(name, except)
	for _, l in ipairs(db.list) do
		if l ~= except and l.name:lower() == name:lower() then
			SetGo.Print(L.TAKEN:format(l.name))
			return true
		end
	end
	return false
end

local function AskName(default, onName)
	StaticPopup_Show("SETGO_NAME", L.ASK_NAME, nil, { default = default, onName = onName })
end

local function New()
	AskName("", function(name)
		if not Taken(name) then
			db.list[#db.list + 1] = { name = name }
			db.edit = #db.list
			Redraw()
		end
	end)
end

local function Rename()
	local l = Current()
	if l then
		AskName(l.name, function(name)
			if not Taken(name, l) then
				l.name = name
				Redraw()
			end
		end)
	end
end

local function Delete()
	local l = Current()
	if l then
		StaticPopup_Show("SETGO_CONFIRM", L.ASK_DELETE:format(l.name), nil, { onAccept = function()
			for i, other in ipairs(db.list) do
				if other == l then
					table.remove(db.list, i)
					break
				end
			end
			db.edit = 1
			Redraw()
		end })
	end
end

-- "" stands for: not changed
local function Options(list, chosen, chosenName)
	local out, found = { { value = "", label = L.KEEP } }, chosen == nil
	for _, o in ipairs(list) do
		out[#out + 1] = o
		found = found or o.value == chosen
	end
	if not found then
		out[#out + 1] = { value = chosen, label = L.GONE:format(chosenName or tostring(chosen)) }
	end
	return out
end

local function Specs()
	local list = {}
	for i = 1, SpecCount() do
		list[i] = { value = i, label = SpecName(i) }
	end
	local spec = (Current() or {}).spec
	return Options(list, spec, spec and SpecName(spec))
end

local function Sets()
	local list = {}
	for _, name in ipairs(SetNames()) do
		list[#list + 1] = { value = name, label = name }
	end
	return Options(list, (Current() or {}).set)
end

local function Profiles()
	local list = {}
	for _, name in ipairs(SetGo.ProfileSlots()) do
		local p = SetGo.ProfileOf(name)
		if p and p.id then
			list[#list + 1] = { value = p.id, label = name }
		end
	end
	return Options(list, (Current() or {}).profile, L.PROFILE)
end

local function Build(page, y, width)
	pages[#pages + 1] = page
	PickInUse()
	local watch = CreateFrame("Frame", nil, page)
	watch:SetScript("OnShow", function()
		PickInUse()
		Redraw()
	end)
	local _, h
	local note
	note, h = W.Text(page, W.FONT_SMALL, width, L.NOTE, 0.8)
	note:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -y)
	y = y + h + 14

	local pick
	y, pick = W.Dropdown(page, y, width, false, L.LOADOUT, L.LOADOUT_DESC, function()
		local list = {}
		for i, l in ipairs(db.list) do
			list[i] = { value = i, label = l.name }
		end
		return list
	end, function()
		return db.list[db.edit or 1] and (db.edit or 1) or 1
	end, function(i)
		db.edit = i
		Redraw()
	end)

	local bw = math.floor((width - 12) / 3)
	local new = W.Button(page, bw, L.NEW, New, 24)
	new:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -y)
	local rename = W.Button(page, bw, L.RENAME, Rename, 24)
	rename:SetPoint("LEFT", new, "RIGHT", 4, 0)
	local delete = W.Button(page, bw, L.DELETE, Delete, 24)
	delete:SetPoint("LEFT", rename, "RIGHT", 4, 0)
	y = y + 24 + 18

	local needs = { pick, rename, delete } -- only with a loadout
	local function Choice(field, label, tip, options)
		local dd
		y, dd = W.Dropdown(page, y, width, false, label, tip, options, function()
			local l = Current()
			return l and l[field] or ""
		end, function(v)
			local l = Current()
			if l then
				l[field] = v ~= "" and v or nil
			end
		end)
		needs[#needs + 1] = dd
	end
	Choice("spec", L.SPEC, L.SPEC_DESC, Specs)
	Choice("set", L.EQUIPMENT, L.EQUIPMENT_DESC, Sets)
	Choice("profile", L.PROFILE, L.PROFILE_DESC, Profiles)

	local use = W.Button(page, 160, L.USE, function()
		local l = Current()
		if l then
			Use(l)
		end
	end, 24)
	use:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -(y + 4))
	-- off in this profile: it can be set up, not used
	needs[#needs + 1] = SetGo.ModuleOn(KEY) and use or nil
	if not SetGo.ModuleOn(KEY) then
		use:Disable()
	end
	table.insert(page.refreshers, function()
		local any = Current() ~= nil
		for _, b in ipairs(needs) do
			b:SetEnabled(any)
		end
	end)
	y = y + 4 + 24 + 18
	y = W.Checkbox(page, y, width, false, L.ASK, L.ASK_DESC, function()
		return not db.noAsk
	end, function(on)
		db.noAsk = not on or nil
	end)
	return y
end

local function Items()
	return { { kind = "custom", build = Build } }
end

SetGo.RegisterModule({ key = KEY, title = L.TITLE, items = Items,
	quick = { label = L.LOADOUT, tip = L.QUICK_DESC, none = L.NONE, fill = FillMenu } })

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, event, name)
	if event == "ADDON_LOADED" then
		if name ~= ADDON then
			return
		end
		self:UnregisterEvent("ADDON_LOADED")
		SetGoLoadoutsDB = type(SetGoLoadoutsDB) == "table" and SetGoLoadoutsDB or {}
		db = SetGoLoadoutsDB
		db.list = type(db.list) == "table" and db.list or {}
		if SetGo.ModuleOn(KEY) and C and C.SaveEquipmentSet then
			WatchEquipment()
		end
		-- a set made or deleted while the page is open
		pcall(self.RegisterEvent, self, "EQUIPMENT_SETS_CHANGED")
	elseif pages[1] and pages[1]:IsVisible() then
		Redraw()
	end
end)
