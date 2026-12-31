local _, ns = ...

--------------------------------------------------------------------------------
-- The Edit Mode menu: SetGo!'s round
-- minimap button, on the HUD Edit Mode window, at the right,
-- in line with the layout dropdown.
--   It opens with Edit Mode.
--   Click        opens and closes a narrow window where the game's own open
--                on the left: the modules, then the UI Tweaks. One of them
--                widens it to the right with its options; again, or the
--                arrow, closes them
--   Dragging     anything on the screen hides that window until the mouse is
--                let go. Combat hides it too, until it ends.
-- One of the game's windows on the left, or SetGo!'s own, closes it; and it
-- closes them.
-- Each section's page has the same options as SetGo!'s own page for it, drawn
-- by the same code (ns.ui.RenderItems): a change here is the same change,
-- kept for the Edit Mode layout in use (SetGo\LayoutOptions.lua).
-- The window also opens on its own, without Edit Mode (ns.OpenModules, from
-- the minimap button's menu): no Overlay, and Escape closes it.
-- "Overlay": how see-through the boxes over each window are (kept in
-- SetGoDB.editOverlay).
--------------------------------------------------------------------------------

local Try = ns.Try
local PT = GetLocale() == "ptBR"
local function Tr(en, pt)
	return PT and pt or en
end

local PAD, TOP = 16, 32 -- the sides, and the title bar with some room under it
local PAGE_W, PAGE_H = 340, 520 -- a section's options: their width, the most height
local HEAD, BAR = TOP + 36, 24 -- above them, and the scroll bar's room
local WIDTH = PAGE_W + PAD * 2 + BAR -- of every page, beside the list
local LIST_W = 236 -- the list, all there is while no page is open
local CARD_H, GAP = 52, 4 -- as the profile cards (UI.lua)
local LEFT, UPPER = 16, 116 -- where the game's windows open: from the left, from the top
local WIDEN = 0.15 -- seconds, to open or close a page
local CALM = 0.4 -- seconds out of combat, before it comes back
local DRAG = 6 -- pixels the mouse moves before it counts as dragging


-- key: the module's, in SetGo!
local SECTIONS = {
	{ header = Tr("Modules", "Módulos"), title = "Fetch!", key = "fetch", addon = "SetGo_Fetch" },
	{ title = "Hide!", key = "hide", addon = "SetGo_Hide" },
	{ title = "Speak!", key = "chat", addon = "SetGo_Speak" },
	{ title = "BlessYou!", key = "bless", addon = "SetGo_BlessYou" },
	{ title = "Switch!", key = "switch", addon = "SetGo_Switch" },
	{ header = Tr("Interface", "Interface"), title = "UI Tweaks", icon = "Interface\\Icons\\INV_Misc_Wrench_01" },
}

local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"
local root, button, menu, home, page
local pane -- the pages' side: as wide as what is open of it, and cuts the rest
local wide, cards = 0, {} -- how open that side is (0 to 1); the list's buttons
local open = false
local alone = false -- open without Edit Mode
local tucked = false -- open, but out of sight for now (dragging, combat)
local fighting, calm = false, 0 -- in combat, or just out of it; for how long out

local function Icon(s)
	if s.icon then
		return s.icon
	end
	local get = C_AddOns and C_AddOns.GetAddOnMetadata
	return get and Try(get, s.addon, "IconTexture") or QUESTION
end

local function Soft(k)
	return k * k * (3 - 2 * k)
end

-- The button: at the right of Edit Mode's window, level with its layout
-- dropdown. Measured, as one point can't take each side from another frame.
local function PlaceButton()
	local m = _G.EditModeManagerFrame
	local dd = m.LayoutDropdown or m.LayoutDropDown
	if dd and dd.Dropdown and dd.Dropdown.GetCenter then
		dd = dd.Dropdown -- without its label
	end
	local y = -52
	local top = m:GetTop()
	local _, mid
	if dd and dd.GetCenter then
		_, mid = dd:GetCenter()
	end
	if top and mid then
		y = (mid * dd:GetEffectiveScale() - top * m:GetEffectiveScale()) / button:GetEffectiveScale()
	end
	button:ClearAllPoints()
	button:SetPoint("RIGHT", m, "TOPRIGHT", -18, y)
end

local function Text(parent, font, text)
	local fs = parent:CreateFontString(nil, "ARTWORK", font)
	fs:SetJustifyH("LEFT")
	fs:SetText(text)
	return fs
end

-- the section's options, as SetGo! has them
local function ItemsOf(s)
	if not s.key then
		return ns.TweaksItems and ns.TweaksItems() or {}
	end
	for _, def in ipairs(ns.modules or {}) do
		if def.key == s.key then
			local list = {}
			for _, item in ipairs(def.items()) do
				if not item.profileOnly then
					list[#list + 1] = item
				end
			end
			return list
		end
	end
	return {}
end

-- Its page, made the first time it's opened: a scroll frame, as long as the
-- options up to PAGE_H
local function BuildSection(s)
	local template = C_XMLUtil and C_XMLUtil.GetTemplateInfo and C_XMLUtil.GetTemplateInfo("ScrollFrameTemplate")
		and "ScrollFrameTemplate" or "UIPanelScrollFrameTemplate"
	local scroll = CreateFrame("ScrollFrame", nil, pane, template)
	scroll:SetPoint("TOPLEFT", PAD, -HEAD)
	scroll:SetPoint("BOTTOMLEFT", PAD, PAD)
	scroll:SetWidth(PAGE_W)
	if scroll.ScrollBar and scroll.ScrollBar.SetHideIfUnscrollable then
		scroll.ScrollBar:SetHideIfUnscrollable(true)
	end
	local body = CreateFrame("Frame", nil, scroll)
	body:SetWidth(PAGE_W)
	body.refreshers = {}
	scroll:SetScrollChild(body)
	local y = 4
	if s.key and not ns.ModuleOn(s.key) then
		local W = ns.Widgets
		local off, h = W.Text(body, W.FONT_BODY, PAGE_W, Tr("This module is off in this profile: what you change is kept, and shows once it's on.",
			"Este módulo está desligado neste perfil: o que mudares fica guardado e aparece quando o ligares."))
		off:SetPoint("TOPLEFT", 0, -y)
		y = y + (h or 14) + 12
	end
	y = ns.ui.RenderItems(body, ItemsOf(s), y, PAGE_W)
	body:SetHeight(y + 10)
	s.frame, s.body = scroll, body
end

local current -- the section open

-- every control shows its value again, and the window follows the length
local function RefreshPage()
	local s = current
	if not (s and s.body and menu:IsShown()) then
		return
	end
	for _, refresh in ipairs(s.body.refreshers) do
		refresh()
	end
	page.reload:SetShown(ns.ReloadPending() and true or false)
	menu:SetHeight(math.max(home.height, math.min(s.body:GetHeight() + HEAD + PAD, PAGE_H + HEAD + PAD, UIParent:GetHeight() - UPPER - PAD)))
end

-- the page's side, as open as wide says; nothing left in it once closed
local function SetWide(to)
	wide = to
	menu:SetWidth(LIST_W + WIDTH * Soft(wide))
	pane:SetShown(wide > 0)
	if wide == 0 and not current then
		menu:SetHeight(home.height)
		for _, s in ipairs(SECTIONS) do
			if s.frame then
				s.frame:Hide()
			end
		end
	end
end

-- one section's page beside the list, or none (atOnce: already closed)
local function Go(section, atOnce)
	if section and not section.frame then
		BuildSection(section)
	end
	current = section
	for _, b in ipairs(cards) do
		b.Lit()
	end
	if section then
		for _, s in ipairs(SECTIONS) do
			if s.frame then
				s.frame:SetShown(s == section)
			end
		end
		page.title:SetText(section.title)
		page.icon:SetTexture(Icon(section))
		RefreshPage()
	elseif atOnce then
		SetWide(0)
	end
end

-- opens or closes that side, a bit each frame
local function Widen(dt)
	local goal = current and 1 or 0
	if wide ~= goal then
		SetWide(current and math.min(1, wide + dt / WIDEN) or math.max(0, wide - dt / WIDEN))
	end
end

-- after any change, once per frame (the options answer to one another)
local queued = false
local function QueueRefresh()
	if queued or not (current and menu and menu:IsShown()) then
		return
	end
	queued = true
	C_Timer.After(0, function()
		queued = false
		RefreshPage()
	end)
end

local ApplyOverlay -- below

-- out of sight for a while, or back
local function Tuck(on)
	if tucked == on then
		return
	end
	tucked = on
	menu:SetShown(open and not on)
	if not on then
		RefreshPage()
	end
end

-- the list, under the Overlay slider, which is Edit Mode's only
local function Arrange()
	home.overlay:SetShown(not alone)
	home.list:ClearAllPoints()
	home.list:SetPoint("TOPLEFT", 0, alone and 0 or -home.overlayHeight)
	home.list:SetPoint("BOTTOMRIGHT")
	home.height = home.listHeight + (alone and 0 or home.overlayHeight)
end

local Alone -- below

local function Toggle(on)
	if alone and not on then
		Alone(false)
		menu:Hide()
		return
	end
	open, tucked = on, false
	Arrange()
	menu:SetShown(on)
	if on then
		Go(nil, true)
	else
		-- the options of a SetGo! window go with its box
		EventRegistry:TriggerEvent("EditModeExternal.hideDialog")
	end
	ApplyOverlay()
end

-- step, unit, onChange: only for the ones that work
local function Slider(parent, y, label, min, max, value, step, unit, onChange)
	local fs = Text(parent, "GameFontHighlight", label)
	fs:SetPoint("TOPLEFT", PAD, -(y + 6))
	local s = CreateFrame("Frame", nil, parent, "MinimalSliderWithSteppersTemplate")
	s:SetPoint("TOPLEFT", PAD, -(y + 22))
	s:SetSize(LIST_W - PAD * 2 - 42, 20)
	local side = MinimalSliderWithSteppersMixin.Label and MinimalSliderWithSteppersMixin.Label.Right
	s:Init(value, min, max, (max - min) / (step or 1), side and { [side] = function(v)
		return math.floor(v + 0.5) .. (unit or "")
	end })
	if onChange then
		s:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, v)
			onChange(math.floor(v + 0.5))
		end, s)
	end
	return y + 48
end

-- The boxes Edit Mode draws over each window, Blizzard's, Fetch!'s and BlessYou!'s
-- (LibEditMode). Only their opacity: they can still be clicked and dragged.
local function Overlay()
	return math.max(10, math.min(100, ns.db and tonumber(ns.db.editOverlay) or 100))
end

function ApplyOverlay()
	local alpha = Overlay() / 100
	local m = _G.EditModeManagerFrame
	for _, f in ipairs(m and m.registeredSystemFrames or {}) do
		if f.Selection then
			Try(f.Selection.SetAlpha, f.Selection, alpha)
		end
	end
	for _, sel in pairs(LibStub and LibStub("LibEditMode", true) and LibStub("LibEditMode", true).frameSelections or {}) do
		Try(sel.SetAlpha, sel, alpha)
	end
	-- SetGo!, Fetch! and BlessYou! have their own copy of it. Their boxes
	-- only show, and take the mouse, while this window is open
	for _, lib in pairs({ fetch = SetGoFetchNS and SetGoFetchNS.LibEditMode, bless = SetGoBlessNS and SetGoBlessNS.LibEditMode,
		core = ns.LibEditMode }) do
		for _, sel in pairs(lib.frameSelections or {}) do
			Try(sel.SetAlpha, sel, open and alpha or 0)
			Try(sel.EnableMouse, sel, open)
		end
	end
	-- the stand-ins too (an example toast, BlessYou!'s boxes): gone while it
	-- is closed. The bars in use stay in sight.
	local stand = { _G.SetGoToasts }
	for _, f in pairs(SetGoBlessNS and SetGoBlessNS.movers or {}) do
		stand[#stand + 1] = f
	end
	for _, f in ipairs(stand) do
		Try(f.SetAlpha, f, open and 1 or 0)
	end
end

-- A section's button, drawn as a profile's card in SetGo!'s window: the
-- character select's card, its hover, a round icon and the name; a module
-- says under it if it's on
local function Card(parent, s)
	local art, W = ns.Art, ns.Widgets
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(LIST_W - (PAD - 6) * 2, CARD_H)
	local function Ground(sub, atlas, r, g, bl, a)
		local t = b:CreateTexture(nil, "BACKGROUND", nil, sub)
		t:SetAllPoints()
		if art.AtlasExists(atlas) then
			t:SetAtlas(atlas)
		else
			t:SetColorTexture(r, g, bl, a)
		end
		return t
	end
	Ground(0, "glues-characterselect-card-singles", 0.1, 0.08, 0.06, 0.9)
	local hover = Ground(1, "glues-characterselect-card-singles-hover", 1, 1, 1, 0.08)
	hover:Hide()
	-- stays on the one open
	function b.Lit()
		hover:SetShown(current == s or b:IsMouseOver())
	end
	cards[#cards + 1] = b
	local icon
	if ns.RoundIcon then
		icon = ns.RoundIcon(b, 28)
	else
		icon = b:CreateTexture(nil, "ARTWORK")
		icon:SetSize(28, 28)
	end
	icon:SetPoint("LEFT", 16, 0)
	icon:SetTexture(Icon(s))
	local name = W.Text(b, W.FONT_BODY, LIST_W - 116, s.title)
	name:ClearAllPoints()
	if s.key then
		-- on or off in the profile in use, with the box at the right: saving in Edit Mode reloads
		-- (LayoutOptions.lua), and only then the module follows
		local loaded = ns.ModuleOn(s.key)
		name:SetPoint("BOTTOMLEFT", icon, "RIGHT", 12, 1)
		local state = W.Text(b, W.FONT_SMALL, LIST_W - 116, "")
		state:ClearAllPoints()
		state:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -2)
		local box = CreateFrame("CheckButton", nil, b, "UICheckButtonTemplate")
		box:SetSize(26, 26)
		box:SetPoint("RIGHT", -14, 0)
		local function Look()
			local on = ns.ModuleOn(s.key)
			box:SetChecked(on)
			-- changed: the box says to what, this says when
			state:SetText(on ~= loaded and (alone and Tr("After a reload", "Ao recarregar") or Tr("Reloads on Save", "Recarrega ao gravar"))
				or on and Tr("On", "Ligado") or Tr("Off", "Desligado"))
			if on then
				state:SetTextColor(0.4, 0.85, 0.4)
			else
				state:SetTextColor(0.6, 0.6, 0.6)
			end
		end
		box:SetScript("OnClick", function(self)
			ns.Sound("IG_MAINMENU_OPTION_CHECKBOX_ON", 856)
			ns.SetModuleInProfile(s.key, self:GetChecked() and true or false)
			Look()
			ns.ReloadLater(ns.L.POPUP_RELOAD_MODULES)
		end)
		W.TipScripts(box, s.title, Tr("On or off in the profile in use only.", "Ligado ou desligado só no perfil em uso."))
		b:SetScript("OnShow", Look)
		Look()
	else
		name:SetPoint("LEFT", icon, "RIGHT", 12, 0)
	end
	b:SetScript("OnEnter", function()
		hover:Show()
	end)
	b:SetScript("OnLeave", b.Lit)
	b:SetScript("OnClick", function()
		Go(current ~= s and s or nil)
	end)
	return b
end

local function BuildHome()
	home = CreateFrame("Frame", nil, menu)
	home:SetPoint("TOPLEFT")
	home:SetPoint("BOTTOMLEFT")
	home:SetWidth(LIST_W)
	-- first of all: how see-through the boxes over the windows are
	local overlay = CreateFrame("Frame", nil, home)
	overlay:SetAllPoints()
	home.overlay = overlay
	home.overlayHeight = Slider(overlay, TOP, "Overlay", 10, 100, Overlay(), 5, "%", function(v)
		ns.db.editOverlay = v
		ApplyOverlay()
	end) - TOP
	local list = CreateFrame("Frame", nil, home)
	home.list = list
	local y = TOP
	-- a module off for the account is not listed: it is switched on again in
	-- SetGo!'s settings (the game's Options, under AddOns)
	local header
	for _, s in ipairs(SECTIONS) do
		header = s.header or header
		if not s.key or ns.AddonInstalled(s.addon) and ns.ModuleAccountOn(s.key) then
			if header then
				local head = Text(list, "GameFontNormalSmall", header)
				head:SetPoint("TOPLEFT", PAD, -(y + 6))
				y = y + 24
				header = nil
			end
			local b = Card(list, s)
			b:SetPoint("TOPLEFT", PAD - 6, -y)
			y = y + CARD_H + GAP
		end
	end
	home.listHeight = y + PAD
	Arrange()
end

local function BuildPageHead()
	pane = CreateFrame("Frame", nil, menu)
	pane:SetPoint("TOPLEFT", LIST_W, 0)
	pane:SetPoint("BOTTOMRIGHT")
	pane:SetClipsChildren(true)
	pane:Hide()
	local line = pane:CreateTexture(nil, "ARTWORK")
	line:SetPoint("TOPLEFT", 0, -(TOP - 2))
	line:SetPoint("BOTTOMLEFT", 0, PAD - 4)
	line:SetWidth(1)
	line:SetColorTexture(1, 0.82, 0, 0.3)
	page = CreateFrame("Frame", nil, pane)
	page:SetPoint("TOPLEFT")
	page:SetPoint("BOTTOMLEFT")
	page:SetWidth(WIDTH)
	local back = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
	back:SetSize(28, 24)
	back:SetPoint("TOPLEFT", PAD - 4, -TOP)
	local art = ns.Art
	if art and art.AtlasExists and art.AtlasExists("common-icon-backarrow") then
		local tex = back:CreateTexture(nil, "OVERLAY")
		tex:SetSize(13, 13)
		tex:SetPoint("CENTER")
		tex:SetAtlas("common-icon-backarrow")
	else
		back:SetText("<")
	end
	back:SetScript("OnClick", function()
		Go(nil)
	end)
	page.icon = page:CreateTexture(nil, "ARTWORK")
	page.icon:SetSize(24, 24)
	page.icon:SetPoint("LEFT", back, "RIGHT", 8, 0)
	page.title = Text(page, "GameFontNormalLarge", "")
	page.title:SetPoint("LEFT", page.icon, "RIGHT", 8, 0)
	-- a change waiting for a reload, which saving in Edit Mode does
	page.reload = Text(page, "GameFontNormalSmall", Tr("Reloads on Save", "Recarrega ao gravar"))
	page.reload:SetPoint("RIGHT", page, "TOPRIGHT", -PAD, -(TOP + 12))
	page.reload:Hide()
end

-- Dragging is told by the mouse alone (left button held and moved), so no
-- code of Edit Mode's is touched. Not when it started on this menu, nor on
-- the settings window of what is selected (its sliders), Blizzard's or ours.
local held, startX, startY
local dragging = false
local function Drag()
	if not IsMouseButtonDown("LeftButton") then
		held, dragging = nil, false
		return
	end
	local x, y = GetCursorPosition()
	if held == nil then
		local m = Menu and Menu.GetManager and Try(Menu.GetManager)
		local list = m and m.GetOpenMenu and Try(m.GetOpenMenu, m)
		local ours = button:IsMouseOver() or (menu:IsShown() and menu:IsMouseOver()) or list
		local settings = { _G.EditModeSystemSettingsDialog }
		for _, lib in pairs({ fetch = SetGoFetchNS and SetGoFetchNS.LibEditMode, bless = SetGoBlessNS and SetGoBlessNS.LibEditMode,
			core = ns.LibEditMode }) do
			settings[#settings + 1] = lib.internal and lib.internal.dialog
		end
		for _, f in ipairs(settings) do
			ours = ours or (f:IsShown() and f:IsMouseOver())
		end
		held = ours and "ours" or "free"
		startX, startY = x, y
	elseif held == "free" and (math.abs(x - startX) > DRAG or math.abs(y - startY) > DRAG) then
		dragging = true
	end
end

local function Watch(_, dt)
	if menu:IsShown() then
		Widen(dt)
	end
	if InCombatLockdown() then
		fighting, calm = true, 0
	elseif fighting then
		calm = calm + dt
		fighting = calm < CALM
	end
	if alone then
		dragging = false
	else
		Drag()
	end
	Tuck(open and (fighting or dragging))
end

-- the window on its own, or done with
function Alone(on)
	alone, open, tucked = on, on, false
	button:SetShown(not on)
	-- under the pop-up that asks to reload
	root:SetFrameStrata(on and "HIGH" or "DIALOG")
	root:SetShown(on)
	if on then
		if not tContains(UISpecialFrames, "SetGoEditMenu") then
			table.insert(UISpecialFrames, "SetGoEditMenu")
		end
		return
	end
	-- next frame: Escape may be going through that list now
	C_Timer.After(0, function()
		if not alone then
			tDeleteItem(UISpecialFrames, "SetGoEditMenu")
		end
	end)
end

-- one of the game's windows that open on the left, or over everything
local AREAS = { left = true, doublewide = true, centerOrLeft = true, full = true }
local function OnLeft(frame)
	local name = frame.GetName and frame:GetName()
	local info = name and UIPanelWindows and UIPanelWindows[name]
	local area = frame.GetAttribute and frame:GetAttribute("UIPanelLayout-area") or info and info.area
	return frame == WorldMapFrame or area and AREAS[area] or false
end

-- it takes the place of the window open there. SetGo!'s own asks first when
-- something in it isn't saved.
local function MakeRoom()
	if InCombatLockdown() then
		return
	end
	-- closing one brings the next to its place: until none is there
	for _, key in ipairs({ "doublewide", "left", "left", "left" }) do
		local panel = GetUIPanel and Try(GetUIPanel, key)
		if type(panel) == "table" and panel:IsShown() and panel ~= _G.EditModeManagerFrame then
			HideUIPanel(panel)
		end
	end
	ns.TryClose()
end

local function Build()
	root = CreateFrame("Frame", nil, UIParent)
	root:SetAllPoints()
	root:SetFrameStrata("DIALOG")
	root:Hide()

	button = CreateFrame("Button", nil, root)
	button:SetSize(31, 31)
	-- as LibDBIcon draws the minimap button
	local back = button:CreateTexture(nil, "BACKGROUND")
	back:SetSize(24, 24)
	back:SetPoint("CENTER")
	back:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetSize(18, 18)
	icon:SetPoint("CENTER")
	icon:SetTexture(ns.ICON or "Interface\\Icons\\inv_misc_gear_01")
	icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
	local ring = button:CreateTexture(nil, "OVERLAY")
	ring:SetSize(50, 50)
	ring:SetPoint("TOPLEFT")
	ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")
	-- placed on Edit Mode's window but not a child of it: that window lays
	-- its children out, and ours would taint it
	local m = _G.EditModeManagerFrame
	button:SetFrameStrata(m:GetFrameStrata())
	button:SetFrameLevel(m:GetFrameLevel() + 100)
	button:SetScript("OnClick", function()
		if not open then
			MakeRoom()
		end
		Toggle(not open)
	end)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_CURSOR_RIGHT")
		GameTooltip:SetText("SetGo!")
		GameTooltip:AddLine(Tr("Modules and UI Tweaks", "Módulos e UI Tweaks"), 1, 1, 1)
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", GameTooltip_Hide)

	-- the frame of SetGo!'s own window, without the portrait
	menu = CreateFrame("Frame", "SetGoEditMenu", root, "ButtonFrameTemplate")
	Try(ButtonFrameTemplate_HidePortrait, menu)
	Try(ButtonFrameTemplate_HideButtonBar, menu)
	Try(menu.SetTitle, menu, "SetGo!")
	if type(menu.Inset) == "table" then
		menu.Inset:Hide()
	end
	menu:SetWidth(LIST_W)
	menu:SetPoint("TOPLEFT", UIParent, "TOPLEFT", LEFT, -UPPER)
	menu:EnableMouse(true)
	-- closed by Escape; not when the whole interface is hidden
	menu:SetScript("OnHide", function()
		if alone and not tucked and not menu:IsShown() then
			Alone(false)
		end
	end)
	local shade = menu:CreateTexture(nil, "BORDER")
	shade:SetPoint("TOPLEFT", 8, -24)
	shade:SetPoint("BOTTOMRIGHT", -8, 8)
	shade:SetColorTexture(0, 0, 0, 0.45)
	local close = menu.CloseButton or _G.SetGoEditMenuCloseButton
	if not close then
		close = CreateFrame("Button", nil, menu, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT")
	end
	close:SetScript("OnClick", function()
		Toggle(false)
	end)
	menu:Hide()

	BuildHome()
	BuildPageHead()
	Go(nil, true)
	hooksecurefunc(ns, "Set", QueueRefresh)
	hooksecurefunc(ns, "Refresh", QueueRefresh)
	-- one of the game's windows on the left, or over the whole screen, takes
	-- its place. Not for loot, it comes by itself.
	if ShowUIPanel then
		hooksecurefunc("ShowUIPanel", function(frame)
			if open and root:IsShown() and frame and frame ~= LootFrame and frame ~= m and frame.IsShown and frame:IsShown() and OnLeft(frame) then
				Toggle(false)
			end
		end)
	end
	-- and so does SetGo!'s own
	local function Own()
		if open and root:IsShown() and _G.SetGoFrame and _G.SetGoFrame:IsShown() then
			Toggle(false)
		end
	end
	hooksecurefunc(ns, "Open", Own)
	hooksecurefunc(ns, "Resume", Own)
	root:SetScript("OnUpdate", Watch)
end

local function Shown()
	if not root then
		Build()
	end
	held, dragging = nil, false
	if alone then
		Toggle(false)
	end
	Toggle(true) -- open with Edit Mode
	root:Show()
	-- again next frame: everything is laid out and has its box by then
	PlaceButton()
	ApplyOverlay()
	C_Timer.After(0, function()
		PlaceButton()
		ApplyOverlay()
	end)
end

-- The window without Edit Mode, or in it when it is open. key: at once on
-- that module's page
function ns.OpenModules(key)
	local m = _G.EditModeManagerFrame
	if not m then
		return
	end
	if InCombatLockdown() then
		ns.Print(ns.L.MSG_COMBAT)
		return
	end
	if not root then
		Build()
	end
	MakeRoom()
	if not m:IsShown() then
		Alone(true)
	end
	Arrange()
	if alone then
		menu:Show()
		Go(nil, true)
	else
		Toggle(true)
	end
	for _, s in ipairs(SECTIONS) do
		if key and s.key == key then
			Go(s)
		end
	end
end

local hooked = false
local function Hook()
	local m = _G.EditModeManagerFrame
	if hooked or not m then
		return
	end
	hooked = true
	m:HookScript("OnShow", Shown)
	m:HookScript("OnHide", function()
		if root then
			root:Hide()
		end
	end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", Hook)
