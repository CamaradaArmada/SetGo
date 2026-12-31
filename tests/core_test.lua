dofile(arg[1] .. "/mock.lua")
local B = arg[2]
ATLASES = setmetatable({}, { __index = function() return true end })
local function check(cond, msg)
	if not cond then
		error("FAIL: " .. msg, 2)
	end
	print("ok  " .. msg)
end

-- key bindings
local BINDINGS = { { "MOVEFORWARD", "MOVEMENT" }, { "JUMP", "MOVEMENT" }, { "ACTIONBUTTON1", "BAR" } }
bound = { W = "MOVEFORWARD", SPACE = "JUMP", ["1"] = "ACTIONBUTTON1" }
function GetNumBindings() return #BINDINGS end
function GetBinding(i)
	local b = BINDINGS[i]
	local keys = {}
	for k, c in pairs(bound) do if c == b[1] then keys[#keys + 1] = k end end
	table.sort(keys)
	return b[1], b[2], unpack(keys)
end
function SetBinding(key, cmd)
	check(not COMBAT, "SetBinding out of combat")
	bound[key] = cmd
end
SAVED = 0
function SaveBindings() SAVED = SAVED + 1 end
function LoadBindings() end
GetCurrentBindingSet = function() return 2 end
UnitClass = function() return "Mage", "MAGE" end
UnitGUID = function() return "Player-1" end
UnitFullName = function() return "Arthas", "Realm" end
UnitName = function() return "Arthas" end
C_AddOns = { DoesAddOnExist = function() return true end, IsAddOnLoaded = function() return true end,
	GetAddOnEnableState = function() return 2 end, EnableAddOn = function() end,
	GetAddOnMetadata = function(_, field) return field == "Version" and "1.1.0" or "66" end }

-- Edit Mode
C_EditMode = {
	GetLayouts = function() return LAYOUTS end,
	ConvertLayoutInfoToString = function(info) return info.src or ("DATA:" .. info.layoutName) end,
	ConvertStringToLayoutInfo = function(s) return { layoutName = "x", systems = {}, src = s } end,
	SaveLayouts = function(info)
		LAYOUTS = { layouts = {}, activeLayout = info.activeLayout }
		for i, l in ipairs(info.layouts) do if i > 2 then table.insert(LAYOUTS.layouts, l) end end
	end,
	SetActiveLayout = function(i) LAYOUTS.activeLayout = i end,
	IsValidLayoutName = function() return true end,
	OnLayoutAdded = function() end,
	OnLayoutDeleted = function() end,
}
EditModePresetLayoutManager = { GetCopyOfPresetLayouts = function() return { { layoutName = "Modern" }, { layoutName = "Classic" } } end }
Enum = { EditModeLayoutType = { Preset = 0, Account = 1, Character = 2 }, EditModePresetLayoutsMeta = { NumValues = 2 } }
LAYOUTS = { layouts = { { layoutName = "Mine", layoutType = 1 } }, activeLayout = 1 }

-- bars and CVars
BARS = { false, false, false, false, false, false, false }
function GetActionBarToggles() return unpack(BARS) end
function SetActionBarToggles(...) BARS = { ... } end
CV = { nameplateShowSelf = "0", cooldownViewerEnabled = "0", damageMeterEnabled = "1", showSwingTimer = "0" }
PERCHAR = { nameplateShowSelf = true }
C_CVar = {
	GetCVar = function(v) return CV[v] end,
	SetCVar = function(v, x) CV[v] = tostring(x) end,
	GetCVarBool = function(v) return CV[v] == "1" end,
	GetCVarInfo = function(v) return CV[v], "0", not PERCHAR[v], PERCHAR[v] or false end,
}

-- action bars
ACTIONS = { [1] = { "spell", 100 }, [2] = { "item", 200 }, [3] = { "macro", 5 } }
MACROS = { [5] = "Heal" }
CURSOR = nil
function GetActionInfo(slot) local a = ACTIONS[slot]; if a then return a[1], a[2], a[3] end end
function GetActionText(slot) local a = ACTIONS[slot]; if a and a[1] == "macro" then return MACROS[a[2]] end end
function GetMacroIndexByName(name) for i, n in pairs(MACROS) do if n == name then return i end end return 0 end
PickupSpell = nil
C_Spell = { PickupSpell = function(id) CURSOR = { "spell", id } end }
PickupItem = nil
C_Item = { PickupItem = function(id) CURSOR = { "item", id } end }
function PickupMacro(i) CURSOR = { "macro", i } end
function PickupAction(slot) CURSOR = ACTIONS[slot]; ACTIONS[slot] = nil end
function PlaceAction(slot) local old = ACTIONS[slot]; ACTIONS[slot] = CURSOR; CURSOR = old end
function ClearCursor() CURSOR = nil end
function GetCursorInfo() return CURSOR and CURSOR[1] end
TALENT = 1
function GetActiveTalentGroup() return TALENT end
CLOCK = 1000
function GetTime() return CLOCK end
C_SpecializationInfo = { GetActiveSpecGroup = function() return TALENT end }

-- old data: 0.16 (version 4), a profile using option profile 1; option
-- profile 2 used by none
SetGoDB = { version = 4, introSeen = true, modules = { fannypack = true, chat = false },
	profiles = { Old = { id = "old1", layout = { name = "Mine" }, ui = { bar2 = true, cdm = true }, options = 1,
		keys = { W = "MOVEFORWARD" }, created = 10 } },
	optionProfiles = { [1] = { name = "Opts", settings = { charVar = 5 } }, [2] = { name = "Orphan", settings = { charVar = 7 } } } }
SetGoCharDB = { profile = "Old", optProfile = 1, ownModules = true, modules = { chat = true } }


MENUS = {}
local realCreate = CreateFrame
CreateFrame = function(kind, name, parent, template)
	local f = realCreate(kind, name, parent, template)
	if template == "WowStyle1DropdownTemplate" then
		-- like Blizzard's: the menu is built (and radios asked if selected) at once
		f.SetupMenu = function(self, gen) table.insert(MENUS, gen); gen(self, DESC_EVAL()) end
		f.GenerateMenu = function(self) for _, g in ipairs(MENUS) do end end
	end
	if template == "UICheckButtonTemplate" then
		f.SetChecked = function(self, v) self._checked = v end
		f.GetChecked = function(self) return self._checked end
	end
	return f
end
function DESC_EVAL()
	local d = {}
	for _, m in ipairs({ "CreateTitle", "CreateDivider", "CreateButton", "CreateCheckbox" }) do
		d[m] = function() return DESC_EVAL() end
	end
	d.CreateRadio = function(self, text, isSelected) if isSelected then isSelected() end return DESC_EVAL() end
	d.SetEnabled = function() end
	return d
end
local function Desc(log)
	local d = {}
	for _, m in ipairs({ "CreateTitle", "CreateDivider", "CreateRadio", "CreateButton", "CreateCheckbox" }) do
		d[m] = function(self, text, a, b)
			local child = Desc(log)
			table.insert(log, { m = m, text = text, a = a, b = b, d = child })
			return child
		end
	end
	d.SetEnabled = function(self, v) self.enabled = v end
	return d
end
MenuUtil = { CreateContextMenu = function(owner, gen) CTX = gen end }
local function RunCtx()
	local log = {}
	CTX(nil, Desc(log))
	return log
end
local function Click(log, text)
	for _, e in ipairs(log) do
		if e.text == text and e.a then
			e.a()
			return true
		end
	end
	error("no menu entry " .. tostring(text))
end
local function LastPopup() return POPUPS[#POPUPS] end

local ns = {}
LOAD(B .. "/SetGo", { "Libs/LibStub/LibStub.lua", "Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua", "Libs/LibDataBroker-1.1/LibDataBroker-1.1.lua" }, "SetGo", ns)
LOAD(B .. "/SetGo", { "Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua" }, "SetGo", ns)
LOAD(B .. "/SetGo/Libs/LibEditMode", { "namespaced.lua", "LibEditMode.lua", "pools.lua", "widgets/button.lua", "widgets/checkbox.lua", "widgets/dialog.lua", "widgets/divider.lua", "widgets/dropdown.lua", "widgets/expander.lua", "widgets/extension.lua", "widgets/slider.lua", "widgets/colorpicker.lua" }, "SetGo", ns)
LOAD(B .. "/SetGo", { "Locale.lua", "LocaleProfiles.lua", "Core.lua", "Data.lua", "Art.lua", "Pages.lua", "Profiles.lua", "Layouts.lua", "Addons.lua", "Backup.lua", "Skills.lua", "Tweaks/Core.lua", "EditBoxes.lua", "Tweaks/Sparkles.lua", "Tweaks/Bars.lua", "Tweaks/XP.lua", "Tweaks/Tracking.lua", "Tweaks/Bags.lua", "Tweaks/QuestFilter.lua", "Tweaks/Tracker.lua", "Tweaks/Buffs.lua", "Tweaks/DamageMeter.lua", "Tweaks/MicroMenu.lua", "Tweaks/Toasts.lua", "Tweaks/Page.lua", "LayoutOptions.lua", "PresetData.lua", "Widgets.lua", "UI.lua", "ProfileForm.lua", "Changelog.lua", "Settings.lua", "Keybinds.lua", "Minimap.lua", "Quick.lua", "MinimapButtons.lua", "EditMenu.lua", "Tour.lua", "Init.lua" }, "SetGo", ns)
-- a module with one option (Chat)
local chatDB = { font = "A" }
local chatS = ns.Pseudo("SETGO_CHAT_font", "Font", "", "A", function() return chatDB.font end, function(v) chatDB.font = v end)
ns.RegisterModule({ key = "chat", title = "Chat", items = function() return { { kind = "dropdown", setting = chatS, settings = { chatS }, name = "Font", options = {} }, { kind = "keybind", name = "K", action = "X" } } end })
FIRE_EVENT("ADDON_LOADED", "SetGo")
-- fake settings
local live = { charVar = 1, accVar = false }
local function Setting(var, scope, default)
	return { GetVariable = function() return var end, GetName = function() return "Name " .. var end,
		GetValue = function() return live[var] end, SetValue = function(_, v) live[var] = v end,
		GetDefaultValue = function() return default end, GetVariableType = function() return type(default) end, smScope = scope }
end
local charS, accS = Setting("charVar", "char", 1), Setting("accVar", "account", false)
ns.known = { charVar = charS, accVar = accS }
ns.PathSettings = function(path) return path == "char" and { charS } or path == "account" and { accS } or {} end
SettingsPanel = CreateFrame("Frame", "SettingsPanel")
SettingsPanel.GetAllCategories = function() return { {} } end
local realBuild = ns.BuildPath
local VARIANTS = {}
ns.BuildPath = function(path, variant)
	if path == "options" then
		VARIANTS[#VARIANTS + 1] = variant or "default"
		local items = { { kind = "checkbox", setting = charS, settings = { charS }, name = "C" } }
		if variant ~= "char" then
			items[2] = { kind = "checkbox", setting = accS, settings = { accS }, name = "A", account = true }
		end
		return { { key = "p1", title = "One", items = items, variant = variant }, { key = "p2", title = "Two", items = {}, variant = variant } }
	end
	return realBuild(path)
end

-- migration (v7): keys and bars become the profile's own; settings its own
-- because it applied them
local old = SetGoDB.profiles.Old
check(SetGoDB.version == 9 and type(SetGoDB.shared) == "table", "version 9, shared set")
check(old.scope.settings == "profile" and old.scope.keys == "profile" and old.scope.bars == "profile", "Old: all its own")
check(old.custom == nil and old.settings.charVar == 5, "custom gone, settings kept")

FIRE_EVENT("PLAYER_ENTERING_WORLD", true, false)
RUN_TIMERS()
check(SetGoDB.shared.keys == nil and old.keys.W == "MOVEFORWARD", "keys: the profile's own, no shared ones")
check(SetGoDB.shared.settings and SetGoDB.shared.settings.charVar == 1, "shared settings start from the game")

ns.Open()
check(ns.state.tab == "presets" and ns.state.group == "newpreset" and ns.creating.edit == "Old", "profiles: the form of the one in use")
check(not ns.FormDirty(), "nothing changed yet")
RELOADED = 0
ns.ApplyProfile("Old")
check(live.charVar == 5 and RELOADED == 1, "applied its own settings, reloaded")
ns.ResumeSkills()
check(ns.charDB.skills.old1 ~= nil, "its bars kept")

-- the left tabs: no Game Settings any more
check(#ns.TABS == 3 and ns.TABS[3] == "settings", "three tabs")
ns.Select("game")
check(ns.state.group == "newpreset", "old group: back to profiles")

-- Settings tab
ns.ShowFormTab("settings")
check(ns.state.group == "newpreset" and ns.form.tab == "layout", "settings: now on the Layout tab")
check(ns.form.scope.settings == "profile" and ns.form.scope.keys == "profile", "shows the profile's scopes")

-- recording keys: into the profile's own, only what changed
-- (a profile's keys go on in the next frame, and the save's hook reads them
-- in the one after: both pass before the player changes a key)
RUN_TIMERS()
RUN_TIMERS()
old.keys.F1 = "OTHERCHAR" -- set by another character
bound.Q = "JUMP"
SaveBindings()
RUN_TIMERS()
check(old.keys.Q == "JUMP" and old.keys.F1 == "OTHERCHAR", "its own keys: change merged, other kept")

-- recording settings: Blizzard's Options window closing
live.charVar = 6
FIRE_SCRIPT(SettingsPanel, "OnHide")
RUN_TIMERS()
check(old.settings.charVar == 6, "settings into its own")
ns.LeaveForm(function() ns.OpenForm("Old") end)
ns.ShowFormTab("settings")
ns.SetFormScope("settings", "global")
ns.FormButton()
live.charVar = 8
FIRE_SCRIPT(SettingsPanel, "OnHide")
RUN_TIMERS()
check(SetGoDB.shared.settings.charVar == 8 and old.settings.charVar == 6, "Global: into the shared ones, its own kept")

-- bars: always the profile's own, recorded as they change
ACTIONS[1] = { "spell", 999 }
CLOCK = CLOCK + 100
FIRE_EVENT("ACTIONBAR_SLOT_CHANGED")
RUN_TIMERS()
check(ns.charDB.skills.old1[1][1] == "spell:999", "its own bars: recorded")

-- a new profile: settings Global, keys and bars its own; Profile copies from the game or another
ns.SlotClick("options", nil)
check(ns.form.scope.settings == "global" and ns.form.scope.keys == "profile" and ns.form.scope.bars == "profile", "new: settings Global, keys and bars its own")
-- 0.29: a new profile starts on the presets menu; Custom opens the tabs
check(ns.form.choosing and not ns.FormDirty(), "new: the presets menu, nothing filled in")
-- build 10: pick a preset (here the current configuration), then Customize
ns.form.pick = ns.CurrentPreset()
ns.FormCustomize()
check(not ns.form.choosing and ns.form.tab == "layout", "Customize: the Layout tab")
ns.ShowFormTab("settings")
ns.SetFormScope("settings", "profile")
ns.FormCopyField("settings", old, "Old")
check(ns.form.scope.settings == "profile" and ns.form.settings.charVar == 8, "copied what Old applies (the shared ones)")
ns.FormCopyField("bars", nil, ns.L.COPY_CURRENT)
check(ns.form.skillsFrom == "current", "bars: current")
ns.Refresh()
local box = ns.FormFrames().name
box:SetText("Healer")
RELOADED = 0
ns.FormButton()
check(LastPopup().which == "SETGO_CONFIRM", "Save and Apply asks")
LastPopup().data.onAccept()
local healer = SetGoDB.profiles.Healer
check(healer and SetGoCharDB.profile == "Healer", "made and applied")
check(healer.scope.keys == "profile" and healer.keys.Q == "JUMP" and healer.scope.settings == "profile" and healer.settings.charVar == 8, "its own keys and settings")
ns.ResumeSkills()

-- several profiles on Global: applying one puts the shared set on
SetGoDB.shared.settings.charVar = 3
old.scope.settings = "global"
RELOADED = 0
ns.ApplyProfile("Old")
check(live.charVar == 3 and RELOADED == 1, "Global settings applied")
ns.ResumeSkills()

-- export / import: character settings never travel
local txt = ns.ExportProfile("Healer")
local pp = ns.ParseProfileText(txt)
check(not txt:find(";S=") and not txt:find(";K=") and pp.settings == nil, "own settings and keys not exported unless asked")
-- 0.30: asked for, settings (S=) and keybinds (K=) go too
local full = ns.ParseProfileText(ns.ExportProfile("Healer", { settings = true, keys = true }))
check(full and full.settings and full.settings.charVar == 8 and full.keys and full.keys.Q == "JUMP", "export with settings and keys: read back")
ns.ImportProfile(txt)
check(ns.creating and ns.creating.edit == nil and ns.form.scope.settings == "global" and ns.form.layout.new, "import: a new profile, settings Global")
ns.LeaveForm(function() ns.OpenForm("Healer") end)

-- a module off in the profile in use only; off for the account wins
ns.SetupModules() -- as at login: chat is off for the account
ns.SetModuleOn("chat", true)
check(ns.ModuleOn("chat") and ns.ProfileDiff("Old").total > 0, "module on: there is a module to switch")
ns.SetModuleInProfile("chat", false)
check(not ns.ModuleOn("chat") and ns.ModuleAccountOn("chat") and SetGoDB.profiles.Old.modulesOff.chat and ns.ModuleOn("chat", healer), "off in this profile, on in the others")
check(#ns.ModulesDiff(SetGoDB.profiles.Old) == 0, "off in the profile, as it runs: nothing to switch")
ns.SetModuleInProfile("chat", true)
check(ns.ModuleOn("chat") and SetGoDB.profiles.Old.modulesOff == nil, "on again")

-- menus
ns.SelectTab("presets")
ns.SlotMenu({ kind = "options", profile = "Healer" })
local log = RunCtx()
check(#log > 3, "card menu")
ns.ContextMenu(UIParent)
check(#RunCtx() > 3, "minimap menu")

-- closing with changes, combat
local F = _G.SetGoFrame
ns.SelectTab("presets")
ns.form.ui.bar3 = not ns.form.ui.bar3
ns.Toggle()
RUN_TIMERS()
check(F:IsShown() and LastPopup().which == "SETGO_UNSAVED", "unsaved: asks")
StaticPopupDialogs.SETGO_UNSAVED.OnButton3()
check(not F:IsShown(), "exit without saving")
ns.Open()
ns.SelectTab("modules")
FIRE_EVENT("PLAYER_REGEN_DISABLED")
check(not F:IsShown(), "combat: closed")
FIRE_EVENT("PLAYER_REGEN_ENABLED")
check(F:IsShown() and ns.state.group == "modules", "after combat: back where it was")
ns.Toggle()
RUN_TIMERS()
check(not F:IsShown(), "clean close")

-- 0.23: Copy from on Global goes into the shared set, after asking
ns.Open()
ns.LeaveForm(function() ns.OpenForm("Old") end)
ns.ShowFormTab("settings")
check(ns.form.scope.settings == "global", "Old settings Global")
ns.FormCopyField("settings", SetGoDB.profiles.Healer, "Healer")
check(ns.form.shared and ns.form.shared.settings.charVar == 8 and SetGoDB.shared.settings.charVar == 3 and ns.FormDirty(), "Global copy waits on the form")
ns.FormButton()
check(SetGoDB.shared.settings.charVar == 8, "shared settings replaced on save")
-- bars: copied into the active profile wait for Apply; recording doesn't overwrite them
SetGoCharDB.profile = "Healer"
local H = SetGoDB.profiles.Healer
ns.charDB.skills.other = { [1] = { [1] = "spell:555" } }
SetGoDB.profiles.Tank = { id = "other", scope = { bars = "profile" }, created = 5 }
ns.LeaveForm(function() ns.OpenForm("Healer") end)
ns.ShowFormTab("settings")
ns.FormCopyField("bars", SetGoDB.profiles.Tank, "Tank")
ns.FormButton()
check(ns.charDB.skills[H.id][1][1] == "spell:555" and ns.charDB.copiedSkills == H.id, "bars copied, waiting")
ACTIONS[1] = { "spell", 777 }
CLOCK = CLOCK + 100
FIRE_EVENT("ACTIONBAR_SLOT_CHANGED")
RUN_TIMERS()
check(ns.charDB.skills[H.id][1][1] == "spell:555", "moving a button doesn't overwrite the copy")
local d = ns.ProfileDiff("Healer")
check(d.total > 0, "Apply shows something to do")
ns.ApplyProfile("Healer")
check(ns.charDB.copiedSkills == nil and ACTIONS[1] and ACTIONS[1][2] == 555, "applied: the copied bars on")
ns.ResumeSkills()
-- Apply and exit
local F = _G.SetGoFrame
ns.Open()
ns.form.ui.bar4 = not ns.form.ui.bar4
local want = ns.form.ui.bar4
ns.Toggle()
RUN_TIMERS()
check(LastPopup().which == "SETGO_UNSAVED", "asks")
StaticPopupDialogs.SETGO_UNSAVED.OnAccept()
check(not F:IsShown() and H.ui.bar4 == want and BARS[3] == want, "apply and exit: saved and applied")
-- the minimap button: the Quick Menu, Shift for SetGo!
local obj = LibStub("LibDataBroker-1.1"):GetDataObjectByName("SetGo")
SHIFT = false
IsShiftKeyDown = function() return SHIFT end
obj.OnClick(UIParent, "LeftButton")
local QF = _G.SetGoQuickFrame
check(QF and QF:IsShown() and not F:IsShown(), "click: the Quick Menu")
SHIFT = true
obj.OnClick(UIParent, "LeftButton")
check(F:IsShown(), "Shift+click: SetGo!")
SHIFT = false
check(SetGoDB.modules.quick == false, "the old Quick! module asleep")
local quickListed = false
for _, m in ipairs(ns.KNOWN_MODULES) do
	if m.key == "quick" then quickListed = true end
end
check(not quickListed, "Quick! not a module any more")

-- 1.2: Import is on the profiles' menus and makes a new profile
ns.Open()
local openName = ns.creating.edit
ns.AskImportProfile({})
RUN_TIMERS()
check(LastPopup().which == "SETGO_IMPORT_PROFILE", "Import asks for the text, for a new profile")
local healerCode = ns.ExportProfile("Healer")
StaticPopupDialogs.SETGO_IMPORT_PROFILE.OnAccept({ editBox = { GetText = function() return healerCode end } }, LastPopup().data)
RUN_TIMERS()
check(ns.creating and ns.creating.edit == nil and ns.form.layout.new and ns.FormDirty(), "imported into a new profile, waiting for Save")
ns.LeaveForm(function() ns.OpenForm(openName) end)
ns.Toggle()
RUN_TIMERS()

-- the first profile (build 10: no guide; Blizzard's tips over the form)
check(#ns.PresetList() == 3 and ns.PresetList()[1].prof.layout ~= nil, "the presets that come with SetGo! read")
TIPS = {}
HelpTip = { ButtonStyle = { Next = 5, GotIt = 4, Close = 1 }, Point = { LeftEdgeCenter = 11, RightEdgeCenter = 8, TopEdgeCenter = 2, BottomEdgeCenter = 5 },
	Show = function(self, parent, info) table.insert(TIPS, info) end, Hide = function() end, HideAll = function() end, HideAllSystem = function() end }
local keepProfiles = SetGoDB.profiles
SetGoDB.profiles = {}
ns.db.guideSeen = nil
ns.Open()
check(F:IsShown() and ns.creating and ns.form.choosing, "no profile: SetGo! on the presets menu")
check(not ns.db.guideSeen, "build 66: the first profile's guide no longer starts by itself")
-- the current configuration, customized, saved and applied
ns.form.pick = ns.CurrentPreset()
ns.FormCustomize()
ns.FormFrames().name:SetText("First")
RELOADED = 0
ns.FormButton()
check(LastPopup().which == "SETGO_CONFIRM", "Save and apply asks")
LastPopup().data.onAccept()
local first = SetGoDB.profiles.First
check(first and SetGoCharDB.profile == "First", "first profile made and applied")
check(first.scope.settings == "global" and first.scope.keys == "profile" and first.scope.bars == "profile", "settings Global, keys and bars its own")
check(first.layoutText ~= nil, "its own layout (text)")
local slotFound
for _, l in ipairs(LAYOUTS.layouts) do
	if l.layoutName == "SetGo!: First" and l.layoutType == 2 then slotFound = true end
end
check(slotFound and SetGoCharDB.slotName == "SetGo!: First", "a character layout, SetGo!: First, in use")
ns.ResumeSkills()
-- a preset from the menu: Apply makes it a profile at once
SetGoDB.profiles = { First = first }
ns.Open()
ns.LeaveForm(function() ns.SlotClick("options", nil) end)
ns.form.pick = ns.PresetList()[1]
RELOADED = 0
ns.FormButton()
check(LastPopup().which == "SETGO_CONFIRM", "preset asks")
LastPopup().data.onAccept()
local made = SetGoDB.profiles[ns.PresetList()[1].name]
check(made and SetGoCharDB.profile == ns.PresetList()[1].name and made.scope.settings == "global", "preset applied, settings Global")
ns.ResumeSkills()
SetGoDB.profiles = keepProfiles
if F:IsShown() then ns.Toggle() RUN_TIMERS() end

-- 0.26: the tour (Blizzard's help tips), after the first profile
TIPS = {}
HelpTip = { ButtonStyle = { Next = 5, GotIt = 4 }, Point = { LeftEdgeCenter = 11, RightEdgeCenter = 8, TopEdgeCenter = 2, BottomEdgeCenter = 5 },
	Show = function(self, parent, info) table.insert(TIPS, info) end, HideAllSystem = function() end }
EditModeManagerFrame = CreateFrame("Frame", "EditModeManagerFrame")
EditModeManagerFrame:Hide()
local tourFrame = CreateFrame("Frame", "TourTarget", UIParent)
ns.RegisterModule({ key = "hide", title = "Hide", items = function() return {} end,
	tour = { { text = "Chat tip", frame = tourFrame }, { text = "Chat two" } } })
ns.SetModuleOn("hide", true)
-- tips left over from the first profile: combat clears them (as in the game)
FIRE_EVENT("PLAYER_REGEN_DISABLED")
FIRE_EVENT("PLAYER_REGEN_ENABLED")
if F:IsShown() then ns.Toggle() RUN_TIMERS() end
SetGoCharDB.tourPending = true
ns.db.introSeen = nil
if SetGoQuickFrame:IsShown() then ns.ToggleQuick() end -- left open above
LibDBIcon10_SetGo._parent = UIParent -- the mock's Minimap is never on screen
FIRE_EVENT("PLAYER_ENTERING_WORLD", false, true)
RUN_TIMERS()
check(#TIPS == 1 and TIPS[1].text:find(ns.L.TOUR_QUICK, 1, true), "tour: starts after the reload, on the minimap button")
-- the Quick Menu open: its icons, one at a time
ns.ToggleQuick()
RUN_TICKERS()
check(#TIPS == 2 and TIPS[2].text:find(ns.L.TOUR_OPTIONS, 1, true), "tour: the options icon")
TIPS[2].onAcknowledgeCallback()
RUN_TIMERS()
check(#TIPS == 3 and TIPS[3].text:find(ns.L.TOUR_PROFILES, 1, true), "tour: the profiles icon")
TIPS[3].onAcknowledgeCallback()
RUN_TIMERS()
check(#TIPS == 4 and TIPS[4].text:find(ns.L.TOUR_MODULES, 1, true) and TIPS[4].buttonStyle == HelpTip.ButtonStyle.GotIt, "tour: the modules icon, the last one")
TIPS[4].onAcknowledgeCallback()
RUN_TIMERS()
check(ns.db.introSeen, "tour: the introduction once for the account")
check(#TIPS == 5 and TIPS[5].text:find("Chat tip", 1, true) and not TIPS[5].hideArrow, "tour: a module's tip, at its frame")
TIPS[5].onAcknowledgeCallback()
RUN_TIMERS()
check(#TIPS == 6 and TIPS[6].hideArrow and TIPS[6].buttonStyle == HelpTip.ButtonStyle.GotIt, "tour: no frame, no arrow; the last one Got it")
TIPS[6].onAcknowledgeCallback()
RUN_TIMERS()
check(SetGoCharDB.tourPending == nil, "tour: done, not again")
ns.ToggleQuick()
-- build 10: Show the tour replays the first profile's tips
check(ns.StartGuide() and ns.db.guideSeen, "tour: again from SetGo!'s page (the first profile's tips)")
ns.Toggle()
RUN_TIMERS()

-- 0.27: the profile's layout: Edit Mode changes go back into it; another
-- character asks before taking a newer one
SetGoDB.profiles.First = first
SetGoCharDB.profile = "First"
check(ns.WriteSlot("First", first) and SetGoCharDB.slotName == "SetGo!: First", "switching profile rewrites the one SetGo! layout")
local slots = 0
for _, l in ipairs(LAYOUTS.layouts) do
	if l.layoutName:find("^SetGo!: ") then slots = slots + 1 end
end
check(slots == 1, "still one SetGo! layout on this character")
local pos
for i, l in ipairs(LAYOUTS.layouts) do
	if l.layoutName == "SetGo!: First" then pos = i end
end
LAYOUTS.activeLayout = 2 + pos
LAYOUTS.layouts[pos].src = "EDITED"
local rev = first.layoutRev
ns.CaptureSlot()
check(first.layoutText == "EDITED" and first.layoutRev == rev + 1 and SetGoCharDB.slotApplied.rev == rev + 1, "Edit Mode: the change saved in the profile")
check(ns.SlotCurrent("First", first), "and it's current here")
-- another character changed it
first.layoutText, first.layoutRev = "NEWER", first.layoutRev + 1
check(not ns.SlotCurrent("First", first), "a newer version: not current")
ns.CheckNewerLayout()
check(LastPopup().which == "SETGO_LAYOUT_UPDATE", "asks before updating")
RELOADED = 0
StaticPopupDialogs.SETGO_LAYOUT_UPDATE.OnAccept(nil, LastPopup().data)
check(RELOADED == 1 and ns.SlotCurrent("First", first), "updated and reloaded")
first.layoutRev = first.layoutRev + 1
ns.CheckNewerLayout()
StaticPopupDialogs.SETGO_LAYOUT_UPDATE.OnCancel(nil, LastPopup().data)
local n = #POPUPS
ns.CheckNewerLayout()
check(#POPUPS == n, "declined: not asked again for that version")

-- 0.28: what modules keep with the layout (the Fetch! bar) goes in the profile
local FBAR = {}
ns.RegisterModule({ key = "fetch", title = "Fetch", items = function() return {} end,
	GetLayoutData = function(name) local t = FBAR[name] if not t then return nil end local o = {} for k, v in pairs(t) do o[k] = v end return o end,
	SetLayoutData = function(name, data) FBAR[name] = data end })
for i, l in ipairs(LAYOUTS.layouts) do
	if l.layoutName == "SetGo!: First" then LAYOUTS.activeLayout = 2 + i end
end
FBAR["SetGo!: First"] = { x = 7, barArt = true }
rev = first.layoutRev
ns.CaptureSlot()
check(first.layoutData and first.layoutData.fetch.x == 7 and first.layoutRev == rev + 1, "Edit Mode: the bar saved in the profile")
ns.CaptureSlot()
check(first.layoutRev == rev + 1, "nothing changed: not saved again")
local code = ns.ExportProfile("First")
check(code:find(";F=", 1, true), "export: the bar goes")
local parsed = ns.ParseProfileText(code)
check(parsed.layoutData.fetch.x == 7 and parsed.layoutData.fetch.barArt == true, "import: the bar read")
for k in pairs(SetGoDB.profiles) do if k ~= "First" then SetGoDB.profiles[k] = nil end end
parsed.layoutData.fetch.x = 42
ns.CreateProfile(ns.PresetOpts({ prof = parsed, name = "Bar test" }))
check(FBAR["SetGo!: Bar test"] and FBAR["SetGo!: Bar test"].x == 42, "a preset: its bar goes into the SetGo! layout")
check(SetGoDB.profiles["Bar test"].layoutData.fetch.x == 42, "and stays in the profile")

-- 0.29: Blizzard's two layouts as presets: the layout only, modules off,
-- settings Global, keys and bars its own
local bp = ns.BlizzardPresets()
check(#bp == 2 and bp[1].blizzard ~= nil, "Blizzard's two layouts in the presets menu")
local bo = ns.PresetOpts(bp[1])
check(bo and bo.layout.template and bo.customModules and bo.modules.fetch == false, "a Blizzard preset: its layout, the modules off")
check(bo.scope.settings == "global" and bo.scope.keys == "profile" and bo.scope.bars == "profile", "a Blizzard preset: settings Global, keys and bars its own")
-- build 14: backups (the game keeps five; export and import as a code)
local STORE = {}
C_EncodingUtil = {
	SerializeCBOR = function(t) STORE[#STORE + 1] = t return "T" .. #STORE end,
	DeserializeCBOR = function(s) return STORE[tonumber(s:sub(2))] end,
	CompressString = function(s) return s end, DecompressString = function(s) return s end,
	EncodeBase64 = function(s) return s end, DecodeBase64 = function(s) return s end,
}
GetNumMacros = function() return 1, 0 end
GetMacroInfo = function(i) if i == 1 then return "Heal", 134400, "/cast Heal" end end
ns.db.backups = {}
for i = 1, 6 do ns.CreateBackup() end
check(#ns.Backups() == 5, "backups: the game keeps the last five")
local backup = ns.Backups()[1]
check(backup.profiles and backup.profiles.profiles and backup.profiles.profiles.First ~= nil and backup.macros.account[1].name == "Heal", "a backup holds the profiles and the macros")
local backupCode = ns.PackBackup(backup)
check(backupCode and backupCode:find("^SGB1:") and ns.UnpackBackup(backupCode) == backup, "export and import: the code read back")
check(ns.UnpackBackup("SGP1;rubbish") == nil, "a code that isn't a backup: refused")
check(ns.DeleteBackup(backup) and #ns.Backups() == 4, "delete one")
C_EncodingUtil = nil

-- 1.8.0: Switch!, a loadout from the Quick Menu: spec, equipment, profile
do
	local GEAR = { [1] = 11, [16] = 21 }
	local SETS = { [7] = { name = "Tank", items = { [1] = 12, [16] = 22 } } }
	local wore, stored
	local function Worn(set)
		for slot = 1, 19 do
			if (set.items[slot] or 0) ~= (GEAR[slot] or 0) then return false end
		end
		return true
	end
	C_EquipmentSet = {
		GetEquipmentSetID = function(name) for id, s in pairs(SETS) do if s.name == name then return id end end end,
		GetEquipmentSetIDs = function() local t = {} for id in pairs(SETS) do t[#t + 1] = id end return t end,
		GetEquipmentSetInfo = function(id) local s = SETS[id] if s then return s.name, 134400, id, Worn(s) end end,
		GetItemIDs = function(id) return SETS[id].items end,
		GetIgnoredSlots = function() return {} end,
		ClearIgnoredSlotsForSave = function() end, IgnoreSlotForSave = function() end,
		UseEquipmentSet = function(id) wore = id GEAR = {} for k, v in pairs(SETS[id].items) do GEAR[k] = v end end,
		SaveEquipmentSet = function(id) stored = id SETS[id].items = {} for k, v in pairs(GEAR) do SETS[id].items[k] = v end end,
	}
	GetInventoryItemID = function(_, slot) return GEAR[slot] end
	GetInventoryItemLink = function(_, slot) return GEAR[slot] and "[item " .. GEAR[slot] .. "]" end
	C_Item.GetItemInfoInstant = function(id) return id, "", "", "", 1, 4, 1 end
	GetNumSpecGroups = function() return 2 end
	local casting
	C_SpecializationInfo.SetActiveSpecGroup = function(i) casting = i end
	COMBAT, TALENT, TIMERS = false, 1, {}

	local from = #FRAMES
	LOAD(B .. "/SetGo_Switch", { "Switch.lua" }, "SetGo_Switch", {})
	local function Fire(e, ...)
		for i = from + 1, #FRAMES do
			local f = FRAMES[i]
			if f._events[e] and f._scripts.OnEvent then f._scripts.OnEvent(f, e, ...) end
		end
	end
	ns.db.modulesOff = nil
	if type(ns.db.modules) == "table" then ns.db.modules.switch = nil end
	ns.SetModuleInProfile("switch", true)
	check(ns.ModuleOn("switch"), "Switch!: on by default")
	local other
	for name, p in pairs(ns.db.profiles) do
		if name ~= ns.ActivePreset() and p.id then other = name end
	end
	check(other ~= nil, "Switch!: another profile to change to")
	SetGoLoadoutsDB = { list = { { name = "Tanking", spec = 2, set = "Tank", profile = ns.db.profiles[other].id }, { name = "Gone", spec = 2, set = "Nope" } } }
	Fire("ADDON_LOADED", "SetGo_Switch")

	local def = ns.modules[#ns.modules]
	check(def.key == "switch" and def.quick, "Switch!: in the module list and the Quick Menu")
	local radios = {}
	def.quick.fill({ CreateRadio = function(_, text, is, use) radios[#radios + 1] = { text = text, is = is, use = use } end,
		CreateDivider = function() end, CreateButton = function() end }, function() end)
	check(#radios == 2 and not radios[1].is(), "Switch!: the loadouts listed, none in use")
	COMBAT = true
	radios[1].use()
	check(not casting, "Switch!: nothing changes in combat")
	COMBAT = false
	radios[2].use()
	check(not casting and not wore, "Switch!: a set that is gone: nothing changes")

	radios[1].use()
	check(casting == 2 and not wore, "Switch!: the spec first")
	TALENT = 2
	Fire("ACTIVE_TALENT_GROUP_CHANGED")
	COMBAT = true
	RUN_TIMERS()
	check(not wore, "Switch!: combat in the middle: the equipment waits")
	COMBAT = false
	Fire("PLAYER_REGEN_ENABLED")
	check(wore == 7, "Switch!: after combat the equipment goes on")
	local popups = #POPUPS
	Fire("EQUIPMENT_SWAP_FINISHED")
	RUN_TIMERS()
	check(#POPUPS == popups + 1 and LastPopup().text:find(other, 1, true), "Switch!: the profile last, and it asks")

	-- another piece put on by hand
	GEAR[1] = 13
	Fire("PLAYER_EQUIPMENT_CHANGED")
	RUN_TIMERS()
	check(LastPopup().which == "SETGO_SWITCH_SAVE", "Switch!: asks to save the new piece")
	StaticPopupDialogs.SETGO_SWITCH_SAVE.OnCancel(nil, LastPopup().data, "clicked")
	popups = #POPUPS
	Fire("PLAYER_EQUIPMENT_CHANGED")
	RUN_TIMERS()
	check(#POPUPS == popups and not stored, "Switch!: declined: not asked again, nothing saved")
	GEAR[1] = 14
	Fire("PLAYER_EQUIPMENT_CHANGED")
	RUN_TIMERS()
	check(#POPUPS == popups + 1, "Switch!: another piece: asked")
	StaticPopupDialogs.SETGO_SWITCH_SAVE.OnAccept(nil, LastPopup().data)
	check(stored == 7 and SETS[7].items[1] == 14, "Switch!: saved to the loadout's set")

	local page = CreateFrame("Frame")
	page.refreshers = {}
	local y = def.items()[1].build(page, 0, 400)
	for _, refresh in ipairs(page.refreshers) do refresh() end
	check(type(y) == "number" and y > 100, "Switch!: its page")
end
print("ALL PASSED")
