local ADDON, ns = ...

-- the Quick Menu's own words
local L = {
	TITLE = "Quick Menu",
	KEY = "Quick Menu key",
	KEY_DESC = "Opens and closes the Quick Menu (also a click on the minimap button). Click, then press a key; right click clears it. In combat, what the game doesn't let addons change is greyed out.",
	BINDING = "Open or close the Quick Menu",
	ENEMY = "Enemy nameplates",
	ENEMY_DESC = "Shows nameplates over enemies.",
	FRIEND = "Friendly player nameplates",
	FRIEND_DESC = "Shows nameplates over friendly players.",
	NPC_NAMES = "NPC names",
	MASTER = "Master volume",
	MUSIC = "Music volume",
	ALL_PLATES = "Always show nameplates",
	ALL_PLATES_DESC = "Shows nameplates all the time. Off: they only show in combat.",
	ADDONS = "Addon buttons",
	ADDONS_DESC = "Shows or hides the other addons' minimap buttons. To choose which ones are here, right click SetGo!'s minimap button.",
	OPTIONS = "SetGo! Options",
	PROFILES = "Open Profiles",
	PROFILE = "Profile",
	PROFILE_DESC = "Changes to another of your SetGo! profiles. You are asked first, as it may reload the interface.",
	PROFILE_NONE = "None in use",
	SET = "Equipment set",
	SET_DESC = "Puts on one of the equipment sets you saved in the character window. Nothing else changes.",
	SET_NONE = "None in use",
	SET_EMPTY = "No sets saved yet",
	EDIT_MODE = "Edit Mode",
	COOLDOWNS = "Cooldown Manager",
	COOLDOWNS_DESC = "Opens Blizzard's Cooldown Manager settings, where you choose which skills it shows and in what order.",
	CLICK = "Click Casting",
	CLICK_DESC = "Opens Blizzard's Click Casting: spells cast with a click on a unit frame (yours, your group's, your target's).",
	QUICKBIND = "Quick Keybind Mode",
	QUICKBIND_DESC = "Opens Blizzard's Quick Keybind Mode: mouse over a button and press a key to bind it.",
}
if GetLocale() == "ptBR" then
	L.TITLE = "Menu rápido"
	L.KEY = "Tecla do Menu rápido"
	L.KEY_DESC = "Abre e fecha o Menu rápido (também com um clique no botão do minimapa). Clica e carrega numa tecla; clique direito para a limpar. Em combate, fica a cinzento o que o jogo não deixa os addons mudar."
	L.BINDING = "Abrir ou fechar o Menu rápido"
	L.ENEMY = "Placas de nome dos inimigos"
	L.ENEMY_DESC = "Mostra as placas de nome por cima dos inimigos."
	L.FRIEND = "Placas de nome dos jogadores aliados"
	L.FRIEND_DESC = "Mostra as placas de nome por cima dos jogadores aliados."
	L.NPC_NAMES = "Nomes dos NPCs"
	L.MASTER = "Volume geral"
	L.MUSIC = "Volume da música"
	L.ALL_PLATES = "Mostrar sempre as placas de nome"
	L.ALL_PLATES_DESC = "Mostra as placas de nome a toda a hora. Desligado: só aparecem em combate."
	L.ADDONS = "Botões dos addons"
	L.ADDONS_DESC = "Mostra ou esconde os botões do minimapa dos outros addons. Para escolheres quais ficam aqui, clique direito no botão do SetGo! no minimapa."
	L.OPTIONS = "Opções do SetGo!"
	L.PROFILES = "Abrir perfis"
	L.PROFILE = "Perfil"
	L.PROFILE_DESC = "Muda para outro dos teus perfis do SetGo!. Pergunta primeiro, porque pode recarregar a interface."
	L.PROFILE_NONE = "Nenhum em uso"
	L.SET = "Set de equipamento"
	L.SET_DESC = "Põe um dos sets de equipamento que gravaste na janela da personagem. Não muda mais nada."
	L.SET_NONE = "Nenhum em uso"
	L.SET_EMPTY = "Ainda não há sets gravados"
	L.COOLDOWNS = "Gestor de recargas"
	L.COOLDOWNS_DESC = "Abre as definições do Gestor de recargas da Blizzard, onde escolhes que skills mostra e por que ordem."
	L.CLICK = "Lançamento por clique"
	L.CLICK_DESC = "Abre o Lançamento por clique da Blizzard: feitiços lançados com um clique numa unit frame (a tua, a do grupo, a do alvo)."
	L.QUICKBIND = "Modo de teclas rápido"
	L.QUICKBIND_DESC = "Abre o Modo de teclas rápido da Blizzard: passa o rato por cima de um botão e carrega numa tecla para a associar."
end
BINDING_NAME_SETGO_QUICK = L.BINDING
ns.QUICK_L = L

--------------------------------------------------------------------------------
-- The Quick Menu (once the Quick! module, now part of SetGo!): a small window by the minimap with a few settings that apply at
-- once (nameplates, NPC names, volume). It opens in combat too, with what the
-- game locks then (nameplates, names, Blizzard's windows) greyed out.
-- Nothing changed here goes into a SetGo! profile. Profiles compare and save
-- the value held (RestoreValue): the first time
-- Quick! changes a setting a profile keeps, the value before is held, and the
-- profile keeps seeing that one. The hold ends when a profile is applied,
-- when Quick! puts the setting back where it was, or when the setting is
-- changed anywhere else (that change is the player's). Holds are kept in
-- SetGoQuickCharDB.holds for settings stored per character, and in
-- SetGoQuickDB.holds for the rest.
-- Always on. Its key is on SetGo!'s own page.
--------------------------------------------------------------------------------

local SetGo = ns
local Try, Same = ns.Try, ns.Same

local db, charDB -- SetGoQuickDB (account), SetGoQuickCharDB (character)

--------------------------------------------------------------------------------
-- Settings
--------------------------------------------------------------------------------

-- Blizzard's own setting objects, found once they exist
local found = {}
local function BlizzardSetting(var)
	if found[var] then
		return found[var]
	end
	local s = Settings and Settings.GetSetting and Try(Settings.GetSetting, var)
	if type(s) == "table" and type(s.GetValue) == "function" then
		found[var] = s
		return s
	end
end

local ENEMY_CVAR = "nameplateShowEnemies"
-- older clients call it nameplateShowFriends
local function FriendCVar()
	if C_CVar.GetCVar("nameplateShowFriendlyPlayers") ~= nil then
		return "nameplateShowFriendlyPlayers"
	end
	return "nameplateShowFriends"
end
local NPC_NAMES = "PROXY_NPC_NAMES"
local ALL_CVAR = "nameplateShowAll"

-- the settings a profile can keep: the ones Quick! holds
local function Holdable(var)
	return var == ENEMY_CVAR or var == FriendCVar() or var == NPC_NAMES or var == ALL_CVAR
end

-- the value now, as text: the proxy setting's or the CVar's
local function Live(var)
	if var == NPC_NAMES then
		local s = BlizzardSetting(var)
		local v = s and Try(s.GetValue, s)
		return v ~= nil and tostring(v) or nil
	end
	return C_CVar.GetCVar(var)
end

--------------------------------------------------------------------------------
-- Holds
--------------------------------------------------------------------------------

local function PerCharacter(var)
	if C_CVar.GetCVarInfo then
		local ok, value, _, _, perCharacter = pcall(C_CVar.GetCVarInfo, var)
		if ok and value ~= nil then
			return perCharacter and true or false
		end
	end
	-- a proxy setting writes several CVars: kept with the character
	return true
end

local function Holds(var)
	local store = PerCharacter(var) and charDB or db
	if type(store.holds) ~= "table" then
		store.holds = {}
	end
	return store.holds
end

local function FindHold(var)
	if type(var) ~= "string" or not db then
		return
	end
	local lower = var:lower()
	for _, store in ipairs({ charDB, db }) do
		if type(store.holds) == "table" then
			for name, hold in pairs(store.holds) do
				if type(name) == "string" and name:lower() == lower and type(hold) == "table" then
					return name, store.holds, hold
				end
			end
		end
	end
end

-- a hold whose setting changed since Quick! wrote it ends: that change came
-- from somewhere else
local function ValidHold(var)
	local name, holds, hold = FindHold(var)
	if not name then
		return
	end
	local live = Live(name)
	if live ~= nil and not Same(live, hold.wrote) then
		holds[name] = nil
		return
	end
	return name, holds, hold
end

-- Quick! wrote a setting: before and after, as text
local function Remember(var, before, after)
	if not Holdable(var) or after == nil then
		return
	end
	local name, holds, hold = ValidHold(var)
	if not name then
		if before == nil or Same(before, after) then
			return
		end
		Holds(var)[var] = { base = tostring(before), wrote = tostring(after) }
	elseif Same(hold.base, after) then
		-- back where it was
		holds[name] = nil
	else
		hold.wrote = tostring(after)
	end
end

-- the core asks: the value profiles compare and save
local function RestoreValue(var)
	local _, _, hold = ValidHold(var)
	return hold and hold.base or nil
end

-- the core applied a profile with this setting: the hold ends
local function SetRestoreValue(var)
	local name, holds = FindHold(var)
	if name then
		holds[name] = nil
		return true
	end
	return false
end

--------------------------------------------------------------------------------
-- Reading and writing
--------------------------------------------------------------------------------

local function GetBool(var)
	if C_CVar.GetCVarBool then
		return C_CVar.GetCVarBool(var) and true or false
	end
	return C_CVar.GetCVar(var) == "1"
end

local function SetBool(var, on)
	local before = C_CVar.GetCVar(var)
	if before == nil then
		return
	end
	C_CVar.SetCVar(var, on and "1" or "0")
	Remember(var, before, C_CVar.GetCVar(var))
end

local function GetNumber(var, fallback)
	return tonumber(C_CVar.GetCVar(var)) or fallback
end

local function SetNumber(var, value)
	if C_CVar.GetCVar(var) ~= nil then
		C_CVar.SetCVar(var, tostring(value))
	end
end

-- NPC names: Blizzard's proxy setting, written straight to its own writer
-- (as SetGo! applies), so Blizzard's value changed callbacks don't run
-- tainted by us
local function GetNpcNames()
	local s = BlizzardSetting(NPC_NAMES)
	return s and tonumber(Try(s.GetValue, s))
end

local function SetNpcNames(value)
	local s = BlizzardSetting(NPC_NAMES)
	if not s then
		return
	end
	local before = Live(NPC_NAMES)
	if type(s.SetValueDerived) == "function" then
		pcall(s.SetValueDerived, s, value)
	else
		pcall(s.SetValue, s, value, true)
	end
	Remember(NPC_NAMES, before, Live(NPC_NAMES))
end

-- Blizzard's own words for the options, in Blizzard's order
local function NpcOptions()
	local G = SetGo.G
	return {
		{ value = 1, label = G("NPC_NAMES_DROPDOWN_TRACKED", "Tracked"), tooltip = G("NPC_NAMES_DROPDOWN_TRACKED_TOOLTIP") },
		{ value = 2, label = G("NPC_NAMES_DROPDOWN_HOSTILE", "Hostile"), tooltip = G("NPC_NAMES_DROPDOWN_HOSTILE_TOOLTIP") },
		{ value = 3, label = G("NPC_NAMES_DROPDOWN_INTERACTIVE", "Interactive"), tooltip = G("NPC_NAMES_DROPDOWN_INTERACTIVE_TOOLTIP") },
		{ value = 4, label = G("NPC_NAMES_DROPDOWN_ALL", "All"), tooltip = G("NPC_NAMES_DROPDOWN_ALL_TOOLTIP") },
		{ value = 5, label = G("NPC_NAMES_DROPDOWN_NONE", "None"), tooltip = G("NPC_NAMES_DROPDOWN_NONE_TOOLTIP") },
	}
end

--------------------------------------------------------------------------------
-- Quiet! (gone since 28/12/2026) took the world channels out of the chat
-- windows, and kept which in SetGoQuickCharDB.quiet: a character that had it on
-- gets them back at login
--------------------------------------------------------------------------------

local function ChatWindow(id)
	local f = _G["ChatFrame" .. id]
	return f and type(f.channelList) == "table" and f or nil
end

local function InWindow(f, name)
	for _, v in pairs(f.channelList) do
		if type(v) == "string" and v:lower() == name:lower() then
			return true
		end
	end
	return false
end

local function AddTo(f, name)
	local fn = f.AddChannel or ChatFrame_AddChannel
	if fn then
		pcall(fn, f, name)
	end
end

local function GiveBackChannels()
	local quiet = charDB and charDB.quiet
	if type(quiet) ~= "table" then
		return
	end
	local left = {}
	for id, names in pairs(type(quiet.windows) == "table" and quiet.windows or {}) do
		local f = ChatWindow(tonumber(id) or 0)
		for _, name in ipairs(f and type(names) == "table" and names or {}) do
			if not InWindow(f, name) then
				AddTo(f, name)
			end
			-- not in that channel now: tried again at the next login
			if not InWindow(f, name) then
				left[id] = left[id] or {}
				table.insert(left[id], name)
			end
		end
	end
	charDB.quiet = next(left) and { windows = left } or nil
end

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

local FRAME_W = 260
local PAD = 14
local CW = FRAME_W - 2 * PAD - 10
local TOP = 30

local frame
-- the options, under the shortcuts and the minimap buttons (Build)
local body
local refreshers, fullRefreshers = {}, {}
-- in combat: what the game locks is off. (The event comes just before
-- InCombatLockdown says so.)
local fighting = false

local function Sound(kit, fallback)
	if SetGo.Sound then
		SetGo.Sound(kit, fallback)
	end
end

local function TipScripts(region, title, text, hook)
	local function Enter(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(title, 1, 1, 1)
		if text then
			GameTooltip:AddLine(text, 1, 0.82, 0, true)
		end
		GameTooltip:Show()
	end
	local function Leave()
		GameTooltip:Hide()
	end
	if hook then
		region:HookScript("OnEnter", Enter)
		region:HookScript("OnLeave", Leave)
	else
		region:SetScript("OnEnter", Enter)
		region:SetScript("OnLeave", Leave)
	end
end

local function Refresh(full)
	for _, f in ipairs(refreshers) do
		pcall(f)
	end
	if full then
		for _, f in ipairs(fullRefreshers) do
			pcall(f)
		end
	end
end

local function Checkbox(y, label, tip, get, set)
	local cb = CreateFrame("CheckButton", nil, body, "UICheckButtonTemplate")
	cb:SetSize(26, 26)
	cb:SetPoint("TOPLEFT", body, "TOPLEFT", PAD, -y)
	if cb.text then
		cb.text:SetText("")
	end
	local fs = body:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	fs:SetPoint("LEFT", cb, "RIGHT", 2, 1)
	fs:SetWidth(CW - 28)
	fs:SetJustifyH("LEFT")
	fs:SetText(label)
	TipScripts(cb, label, tip)
	cb:SetScript("OnClick", function(self)
		Sound("IG_MAINMENU_OPTION_CHECKBOX_ON", 856)
		if not fighting then
			set(self:GetChecked() and true or false)
		end
		Refresh()
	end)
	refreshers[#refreshers + 1] = function()
		cb:SetChecked(get() and true or false)
		-- all of these are nameplate settings, locked in combat
		cb:SetEnabled(not fighting)
		fs:SetFontObject(fighting and GameFontDisable or GameFontHighlight)
	end
	return y + 28
end

local function Label(y, text)
	local fs = body:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	fs:SetPoint("TOPLEFT", body, "TOPLEFT", PAD + 4, -y)
	fs:SetWidth(CW)
	fs:SetJustifyH("LEFT")
	fs:SetText(text)
	return y + math.max(fs:GetStringHeight(), 12) + 5
end

local function Dropdown(y, label, tip, options, get, set)
	y = Label(y, label)
	local dd = CreateFrame("DropdownButton", nil, body, "WowStyle1DropdownTemplate")
	dd:SetPoint("TOPLEFT", body, "TOPLEFT", PAD + 4, -y)
	dd:SetWidth(CW - 4)
	TipScripts(dd, label, tip, true)
	refreshers[#refreshers + 1] = function()
		dd:SetEnabled(not fighting)
		dd:SetupMenu(function(_, root)
			for _, opt in ipairs(options()) do
				local desc = root:CreateRadio(opt.label, function()
					return Same(get(), opt.value)
				end, function()
					if not fighting then
						set(opt.value)
					end
				end)
				if opt.tooltip and desc and desc.SetTooltip then
					desc:SetTooltip(function(tooltip)
						GameTooltip_SetTitle(tooltip, opt.label)
						GameTooltip_AddNormalLine(tooltip, opt.tooltip)
					end)
				end
			end
		end)
	end
	frame.dropdowns = frame.dropdowns or {}
	frame.dropdowns[#frame.dropdowns + 1] = dd
	return y + 30
end

-- a list that changes things: the profiles, the equipment sets, and a module's own
-- (RegisterModule's quick: label, tip, none = the text
-- with nothing chosen, fill(root) = its entries). The window closes with a
-- choice: what comes next may ask something.
local function ModuleList(y, q)
	y = Label(y, q.label)
	local dd = CreateFrame("DropdownButton", nil, body, "WowStyle1DropdownTemplate")
	dd:SetPoint("TOPLEFT", body, "TOPLEFT", PAD + 4, -y)
	dd:SetWidth(CW - 4)
	TipScripts(dd, q.label, q.tip, true)
	if dd.SetDefaultText then
		dd:SetDefaultText(q.none)
	end
	refreshers[#refreshers + 1] = function()
		dd:SetEnabled(not fighting)
		dd:SetupMenu(function(_, root)
			q.fill(root, function()
				C_Timer.After(0, function()
					frame:Hide()
				end)
			end)
		end)
	end
	frame.dropdowns = frame.dropdowns or {}
	frame.dropdowns[#frame.dropdowns + 1] = dd
	return y + 34
end

local PROFILE_LIST = {
	label = L.PROFILE, tip = L.PROFILE_DESC, none = L.PROFILE_NONE,
	fill = function(root, close)
		for _, name in ipairs(ns.ProfileSlots()) do
			local p = ns.ProfileOf(name)
			local icon = p and p.icon
			root:CreateRadio((icon and "|T" .. icon .. ":16|t " or "") .. name, function()
				return name == ns.ActivePreset()
			end, function()
				close()
				if name ~= ns.ActivePreset() then
					ns.ConfirmApply(name)
				end
				return MenuResponse and MenuResponse.CloseAll
			end)
		end
	end,
}

-- the game's own equipment sets; the ones that are on are marked
local SET_LIST = {
	label = L.SET, tip = L.SET_DESC, none = L.SET_NONE,
	fill = function(root)
		local any = false
		for _, id in ipairs(Try(C_EquipmentSet.GetEquipmentSetIDs) or {}) do
			local name, icon = C_EquipmentSet.GetEquipmentSetInfo(id)
			if name then
				any = true
				local function Worn()
					return select(4, C_EquipmentSet.GetEquipmentSetInfo(id)) and true or false
				end
				root:CreateRadio((icon and "|T" .. icon .. ":16|t " or "") .. name, Worn, function()
					if not InCombatLockdown() and not Worn() then
						Try(C_EquipmentSet.UseEquipmentSet, id)
					end
					return MenuResponse and MenuResponse.CloseAll
				end)
			end
		end
		if not any then
			root:CreateTitle(L.SET_EMPTY)
		end
	end,
}

local function Percent(value)
	return ("%d%%"):format(math.floor((tonumber(value) or 0) * 100 + 0.5))
end

local function Slider(y, label, var, fallback)
	y = Label(y, label)
	local slider = CreateFrame("Frame", nil, body, "MinimalSliderWithSteppersTemplate")
	slider:SetPoint("TOPLEFT", body, "TOPLEFT", PAD + 4, -y)
	slider:SetSize(CW - 50, 20)
	local formatters
	if MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then
		formatters = { [MinimalSliderWithSteppersMixin.Label.Right] = Percent }
	end
	local busy = false
	slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
		if not busy then
			SetNumber(var, value)
		end
	end, slider)
	-- only when the window opens: refreshing while dragging would fight it
	fullRefreshers[#fullRefreshers + 1] = function()
		busy = true
		local value = math.max(0, math.min(1, GetNumber(var, fallback)))
		slider:Init(value, 0, 1, 100, formatters)
		busy = false
	end
	return y + 28
end

--------------------------------------------------------------------------------
-- Shortcuts: a row of icons at the top, no names (the tooltips have them):
-- SetGo!'s options, its profiles, its modules, then Blizzard's windows: Edit
-- Mode, Cooldown Manager, Quick Keybind Mode, Click Casting. Each is an atlas
-- of the game's (checked first), else an icon; pressed and disabled use the
-- same atlas's -down and -disabled, when the game has them. Blizzard's windows are only loaded when clicked: whether the game
-- has them is asked without loading them.
--------------------------------------------------------------------------------

local TAB = 28 -- an icon's size
local TAB_GAP = 4

local SHORTCUTS = {
	setgo = { atlas = "gamepad-radial-icon-gamemenu2", icon = "Interface\\Icons\\inv_misc_gear_01" },
	-- the first of these the client has
	profiles = { atlas = { "gamepad-radial-icon-adventureguide-up", "gamepad-radial-icon-adventure-guide-up", "gamepad-radial-icon-adventureguide" },
		icon = "Interface\\Icons\\INV_Misc_Book_09" },
	modules = { atlas = { "gamepad-radial-icon-editcrossbars-up", "gamepad-radial-icon-editcrossbars" },
		icon = "Interface\\Icons\\INV_Misc_Gear_02" },
	editmode = { atlas = { "gamepad-radial-icon-calendar", "gamepad-radial-icon-calendar-up" }, icon = "Interface\\Icons\\INV_Misc_Note_01" },
	cooldowns = { atlas = "gamepad-radial-icon-clock", icon = "Interface\\Icons\\INV_Misc_PocketWatch_01" },
	quickbind = { atlas = "gamepad-radial-icon-macros-up", icon = "Interface\\Icons\\INV_Misc_QuestionMark" },
	click = { atlas = "housing-hotkey-icon-leftclick", icon = "Interface\\Icons\\INV_Gauntlets_04" },
}

local tabs = {} -- the row, in order

-- always: works in combat too
local function Shortcut(art, label, desc, onClick, always)
	local b = CreateFrame("Button", nil, frame)
	tabs[#tabs + 1] = b
	b:SetSize(TAB, TAB)
	local tex = b:CreateTexture(nil, "ARTWORK")
	tex:SetAllPoints()
	local function Has(name)
		return SetGo.Art and SetGo.Art.AtlasExists and SetGo.Art.AtlasExists(name)
	end
	local atlas
	for _, name in ipairs(type(art.atlas) == "table" and art.atlas or { art.atlas }) do
		if not atlas and Has(name) then
			atlas = name
		end
	end
	-- the same icon, pressed and disabled
	local down, off
	if atlas then
		local base = atlas:gsub("%-up$", "")
		down = Has(base .. "-down") and base .. "-down"
		off = Has(base .. "-disabled") and base .. "-disabled"
	else
		tex:SetTexture(art.icon)
		tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	end
	local function Look(pressed)
		local locked = fighting and not always
		if atlas then
			tex:SetAtlas(locked and off or pressed and down or atlas)
		end
		-- without its own: a step down, or grey
		local step = pressed and not (atlas and down) and not locked and 1 or 0
		tex:ClearAllPoints()
		tex:SetPoint("TOPLEFT", step, -step)
		tex:SetPoint("BOTTOMRIGHT", step, -step)
		local grey = locked and not off
		tex:SetDesaturated(grey and true or false)
		tex:SetAlpha(grey and 0.4 or 1)
	end
	Look()
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	TipScripts(b, label, desc)
	b:SetScript("OnClick", onClick)
	b:SetScript("OnMouseDown", function()
		Look(true)
	end)
	b:SetScript("OnMouseUp", function()
		Look()
	end)
	b:SetScript("OnHide", function()
		Look()
	end)
	if not always then
		refreshers[#refreshers + 1] = function()
			b:SetEnabled(not fighting)
			Look()
		end
	end
	return b
end

-- opens one of Blizzard's windows (frameOf: returns it, loading it first if
-- needed; toggle: Blizzard's own way to open it, if any)
local function OpenWindow(frameOf, toggle)
	return function()
		if InCombatLockdown() then
			return
		end
		local f = frameOf()
		frame:Hide()
		if toggle and toggle() then
			return
		end
		if not f then
			return
		end
		if f:IsShown() then
			HideUIPanel(f)
		else
			ShowUIPanel(f)
		end
	end
end

-- one of Blizzard's addons is there (not loaded by asking)
local function HasAddOn(name)
	if C_AddOns and C_AddOns.DoesAddOnExist then
		local ok, has = pcall(C_AddOns.DoesAddOnExist, name)
		return ok and has and true or false
	end
	return false
end

-- loaded on the click, if the game keeps it apart
local function Load(name)
	if C_AddOns and C_AddOns.LoadAddOn and not (C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(name)) then
		pcall(C_AddOns.LoadAddOn, name)
	end
end

-- Blizzard's Cooldown Manager settings (the skills it shows)
local function CooldownSettings()
	if not CooldownViewerSettings then
		Load("Blizzard_CooldownViewer")
	end
	return CooldownViewerSettings
end

-- Click Casting
local function ClickFrame()
	if not ClickBindingFrame then
		Load("Blizzard_ClickBindingUI")
	end
	return ClickBindingFrame
end

-- the ones this client has, in a row
local function Shortcuts()
	local own = {} -- SetGo!'s three, for the tour (Tour.lua)
	ns.quickIcons = own
	own.options = Shortcut(SHORTCUTS.setgo, L.OPTIONS, nil, function()
		frame:Hide()
		if not InCombatLockdown() then
			ns.OpenOptions()
		end
	end)
	own.profiles = Shortcut(SHORTCUTS.profiles, L.PROFILES, nil, function()
		frame:Hide()
		if SetGo.Open then
			SetGo.Open()
		end
	end, true)
	if ns.OpenModules then
		own.modules = Shortcut(SHORTCUTS.modules, ns.L.MODULES, nil, function()
			frame:Hide()
			if not InCombatLockdown() then
				ns.OpenModules()
			end
		end)
	end
	if EditModeManagerFrame then
		Shortcut(SHORTCUTS.editmode, SetGo.G("HUD_EDIT_MODE_MENU", L.EDIT_MODE), nil, OpenWindow(function()
			return EditModeManagerFrame
		end))
	end
	if CooldownViewerSettings or HasAddOn("Blizzard_CooldownViewer") or C_CVar.GetCVar("cooldownViewerEnabled") ~= nil then
		Shortcut(SHORTCUTS.cooldowns, SetGo.G("COOLDOWN_VIEWER_LABEL", L.COOLDOWNS), L.COOLDOWNS_DESC, OpenWindow(CooldownSettings))
	end
	if QuickKeybindFrame then
		Shortcut(SHORTCUTS.quickbind, SetGo.G("QUICK_KEYBIND_MODE", L.QUICKBIND), L.QUICKBIND_DESC, OpenWindow(function()
			return QuickKeybindFrame
		end))
	end
	if ClickBindingFrame or ToggleClickBindingFrame or HasAddOn("Blizzard_ClickBindingUI") then
		Shortcut(SHORTCUTS.click, SetGo.G("CLICK_CAST_BINDINGS", L.CLICK), L.CLICK_DESC, OpenWindow(ClickFrame, function()
			if type(ToggleClickBindingFrame) == "function" then
				ToggleClickBindingFrame()
				return true
			end
		end))
	end
	-- centred (the window's inside is 1 to the left of its middle)
	local x = (FRAME_W - #tabs * TAB - (#tabs - 1) * TAB_GAP) / 2 - 1
	for i, b in ipairs(tabs) do
		b:SetPoint("TOPLEFT", frame, "TOPLEFT", x + (i - 1) * (TAB + TAB_GAP), -TOP)
	end
	return TOP + TAB
end

-- A line across; with a gap, in two halves around its middle
local function Line()
	local left, right = frame:CreateTexture(nil, "ARTWORK"), frame:CreateTexture(nil, "ARTWORK")
	for _, tex in ipairs({ left, right }) do
		tex:SetHeight(1)
		tex:SetColorTexture(1, 0.82, 0, 0.3)
	end
	return function(y, gap)
		left:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -y)
		left:SetPoint("TOPRIGHT", frame, "TOP", -1 - gap, -y)
		right:SetPoint("TOPLEFT", frame, "TOP", -1 + gap, -y)
		right:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD - 2, -y)
		left:SetShown(y > 0)
		right:SetShown(y > 0)
	end
end

-- The plus in the middle of the line: the other addons' buttons out or away
-- (MinimapButtons.lua), kept for the account. Which ones: the menu of SetGo!'s
-- minimap button
local function Expander()
	local b = CreateFrame("Button", nil, frame)
	b:SetSize(18, 18)
	b:SetHitRectInsets(-6, -6, -4, -4)
	b:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight", "ADD")
	TipScripts(b, L.ADDONS, L.ADDONS_DESC)
	b:SetScript("OnClick", function()
		if not ns.MinimapButtons then
			return
		end
		db.addons = not db.addons or nil
		Sound("IG_MAINMENU_OPTION_CHECKBOX_ON", 856)
		ns.MinimapButtons.Show(frame)
	end)
	return b
end

-- By the minimap, on the side with room (Edit Mode can move it): open to
-- its right when it sits in the left half of the screen, and level with its
-- top or bottom edge, whichever is nearer the screen edge.
local function Place()
	frame:ClearAllPoints()
	local mm = Minimap
	local mx, my
	if mm and mm:IsVisible() then
		mx, my = mm:GetCenter()
	end
	if not mx then
		frame:SetPoint("CENTER")
		return
	end
	local scale = mm:GetEffectiveScale() / UIParent:GetEffectiveScale()
	mx, my = mx * scale, my * scale
	local ux, uy = UIParent:GetCenter()
	local v = my >= uy and "TOP" or "BOTTOM"
	if mx < ux then
		frame:SetPoint(v .. "LEFT", mm, v .. "RIGHT", 10, 0)
	else
		frame:SetPoint(v .. "RIGHT", mm, v .. "LEFT", -10, 0)
	end
end

local function CloseMenus()
	for _, dd in ipairs(frame and frame.dropdowns or {}) do
		if dd.CloseMenu then
			pcall(dd.CloseMenu, dd)
		end
	end
end

-- what changes what it shows, while open
local WATCHED = { "CVAR_UPDATE", "EQUIPMENT_SWAP_FINISHED", "EQUIPMENT_SETS_CHANGED", "PLAYER_EQUIPMENT_CHANGED" }

local function Build()
	frame = CreateFrame("Frame", "SetGoQuickFrame", UIParent, "ButtonFrameTemplate")
	ns.ScaleFrame(frame)
	frame:SetFrameStrata("HIGH")
	frame:SetToplevel(true)
	frame:EnableMouse(true)
	frame:SetClampedToScreen(true)
	Try(ButtonFrameTemplate_HidePortrait, frame)
	Try(ButtonFrameTemplate_HideButtonBar, frame)
	Try(frame.SetTitle, frame, L.TITLE)
	if type(frame.Inset) == "table" then
		frame.Inset:ClearAllPoints()
		frame.Inset:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -24)
		frame.Inset:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 4)
	end

	-- on top: the shortcuts in a row, a thin line, the minimap buttons (when
	-- any, MinimapButtons.lua) and the options (body)
	local lineY = Shortcuts() + 14
	frame.sectionTop = lineY + 12
	body = CreateFrame("Frame", nil, frame)
	body:SetWidth(FRAME_W)
	local line, line2 = Line(), Line()
	local plus = Expander()
	plus:SetPoint("CENTER", frame, "TOP", -1, -lineY)
	function frame.SectionOpen()
		return db.addons == true
	end
	-- any: there are gathered buttons, so the plus is there. h: their height
	-- (0: away). The options go under them, after a line of their own, and
	-- the window is that much taller.
	function frame.SetSection(h, any)
		h = h or 0
		line(lineY, any and 14 or 0)
		plus:SetShown(any and true or false)
		local art = h > 0 and "Minus" or "Plus"
		plus:SetNormalTexture("Interface\\Buttons\\UI-" .. art .. "Button-Up")
		plus:SetPushedTexture("Interface\\Buttons\\UI-" .. art .. "Button-Down")
		local top = any and frame.sectionTop or lineY + 1
		if h > 0 then
			top = top + h + 2
			line2(top, 0)
			top = top + 1
		else
			line2(0, 0)
		end
		body:ClearAllPoints()
		body:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -top)
		frame:SetSize(FRAME_W, top + (frame.bodyHeight or 0) + 16)
	end
	local y = 6
	-- the profile, the equipment set, then the modules' own lists (Switch!'s loadouts)
	y = ModuleList(y, PROFILE_LIST)
	if C_EquipmentSet and C_EquipmentSet.GetEquipmentSetIDs and C_EquipmentSet.UseEquipmentSet then
		y = ModuleList(y, SET_LIST)
	end
	for _, def in ipairs(ns.modules or {}) do
		if type(def.quick) == "table" and ns.ModuleOn(def.key) then
			y = ModuleList(y, def.quick)
		end
	end
	y = Checkbox(y, L.ENEMY, L.ENEMY_DESC, function()
		return GetBool(ENEMY_CVAR)
	end, function(on)
		SetBool(ENEMY_CVAR, on)
	end)
	y = Checkbox(y, L.FRIEND, L.FRIEND_DESC, function()
		return GetBool(FriendCVar())
	end, function(on)
		SetBool(FriendCVar(), on)
	end)
	-- Blizzard's Always Show Nameplates (off: only in combat)
	if C_CVar.GetCVar(ALL_CVAR) ~= nil then
		y = Checkbox(y, SetGo.G("UNIT_NAMEPLATES_AUTOMODE", L.ALL_PLATES), SetGo.G("OPTION_TOOLTIP_UNIT_NAMEPLATES_AUTOMODE", L.ALL_PLATES_DESC), function()
			return GetBool(ALL_CVAR)
		end, function(on)
			SetBool(ALL_CVAR, on)
		end)
	end
	-- only when this client has Blizzard's NPC names setting
	if BlizzardSetting(NPC_NAMES) then
		y = y + 4
		y = Dropdown(y, SetGo.G("SHOW_NPC_NAMES", L.NPC_NAMES), SetGo.G("OPTION_TOOLTIP_NPC_NAMES_DROPDOWN"), NpcOptions, GetNpcNames, function(value)
			SetNpcNames(value)
			Refresh()
		end)
	end
	y = y + 4
	y = Slider(y, SetGo.G("MASTER_VOLUME", L.MASTER), "Sound_MasterVolume", 1)
	y = Slider(y, SetGo.G("MUSIC_VOLUME", L.MUSIC), "Sound_MusicVolume", 0.4)
	y = y + 4
	body:SetHeight(y)
	frame.bodyHeight = y
	-- with no minimap buttons; MinimapButtons.lua gives the room it needs
	frame.SetSection(0)

	-- Esc, the X, the key and the menu close it
	if UISpecialFrames then
		tinsert(UISpecialFrames, "SetGoQuickFrame")
	end
	local close = frame.CloseButton or _G.SetGoQuickFrameCloseButton
	if close then
		close:SetScript("OnClick", function()
			frame:Hide()
		end)
	end

	-- the game's own keys (nameplates) or menus change these while open
	local waiting = false
	frame:SetScript("OnEvent", function()
		if waiting then
			return
		end
		waiting = true
		C_Timer.After(0.1, function()
			waiting = false
			if frame:IsShown() then
				Refresh()
			end
		end)
	end)
	frame:SetScript("OnShow", function(self)
		Sound("IG_MAINMENU_OPEN", 850)
		for _, event in ipairs(WATCHED) do
			pcall(self.RegisterEvent, self, event)
		end
		Refresh(true)
	end)
	frame:SetScript("OnHide", function(self)
		CloseMenus()
		for _, event in ipairs(WATCHED) do
			pcall(self.UnregisterEvent, self, event)
		end
		Sound("IG_MAINMENU_CLOSE", 851)
	end)
	frame:Hide()
end

local function Open()
	fighting = InCombatLockdown() and true or false
	if not frame then
		Build()
	end
	Place()
	frame:Show()
end

-- the key (Bindings.xml) and the minimap button's click
function ns.ToggleQuick()
	-- a secure button of another addon gathered in it locks it in combat
	if frame and InCombatLockdown() and frame:IsProtected() then
		return
	end
	if frame and frame:IsShown() then
		frame:Hide()
	else
		Open()
	end
end

function SetGo_ToggleQuick()
	ns.ToggleQuick()
end

-- The Quick! module folder (SetGo_Quick) from before: switched off and left
-- asleep, and the player told it can go
function ns.RetireQuickModule()
	if ns.db and type(ns.db.modules) == "table" then
		ns.db.modules.quick = false
	end
	local exists = C_AddOns and C_AddOns.DoesAddOnExist and Try(C_AddOns.DoesAddOnExist, "SetGo_Quick")
	if exists and C_AddOns.DisableAddOn then
		Try(C_AddOns.DisableAddOn, "SetGo_Quick")
		C_Timer.After(8, function()
			ns.Print(ns.L.MSG_OLD_QUICK)
		end)
	end
end

-- the values it holds, for the core (Core.lua: HeldValue, TellModules)
ns.quickHold = { RestoreValue = RestoreValue, SetRestoreValue = SetRestoreValue }

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == ADDON then
			SetGoQuickDB = type(SetGoQuickDB) == "table" and SetGoQuickDB or {}
			SetGoQuickCharDB = type(SetGoQuickCharDB) == "table" and SetGoQuickCharDB or {}
			db, charDB = SetGoQuickDB, SetGoQuickCharDB
		end
	elseif event == "PLAYER_LOGIN" then
		-- once the chat windows and the channels are in
		if charDB and charDB.quiet then
			C_Timer.After(8, GiveBackChannels)
		end
	else
		fighting = event == "PLAYER_REGEN_DISABLED"
		if frame and frame:IsShown() then
			if fighting then
				CloseMenus()
			end
			Refresh()
		end
	end
end)
