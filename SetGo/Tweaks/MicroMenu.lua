local _, ns = ...
local Try, Art = ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Game menu (the micro menu: Character, Professions...), kept per Edit Mode
-- layout:
--   default: Blizzard's, untouched
--   simple: a bar of our own instead, with Blizzard's buttons as they are,
--     without the frame and the background around them
--   mono, color: a bar of our own instead, with the gamepad menu's icons:
--     "-disabled" (grey) or "-down" (in colour), and the plain one while the
--     mouse is over it. A button with no such icon shows its own art.
-- Each of our buttons passes its click on to Blizzard's (a secure click), so
-- it is Blizzard's code that opens the windows, in combat too. Blizzard's
-- menu goes invisible (EditBoxes.lua), and keeps knowing which buttons
-- there are, which are disabled and which ask for attention.
-- Our buttons being secure, the bar changes out of combat only.
--------------------------------------------------------------------------------

local VAR = "SETGO_TWEAK_MICROMENU"
local VAR_PAD = "SETGO_TWEAK_MICROPAD" -- pixels added to Blizzard's padding
local VAR_FADE = "SETGO_TWEAK_MICROFADE"
local VAR_SIZE = "SETGO_TWEAK_MICROSIZE" -- in %; none: as Blizzard's is now
local VAR_VERT = "SETGO_TWEAK_MICROVERT"
local VAR_POS = "SETGO_TWEAK_MICROPOS"
local VAR_LAST = "SETGO_TWEAK_MICROLAST" -- the style, while it is off
local PAD_DEFAULT = 7
local DIAMOND = "UI-HUD-MicroMenu-Communities-Icon-Notification" -- Blizzard's "something new"
local EDGE = 8 -- room around the icons

-- the button's name: the icon (gamepad-radial-icon-<name>), by a word in it
local WORDS = {
	{ "guild", "guildcommunities-guildcolor" },
	{ "communit", "guildcommunities-guildcolor" },
	{ "social", "guildcommunities-guildcolor" },
	{ "legacy", "legacy" },
	{ "quest", "quests" },
	{ "profession", "professions" },
	{ "talent", "talents" },
	{ "playerspell", "talents" },
	{ "spellbook", "spellbook" },
	{ "character", "character" },
	{ "lfd", "groupfinder" },
	{ "groupfinder", "groupfinder" },
	{ "collection", "collections" },
	{ "store", "shop" },
	{ "shop", "shop" },
	{ "mainmenu", "gamemenu" },
	{ "gamemenu", "gamemenu" },
}

-- there from the start, so Hide! finds it
local bar = CreateFrame("Frame", "SetGoMicroBar", UIParent)
bar:SetSize(300, 32)
bar:SetPoint("CENTER")
bar:Hide()

local mode = "default"
local ours = {} -- Blizzard's button = ours
local shown = {} -- ours, in the bar's order

local function Mode()
	local v = ns.db and Store(VAR)[VAR]
	return (v == "mono" or v == "color" or v == "simple") and v or "default"
end

-- simple: as close together as Blizzard's
local function PadDefault()
	return Mode() == "simple" and 0 or PAD_DEFAULT
end

-- Blizzard's buttons in use, in order
local function Buttons()
	local list = {}
	local menu = _G.MicroMenu
	for _, b in ipairs(menu and { menu:GetChildren() } or {}) do
		if b.IsObjectType and b:IsObjectType("Button") and b:IsShown() then
			list[#list + 1] = b
		end
	end
	local at = {}
	for i, b in ipairs(list) do
		at[b] = tonumber(b.layoutIndex) or b:GetLeft() or i
	end
	table.sort(list, function(a, b)
		return at[a] < at[b]
	end)
	return list
end

local function NameOf(b)
	local name = (b:GetName() or ""):lower()
	for _, w in ipairs(WORDS) do
		if name:find(w[1], 1, true) then
			return w[2]
		end
	end
end

-- the atlas for a state ("disabled", "down", nil: the plain one), or another
-- of the same icon if that one is missing
local function IconOf(b, state)
	local name = NameOf(b)
	if not name then
		return
	end
	local base = "gamepad-radial-icon-" .. name
	for _, atlas in ipairs({ state and (base .. "-" .. state) or base, base, base .. "-down", base .. "-disabled" }) do
		if Art.AtlasExists(atlas) then
			return atlas
		end
	end
end

-- Blizzard's button, piece by piece (MainMenuBarMicroButtons.xml)
local function PaintSimple(o)
	local b, tex = o.real, o.icon
	local enabled = b:IsEnabled()
	local over = o.over and enabled
	-- its window is open
	local pushed = enabled and b.PushedBackground and b.PushedBackground:IsShown() or false
	local w, h = o.w or 32, o.h or 40
	local bg = "UI-HUD-MicroMenu-ButtonBG-" .. (pushed and "Down" or "Up")
	local hasBg = Art.AtlasExists(bg)
	if hasBg then
		o.bg:SetAtlas(bg, true)
	end
	o.bg:SetShown(hasBg)
	local art
	if not enabled then
		art = b:GetDisabledTexture()
	elseif pushed then
		art = b:GetPushedTexture()
	elseif over then
		art = b:GetHighlightTexture()
	end
	art = art or b:GetNormalTexture()
	local atlas = art and art:GetAtlas()
	if atlas then
		tex:SetTexCoord(0, 1, 0, 1)
		tex:SetAtlas(atlas)
	elseif art then
		tex:SetTexture(art:GetTexture())
		tex:SetTexCoord(art:GetTexCoord())
	end
	tex:SetDesaturated(false)
	tex:SetSize(w, h)
	-- the guild's color
	if art then
		tex:SetVertexColor(art:GetVertexColor())
	end
	tex:SetShown(art ~= nil)
	local y = pushed and 1 or 2
	if o.portrait then
		SetPortraitTexture(o.portrait, "player")
		o.portrait:SetTexCoord(0.2, 0.8, 0.0666, 0.9)
		o.portrait:SetDesaturated(not enabled)
		o.portrait:Show()
		o.shadow:Show()
	end
	if o.emblem then
		local on = b.Emblem:IsShown() and SetSmallGuildTabardTextures ~= nil
		if on then
			SetSmallGuildTabardTextures("player", o.emblem)
			o.emblem:SetPoint("CENTER", pushed and 1 or 0, y)
		end
		o.emblem:SetShown(on)
	end
	if o.latency then
		o.latency:SetVertexColor(b.MainMenuBarPerformanceBar:GetVertexColor())
		o.latency:Show()
	end
	local alpha = (not enabled or (not over and On(VAR_FADE))) and 0.5 or 1
	for _, piece in ipairs(o.pieces) do
		piece:SetAlpha(alpha)
	end
	tex:SetAlpha(alpha)
end

local function Paint(o)
	if mode == "simple" then
		PaintSimple(o)
		return
	end
	for _, piece in ipairs(o.pieces) do
		piece:Hide()
	end
	local b, tex = o.real, o.icon
	tex:SetVertexColor(1, 1, 1)
	tex:Show()
	local enabled = b:IsEnabled()
	local over = o.over and enabled
	local state -- nil: the plain one, while the mouse is over it
	if not over then
		state = (mode == "mono" or not enabled) and "disabled" or "down"
	end
	local atlas = IconOf(b, state)
	local box = o.box or 32
	local w, h = 1, 1
	if atlas then
		tex:SetTexCoord(0, 1, 0, 1)
		tex:SetAtlas(atlas)
		tex:SetDesaturated(false)
	else
		-- no icon for it: Blizzard's own art
		local art = b:GetNormalTexture()
		atlas = art and art:GetAtlas()
		if atlas then
			tex:SetAtlas(atlas)
		elseif art then
			tex:SetTexture(art:GetTexture())
			tex:SetTexCoord(art:GetTexCoord())
			w, h = b:GetSize()
		end
		tex:SetDesaturated(not over and (mode == "mono" or not enabled))
	end
	-- fits in the button, with the art's own proportions
	local info = atlas and C_Texture.GetAtlasInfo(atlas)
	if info then
		w, h = info.width, info.height
	end
	if not (w and h and w > 0 and h > 0) then
		w, h = 1, 1
	end
	local k = box / math.max(w, h)
	tex:SetSize(w * k, h * k)
	-- 0.5: as Blizzard's disabled buttons (the Esc menu open); also, with the
	-- fade on, while the mouse is elsewhere
	local dim = not enabled or (not over and On(VAR_FADE))
	tex:SetAlpha(dim and 0.5 or 1)
end

-- Blizzard's button asking for attention (talents to spend...)
local function Alert(o)
	local b = o.real
	local on = o.pulse or (b.NotificationOverlay and b.NotificationOverlay:IsShown()) or false
	if on == o.alerting then
		return
	end
	o.alerting = on
	o.mark:SetShown(on)
end

-- Blizzard's tooltip text on our button. (Running Blizzard's own code for
-- it from here would taint it, and it would show over the hidden button.)
local function Tooltip(o)
	local b = o.real
	GameTooltip:SetOwner(o, "ANCHOR_RIGHT")
	local text = type(b.tooltipText) == "string" and b.tooltipText or (b:GetName() or ""):gsub("MicroButton$", "")
	GameTooltip:SetText(text, 1, 1, 1)
	if not b:IsEnabled() then
		local why = b.disabledTooltip
		if type(why) == "function" then
			why = Try(why, b)
		end
		if type(why) == "string" then
			GameTooltip:AddLine(why, 1, 0.1, 0.1, true)
		elseif tonumber(b.minLevel) and FEATURE_BECOMES_AVAILABLE_AT_LEVEL then
			GameTooltip:AddLine(FEATURE_BECOMES_AVAILABLE_AT_LEVEL:format(b.minLevel), 1, 0.1, 0.1, true)
		end
	elseif type(b.newbieText) == "string" and b.newbieText ~= "" then
		GameTooltip:AddLine(b.newbieText, nil, nil, nil, true)
	end
	if NameOf(b) == "gamemenu" and GetNetStats then
		local _, _, home, world = GetNetStats()
		if home and world and MAINMENUBAR_LATENCY_LABEL then
			local ok, line = pcall(string.format, MAINMENUBAR_LATENCY_LABEL, home, world)
			if ok then
				GameTooltip:AddLine(line, 1, 1, 1)
			end
		end
		if MAINMENUBAR_FPS_LABEL then
			local ok, line = pcall(string.format, MAINMENUBAR_FPS_LABEL, GetFramerate())
			if ok then
				GameTooltip:AddLine(line, 1, 1, 1)
			end
		end
	end
	GameTooltip:Show()
end

local Queue

local function Make(b)
	local o = CreateFrame("Button", nil, bar, "SecureActionButtonTemplate")
	o.real = b
	o:RegisterForClicks("AnyUp")
	-- on the release, whatever the game's "cast on key down" says
	o:SetAttribute("useOnKeyDown", false)
	o:SetAttribute("type", "click")
	o:SetAttribute("clickbutton", b)
	-- a client whose Character button answers to the press, not the click
	if not b:GetScript("OnClick") and NameOf(b) == "character" and ToggleCharacter then
		o:SetScript("PostClick", function()
			if not InCombatLockdown() then
				ToggleCharacter("PaperDollFrame")
			end
		end)
	end
	o.icon = o:CreateTexture(nil, "ARTWORK")
	o.icon:SetPoint("CENTER")
	-- Blizzard's blue diamond
	o.mark = o:CreateTexture(nil, "OVERLAY", nil, 7)
	if Art.AtlasExists(DIAMOND) then
		o.mark:SetAtlas(DIAMOND)
	else
		o.mark:SetTexture("Interface\\Buttons\\UI-GuildButton-PublicNote-Up")
	end
	o.mark:SetSize(21, 21)
	o.mark:Hide()
	-- the rest of Blizzard's button, for the simple style
	o.bg = o:CreateTexture(nil, "BACKGROUND")
	o.bg:SetPoint("CENTER")
	o.pieces = { o.bg }
	local function Piece(layer)
		local piece = o:CreateTexture(nil, layer)
		piece:Hide()
		o.pieces[#o.pieces + 1] = piece
		return piece
	end
	if b.Portrait then
		o.shadow = Piece("BORDER")
		o.shadow:SetPoint("CENTER")
		if Art.AtlasExists("UI-HUD-MicroMenu-Portrait-Shadow") then
			o.shadow:SetAtlas("UI-HUD-MicroMenu-Portrait-Shadow", true)
		end
		o.portrait = Piece("ARTWORK")
		o.portrait:SetPoint("CENTER")
		o.portrait:SetSize(18, 26)
		if Art.AtlasExists("UI-HUD-MicroMenu-Portrait-Mask") then
			local mask = o:CreateMaskTexture()
			mask:SetAtlas("UI-HUD-MicroMenu-Portrait-Mask")
			mask:SetSize(35, 65)
			mask:SetPoint("CENTER")
			o.portrait:AddMaskTexture(mask)
		end
	end
	if b.Emblem then
		o.emblem = Piece("OVERLAY")
		o.emblem:SetSize(12, 14)
		o.emblem:SetPoint("CENTER", 0, 2)
	end
	-- the latency, on the game menu's
	local latency = b.MainMenuBarPerformanceBar
	if latency then
		o.latency = Piece("OVERLAY")
		o.latency:SetTexture("Interface\\MainMenuBar\\UI-MainMenuBar-PerformanceBar")
		o.latency:SetSize(19, 39)
		hooksecurefunc(latency, "SetVertexColor", function(_, red, green, blue)
			o.latency:SetVertexColor(red, green, blue)
		end)
	end
	o:SetScript("OnEnter", function(self)
		self.over = true
		Paint(self)
		Tooltip(self)
	end)
	o:SetScript("OnLeave", function(self)
		self.over = nil
		Paint(self)
		GameTooltip_Hide()
	end)
	o:SetScript("OnHide", function(self)
		self.over = nil
	end)
	local function Changed()
		if mode ~= "default" then
			Paint(o)
		end
	end
	hooksecurefunc(b, "Enable", Changed)
	hooksecurefunc(b, "Disable", Changed)
	if b.SetEnabled then
		hooksecurefunc(b, "SetEnabled", Changed)
	end
	b:HookScript("OnShow", function()
		Queue()
	end)
	b:HookScript("OnHide", function()
		Queue()
	end)
	if b.NotificationOverlay and b.NotificationOverlay.HookScript then
		local function Look()
			Alert(o)
		end
		b.NotificationOverlay:HookScript("OnShow", Look)
		b.NotificationOverlay:HookScript("OnHide", Look)
	end
	ours[b] = o
	return o
end

local function SizeNow()
	local v = ns.db and tonumber(Store(VAR_SIZE)[VAR_SIZE])
	if not v then
		local menu = _G.MicroMenu
		v = menu and ns.ScaleOf(menu) * 100 or 100
	end
	return math.max(50, math.min(200, math.floor(v + 0.5)))
end

local function Layout()
	local menu = _G.MicroMenu
	local list = Buttons()
	for _, o in pairs(ours) do
		o:Hide()
	end
	wipe(shown)
	local first = list[1]
	if not first then
		return
	end
	local w, h = first:GetSize()
	local simple = mode == "simple"
	local box = math.min(w, h)
	local tall = simple and h or box
	local gap = tonumber(menu.childXPadding) or 0
	local vertical = On(VAR_VERT)
	-- from one button to the next, never less than half an icon
	local step = math.max(box / 2, (vertical and tall or w) + gap + Value(VAR_PAD, PadDefault()))
	for i, b in ipairs(list) do
		local o = ours[b] or Make(b)
		shown[i] = o
		o.box, o.w, o.h = box, w, h
		o.mark:ClearAllPoints()
		o.mark:SetPoint("TOP", o, "CENTER", 0, tall / 2 + 6)
		if o.latency then
			o.latency:ClearAllPoints()
			o.latency:SetPoint("BOTTOM", o, "CENTER", 0, -h / 2 - 2)
		end
		o:ClearAllPoints()
		if vertical then
			o:SetSize(box, step)
			o:SetPoint("TOP", bar, "TOP", 0, -EDGE - (i - 1) * step)
		else
			o:SetSize(step, tall)
			o:SetPoint("LEFT", bar, "LEFT", EDGE + (i - 1) * step, 0)
		end
		o:Show()
		Paint(o)
		Alert(o)
	end
	if vertical then
		bar:SetSize(box + EDGE * 2, #list * step + EDGE * 2)
	else
		bar:SetSize(#list * step + EDGE * 2, tall + EDGE * 2)
	end
end

-- Blizzard's menu: out of sight, or back
local function HideBlizzard(on)
	local menu = _G.MicroMenu
	if not menu then
		return
	end
	-- the menu, not its container: the group finder's eye is in there
	ns.Ghost(menu, on)
	for _, b in ipairs({ menu:GetChildren() }) do
		ns.NoMouse(b, on)
	end
	local c = _G.MicroMenuContainer
	local sel = c and c.Selection or menu.Selection
	ns.Ghost(sel, on)
	ns.NoMouse(sel, on)
end

local hooked = false
local function Hook()
	if hooked then
		return
	end
	hooked = true
	if type(_G.UpdateMicroButtons) == "function" then
		hooksecurefunc("UpdateMicroButtons", function()
			Queue()
		end)
	end
	local function Pulse(on)
		return function(b)
			local o = b and ours[b]
			if o then
				o.pulse = on
				Alert(o)
			end
		end
	end
	if type(_G.MicroButtonPulse) == "function" then
		hooksecurefunc("MicroButtonPulse", Pulse(true))
	end
	if type(_G.MicroButtonPulseStop) == "function" then
		hooksecurefunc("MicroButtonPulseStop", Pulse(nil))
	end
	-- the simple style's portrait and guild emblem
	local looks = CreateFrame("Frame")
	looks:RegisterUnitEvent("UNIT_PORTRAIT_UPDATE", "player")
	for _, event in ipairs({ "PORTRAITS_UPDATED", "PLAYER_ENTERING_WORLD", "PLAYER_GUILD_UPDATE" }) do
		Try(looks.RegisterEvent, looks, event)
	end
	looks:SetScript("OnEvent", function()
		if mode == "simple" then
			Queue()
		end
	end)
end

local function Apply()
	if not ns.db then
		return
	end
	if InCombatLockdown() then
		TW.pendingCombat = true
		return
	end
	mode = _G.MicroMenu and Mode() or "default"
	if mode == "default" then
		bar:Hide()
		HideBlizzard(false)
		return
	end
	Hook()
	bar:SetScale(SizeNow() / 100)
	Layout()
	HideBlizzard(true)
	ns.PlaceBox(bar)
	bar:Show()
end
ns.ApplyMicroMenu = Apply

-- Blizzard redid its buttons: ours again only if they are not the same ones
-- (that needs combat over), else only their looks
local queued = false
function Queue()
	if queued or mode == "default" then
		return
	end
	queued = true
	C_Timer.After(0, function()
		queued = false
		if mode == "default" then
			return
		end
		local list = Buttons()
		local same = #list == #shown
		for i, b in ipairs(list) do
			same = same and ours[b] ~= nil and ours[b] == shown[i]
		end
		if same then
			for _, o in ipairs(shown) do
				Paint(o)
				Alert(o)
			end
		else
			Try(Apply)
		end
	end)
end

-- the page's
TW.MicroMode = Mode
function TW.SetMicroMode(value)
	local s = Store(VAR, true)
	if value == "mono" or value == "color" or value == "simple" then
		s[VAR] = value
	else
		s[VAR_LAST] = Mode() ~= "default" and Mode() or s[VAR_LAST]
		s[VAR] = nil
	end
	Try(Apply)
end
-- on: the style it had
function TW.MicroOn(on)
	TW.SetMicroMode(on and (Store(VAR_LAST)[VAR_LAST] or "mono") or "default")
end

--------------------------------------------------------------------------------
-- Edit Mode
--------------------------------------------------------------------------------

local function Done()
	Try(Apply)
	if ns.Refresh then
		Try(ns.Refresh)
	end
end

local settings = {}
local LEM = ns.LibEditMode
local Type = LEM and LEM.SettingType
if Type then
	settings = {
		{
			kind = Type.Dropdown, name = T.MICRO_STYLE, default = "mono",
			values = { { text = T.MICRO_SIMPLE, value = "simple" }, { text = T.MICRO_MONO, value = "mono" }, { text = T.MICRO_COLOR, value = "color" } },
			get = Mode,
			set = function(_, value)
				TW.SetMicroMode(value)
				Done()
			end,
		},
		{
			kind = Type.Slider, name = T.SIZE, default = 100, minValue = 50, maxValue = 200, valueStep = 5,
			formatter = function(v)
				return ("%d%%"):format(v)
			end,
			get = SizeNow,
			set = function(_, value)
				-- opening the window reads the size back: not a choice
				if math.abs(value - SizeNow()) >= 1 then
					Store(VAR_SIZE, true)[VAR_SIZE] = math.floor(value + 0.5)
					Done()
				end
			end,
		},
		{
			kind = Type.Slider, name = T.MICRO_PAD, desc = T.MICRO_PAD_DESC, default = PAD_DEFAULT, minValue = 0, maxValue = 20, valueStep = 1,
			get = function()
				return Value(VAR_PAD, PadDefault())
			end,
			set = function(_, value)
				KeepValue(VAR_PAD, math.floor(value + 0.5), PadDefault())
				Done()
			end,
		},
		{
			kind = Type.Checkbox, name = T.VERTICAL, default = false,
			get = function()
				return On(VAR_VERT)
			end,
			set = function(_, on)
				Keep(VAR_VERT, on)
				Done()
			end,
		},
		{
			kind = Type.Checkbox, name = T.MICRO_FADE, desc = T.MICRO_FADE_DESC, default = false,
			get = function()
				return On(VAR_FADE)
			end,
			set = function(_, on)
				Keep(VAR_FADE, on)
				Done()
			end,
		},
	}
end

ns.AddBox(bar, {
	var = VAR_POS, name = T.MICRO, settings = settings,
	start = function()
		local menu = _G.MicroMenu
		if menu then
			local s = bar:GetScale()
			return ns.StartOver(menu, bar:GetWidth() * s, bar:GetHeight() * s)
		end
	end,
})
