local ADDON, ns = ...

-- the Quick Menu's own words
local L = {
	TITLE = "Quick Menu",
	KEY = "Quick Menu key",
	KEY_DESC = "Opens and closes the Quick Menu (also a click on the minimap button). Click, then press a key; right click clears it. It does nothing in combat.",
	BINDING = "Open or close the Quick Menu",
	ENEMY = "Enemy nameplates",
	ENEMY_DESC = "Shows nameplates over enemies.",
	FRIEND = "Friendly player nameplates",
	FRIEND_DESC = "Shows nameplates over friendly players.",
	NPC_NAMES = "NPC names",
	MASTER = "Master volume",
	MUSIC = "Music volume",
	QUIET = "Quiet!",
	QUIET_DESC = "Hides the world channels (General, Trade, Local Defense and the rest) from your chat windows. You stay in them. Click again and they come back to the windows they were in. Channels you made or joined yourself are left alone.",
	SILHOUETTE = "Show silhouette when obscured",
	SILHOUETTE_DESC = "Shows your character's outline when something stands between it and the camera.",
	ALL_PLATES = "Always show nameplates",
	ALL_PLATES_DESC = "Shows nameplates all the time. Off: they only show in combat.",
	OPEN_SETGO = "Open SetGo!",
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
	L.KEY_DESC = "Abre e fecha o Menu rápido (também com um clique no botão do minimapa). Clica e carrega numa tecla; clique direito para a limpar. Em combate não faz nada."
	L.BINDING = "Abrir ou fechar o Menu rápido"
	L.ENEMY = "Placas de nome dos inimigos"
	L.ENEMY_DESC = "Mostra as placas de nome por cima dos inimigos."
	L.FRIEND = "Placas de nome dos jogadores aliados"
	L.FRIEND_DESC = "Mostra as placas de nome por cima dos jogadores aliados."
	L.NPC_NAMES = "Nomes dos NPCs"
	L.MASTER = "Volume geral"
	L.MUSIC = "Volume da música"
	L.QUIET_DESC = "Esconde os canais do mundo (Geral, Comércio, Defesa Local e os outros) das tuas janelas de chat. Continuas neles. Clica outra vez e voltam às janelas onde estavam. Os canais que criaste ou onde entraste por conta própria ficam como estão."
	L.SILHOUETTE = "Mostrar silhueta quando escondido"
	L.SILHOUETTE_DESC = "Mostra o contorno da tua personagem quando alguma coisa fica entre ela e a câmara."
	L.ALL_PLATES = "Mostrar sempre as placas de nome"
	L.ALL_PLATES_DESC = "Mostra as placas de nome a toda a hora. Desligado: só aparecem em combate."
	L.OPEN_SETGO = "Abrir SetGo!"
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
-- once (nameplates, NPC names, volume) and Quiet!, which hides the world
-- channels from the chat windows. It closes in combat and doesn't come back
-- by itself; its key does nothing in combat.
-- Nothing changed here goes into a SetGo! profile. Profiles compare and save
-- the value a module holds (RestoreValue), as with Look!: the first time
-- Quick! changes a setting a profile keeps, the value before is held, and the
-- profile keeps seeing that one. The hold ends when a profile is applied,
-- when Quick! puts the setting back where it was, or when the setting is
-- changed anywhere else (that change is the player's). Holds are kept in
-- SetGoQuickCharDB.holds for settings stored per character, and in
-- SetGoQuickDB.holds for the rest. Quiet! remembers the channels it took out
-- of each chat window in SetGoQuickCharDB.quiet.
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
local SILHOUETTE_CVAR = "occludedSilhouettePlayer"

-- the settings a profile can keep: the ones Quick! holds
local function Holdable(var)
	return var == ENEMY_CVAR or var == FriendCVar() or var == NPC_NAMES or var == ALL_CVAR or var == SILHOUETTE_CVAR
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
-- Quiet!: the world channels out of the chat windows (the player stays in
-- them), and back into the same windows
--------------------------------------------------------------------------------

local WORLD_CHANNELS = { "General", "Trade", "LocalDefense", "WorldDefense", "LookingForGroup", "GuildRecruitment", "Services", "NewcomerChat" }

local function GameChannels()
	local set = {}
	for _, name in ipairs(WORLD_CHANNELS) do
		set[name:lower()] = true
	end
	if EnumerateServerChannels then
		for _, name in ipairs({ EnumerateServerChannels() }) do
			if type(name) == "string" then
				set[name:lower()] = true
			end
		end
	end
	return set
end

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

local function RemoveFrom(f, name)
	local fn = f.RemoveChannel or ChatFrame_RemoveChannel
	if fn then
		pcall(fn, f, name)
	end
end

local function AddTo(f, name)
	local fn = f.AddChannel or ChatFrame_AddChannel
	if fn then
		pcall(fn, f, name)
	end
end

local function IsQuiet()
	return charDB and type(charDB.quiet) == "table" and charDB.quiet.on == true
end

local function QuietOn()
	local game = GameChannels()
	local windows = {}
	for id = 1, NUM_CHAT_WINDOWS or 10 do
		local f = ChatWindow(id)
		if f then
			local names = {}
			for _, v in pairs(f.channelList) do
				if type(v) == "string" and game[v:lower()] then
					names[#names + 1] = v
				end
			end
			for _, name in ipairs(names) do
				RemoveFrom(f, name)
			end
			if #names > 0 then
				windows[id] = names
			end
		end
	end
	charDB.quiet = { on = true, windows = windows }
end

local function QuietOff()
	local quiet = charDB and charDB.quiet
	if type(quiet) == "table" and type(quiet.windows) == "table" then
		for id, names in pairs(quiet.windows) do
			local f = ChatWindow(tonumber(id) or 0)
			if f and type(names) == "table" then
				for _, name in ipairs(names) do
					if not InWindow(f, name) then
						AddTo(f, name)
					end
				end
			end
		end
	end
	if charDB then
		charDB.quiet = nil
	end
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
		set(self:GetChecked() and true or false)
		Refresh()
	end)
	refreshers[#refreshers + 1] = function()
		cb:SetChecked(get() and true or false)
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
		dd:SetupMenu(function(_, root)
			for _, opt in ipairs(options()) do
				local desc = root:CreateRadio(opt.label, function()
					return Same(get(), opt.value)
				end, function()
					set(opt.value)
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

-- Quiet!: a checkbox, ticked while the world channels are hidden
local function QuietRow(y)
	y = y + 4
	return Checkbox(y, L.QUIET, L.QUIET_DESC, IsQuiet, function(on)
		if on then
			QuietOn()
		else
			QuietOff()
		end
	end)
end

--------------------------------------------------------------------------------
-- Shortcuts: a row of icons at the top, no names (the tooltips have them):
-- SetGo!, then Blizzard's windows: Cooldown Manager, Quick Keybind Mode,
-- Click Casting. Each is an atlas of the game's (checked first), else an
-- icon. Blizzard's windows are only loaded when clicked: whether the game
-- has them is asked without loading them.
--------------------------------------------------------------------------------

local TAB = 30 -- an icon's size
local TAB_GAP = 6

local SHORTCUTS = {
	setgo = { atlas = "gamepad-radial-icon-gamemenu2", icon = "Interface\\Icons\\inv_misc_gear_01" },
	cooldowns = { atlas = "gamepad-radial-icon-clock", icon = "Interface\\Icons\\INV_Misc_PocketWatch_01" },
	quickbind = { atlas = "gamepad-radial-icon-macros-up", icon = "Interface\\Icons\\INV_Misc_QuestionMark" },
	click = { atlas = "housing-hotkey-icon-leftclick", icon = "Interface\\Icons\\INV_Gauntlets_04" },
}

local tabCount = 0

local function Shortcut(art, label, desc, onClick)
	tabCount = tabCount + 1
	local b = CreateFrame("Button", nil, frame)
	b:SetSize(TAB, TAB)
	b:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 2 + (tabCount - 1) * (TAB + TAB_GAP), -TOP)
	local tex = b:CreateTexture(nil, "ARTWORK")
	tex:SetAllPoints()
	local atlas = SetGo.Art and SetGo.Art.AtlasExists and SetGo.Art.AtlasExists(art.atlas)
	if atlas then
		tex:SetAtlas(art.atlas)
	else
		tex:SetTexture(art.icon)
		tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	end
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	TipScripts(b, label, desc)
	b:SetScript("OnClick", onClick)
	b:SetScript("OnMouseDown", function()
		tex:SetPoint("TOPLEFT", 1, -1)
		tex:SetPoint("BOTTOMRIGHT", 1, -1)
	end)
	b:SetScript("OnMouseUp", function()
		tex:SetAllPoints()
	end)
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
	Shortcut(SHORTCUTS.setgo, L.OPEN_SETGO, nil, function()
		frame:Hide()
		if SetGo.Open then
			SetGo.Open()
		end
	end)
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
	return TOP + TAB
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

	-- on top: the shortcuts in a row, then the minimap buttons (when any,
	-- MinimapButtons.lua), a thin line, and the options (body)
	frame.sectionTop = Shortcuts() + 6
	body = CreateFrame("Frame", nil, frame)
	body:SetWidth(FRAME_W)
	frame.line = frame:CreateTexture(nil, "ARTWORK")
	frame.line:SetHeight(1)
	frame.line:SetColorTexture(1, 0.82, 0, 0.3)
	-- h: the minimap buttons' height (0: none). The line and the options
	-- go under them, and the window is that much taller.
	function frame.SetSection(h)
		local lineY = frame.sectionTop + (h or 0) + 2
		frame.line:ClearAllPoints()
		frame.line:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -lineY)
		frame.line:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD - 2, -lineY)
		body:ClearAllPoints()
		body:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -(lineY + 1))
		frame:SetSize(FRAME_W, lineY + 1 + (frame.bodyHeight or 0) + 16)
	end
	local y = 6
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
	-- Blizzard's Show Silhouette when Obscured, when this client has it
	if C_CVar.GetCVar(SILHOUETTE_CVAR) ~= nil then
		y = Checkbox(y, SetGo.G("SHOW_SILHOUETTE_OPTION", L.SILHOUETTE), SetGo.G("OPTION_TOOLTIP_SHOW_SILHOUETTE", L.SILHOUETTE_DESC), function()
			return GetBool(SILHOUETTE_CVAR)
		end, function(on)
			SetBool(SILHOUETTE_CVAR, on)
		end)
	end
	y = y + 4
	y = Slider(y, SetGo.G("MASTER_VOLUME", L.MASTER), "Sound_MasterVolume", 1)
	y = Slider(y, SetGo.G("MUSIC_VOLUME", L.MUSIC), "Sound_MusicVolume", 0.4)
	y = QuietRow(y)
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
		pcall(self.RegisterEvent, self, "CVAR_UPDATE")
		Refresh(true)
	end)
	frame:SetScript("OnHide", function(self)
		CloseMenus()
		pcall(self.UnregisterEvent, self, "CVAR_UPDATE")
		Sound("IG_MAINMENU_CLOSE", 851)
	end)
	frame:Hide()
end

local function Open()
	if InCombatLockdown() then
		return
	end
	if not frame then
		Build()
	end
	Place()
	frame:Show()
end

-- the key (Bindings.xml) and the minimap button's click
function ns.ToggleQuick()
	if InCombatLockdown() then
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
events:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == ADDON then
			SetGoQuickDB = type(SetGoQuickDB) == "table" and SetGoQuickDB or {}
			SetGoQuickCharDB = type(SetGoQuickCharDB) == "table" and SetGoQuickCharDB or {}
			db, charDB = SetGoQuickDB, SetGoQuickCharDB
		end
	elseif event == "PLAYER_REGEN_DISABLED" then
		-- combat: it closes and stays closed
		if frame and frame:IsShown() then
			frame:Hide()
		end
	end
end)
