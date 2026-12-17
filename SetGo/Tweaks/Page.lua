local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
local LayoutKey, layoutCache = TW.LayoutKey, TW.layoutCache
local ApplySparkles, SparkleCVarExists, VAR_SPARKLES = TW.ApplySparkles, TW.SparkleCVarExists, TW.VAR_SPARKLES
local ApplyBars, BarVar, BARS = TW.ApplyBars, TW.BarVar, TW.BARS
local ApplyXPBar, VAR_XP, VAR_XP_WIDTH, VAR_XP_UNIFIED = TW.ApplyXPBar, TW.VAR_XP, TW.VAR_XP_WIDTH, TW.VAR_XP_UNIFIED
local XP_MIN, XP_MAX, XP_STEP = TW.XP_MIN, TW.XP_MAX, TW.XP_STEP
local ApplyTracking, VAR_TRACK = TW.ApplyTracking, TW.VAR_TRACK
local ApplyBags, VAR_BAGS = TW.ApplyBags, TW.VAR_BAGS
local ApplyQuestFilter, VAR_QFILTER = TW.ApplyQuestFilter, TW.VAR_QFILTER
local ApplyTrackerMinTweak, ApplyQuestShared = TW.ApplyTrackerMinTweak, TW.ApplyQuestShared
local VAR_QMIN, VAR_QSHARED = TW.VAR_QMIN, TW.VAR_QSHARED
local ApplyHiddenBuffs, VAR_HIDDEN_BUFFS = TW.ApplyHiddenBuffs, TW.VAR_HIDDEN_BUFFS
local ApplyDMReset, VAR_DMRESET = TW.ApplyDMReset, TW.VAR_DMRESET

local events = CreateFrame("Frame")

function ns.ApplyTweaks()
	if not ns.db then
		return
	end
	Try(ns.ApplyMicroMenu)
	Try(ApplySparkles)
	ApplyBars()
	Try(ApplyXPBar)
	Try(ApplyTracking)
	Try(ApplyBags)
	Try(ApplyQuestFilter)
	Try(ApplyTrackerMinTweak)
	Try(ApplyQuestShared)
	Try(ApplyHiddenBuffs)
	Try(ApplyDMReset)
end

-- another Edit Mode layout in use: its bar art and XP width
local appliedLayout
local function LayoutChanged()
	if not ns.db then
		return
	end
	layoutCache.stamp = nil
	local key = LayoutKey()
	if key == appliedLayout then
		return
	end
	appliedLayout = key
	ApplyBars()
	Try(ApplyXPBar)
	Try(ns.ApplyMicroMenu)
	if ns.Refresh then
		Try(ns.Refresh)
	end
end

events:RegisterEvent("PLAYER_LOGIN")
pcall(events.RegisterEvent, events, "EDIT_MODE_LAYOUTS_UPDATED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(self, event, arg1)
	if event == "EDIT_MODE_LAYOUTS_UPDATED" then
		-- after Blizzard has laid the bars out for it
		C_Timer.After(0, LayoutChanged)
	elseif event == "PLAYER_LOGIN" then
		-- Edit Mode: the layout it opened on is kept while it is open; once
		-- it closes, everything kept per layout goes on again
		if _G.EditModeManagerFrame and not layoutCache.editHooked then
			layoutCache.editHooked = true
			_G.EditModeManagerFrame:HookScript("OnShow", function()
				layoutCache.frozen, layoutCache.stamp = nil, nil
				layoutCache.frozen = ns.db and LayoutKey() or nil
			end)
			_G.EditModeManagerFrame:HookScript("OnHide", function()
				layoutCache.frozen, layoutCache.stamp = nil, nil
				appliedLayout = nil
				Try(LayoutChanged)
			end)
		end
		-- after the bars are laid out, and again once the graphics settle
		C_Timer.After(1, function()
			appliedLayout = (ns.db and LayoutKey()) or nil
			ns.ApplyTweaks()
		end)
	elseif event == "PLAYER_REGEN_ENABLED" then
		if TW.pendingCombat then
			TW.pendingCombat = false
			ns.ApplyTweaks()
		end
	end
end)

--------------------------------------------------------------------------------
-- The page
--------------------------------------------------------------------------------

local items
function ns.TweaksItems()
	if items then
		return items
	end
	local sparkles = ns.Pseudo(VAR_SPARKLES, T.SPARKLES, T.SPARKLES_DESC, false, function()
		return On(VAR_SPARKLES)
	end, function(on)
		Keep(VAR_SPARKLES, on)
		ApplySparkles(true)
	end)
	items = {
		{ kind = "note", name = T.NOTE },
		{ kind = "header", name = T.LOOT },
	}
	if SparkleCVarExists() then
		items[#items + 1] = { kind = "checkbox", setting = sparkles, settings = { sparkles }, name = T.SPARKLES, tooltip = T.SPARKLES_DESC }
	else
		items[#items + 1] = { kind = "note", name = T.SPARKLES .. ": " .. T.SPARKLES_MISSING }
	end
	items[#items + 1] = { kind = "header", name = T.BARS }
	items[#items + 1] = { kind = "note", name = T.BARS_NOTE }
	-- the layout these (and the XP width) are kept for, kept up to date
	items[#items + 1] = { kind = "custom", build = function(page, y, width)
		local W = ns.Widgets
		local text = W.Text(page, W.FONT_SMALL, width, "", 0.8)
		text:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -y)
		local function Show()
			text:SetText(T.LAYOUT_NOW:format(ns.TweaksLayoutName() or "?"))
		end
		Show()
		if page.refreshers then
			table.insert(page.refreshers, Show)
		end
		return y + (text:GetStringHeight() or 12) + 8
	end }
	-- one dropdown, a box per bar
	local shown = {}
	for _, def in ipairs(BARS) do
		if _G[def.frame] then
			shown[#shown + 1] = def
		end
	end
	local function Summary()
		local on = {}
		for _, def in ipairs(shown) do
			if On(BarVar(def.n)) then
				on[#on + 1] = tostring(def.n)
			end
		end
		return #on > 0 and T.BARS_SOME:format(table.concat(on, ", ")) or T.BARS_NONE
	end
	items[#items + 1] = { kind = "custom", build = function(page, y, width)
		local W = ns.Widgets
		local label = W.Text(page, W.FONT_BODY, width, T.BARS_LABEL)
		label:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -y)
		y = y + (label:GetStringHeight() or 14) + 5
		local dd = CreateFrame("DropdownButton", nil, page, "WowStyle1DropdownTemplate")
		dd:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -y)
		dd:SetWidth(math.min(260, width - 4))
		local function ShowText()
			local text = Summary()
			if dd.OverrideText then
				dd:OverrideText(text)
			elseif dd.SetDefaultText then
				dd:SetDefaultText(text)
			end
		end
		dd:SetupMenu(function(_, root)
			for _, def in ipairs(shown) do
				local var = BarVar(def.n)
				local name = ns.G("OPTION_SHOW_ACTION_BAR", T.BAR):format(def.n)
				local box = root:CreateCheckbox(name, function()
					return On(var)
				end, function()
					Keep(var, not On(var))
					if InCombatLockdown() then
						ns.Print(L.MSG_COMBAT)
					end
					ApplyBars()
					ShowText()
				end)
				if box and box.SetTooltip then
					box:SetTooltip(function(tooltip)
						GameTooltip_SetTitle(tooltip, name)
						GameTooltip_AddNormalLine(tooltip, T.BAR_DESC)
					end)
				end
			end
		end)
		ShowText()
		if page.refreshers then
			table.insert(page.refreshers, ShowText)
		end
		return y + 26 + 10
	end }
	-- Better XP bar: the box and the width on one line, Unified Bar under it
	items[#items + 1] = { kind = "header", name = T.XP }
	local xpOn = ns.Pseudo(VAR_XP, T.XP_BETTER, T.XP_BETTER_DESC, false, function()
		return On(VAR_XP)
	end, function(on)
		Keep(VAR_XP, on)
		TW.ResetRep()
		Try(ApplyXPBar)
	end)
	local xpWidth = ns.Pseudo(VAR_XP_WIDTH, T.XP_WIDTH, T.XP_WIDTH_DESC, 1, function()
		return Value(VAR_XP_WIDTH, 1)
	end, function(value)
		value = tonumber(value) or 1
		value = math.floor(value / XP_STEP + 0.5) * XP_STEP
		KeepValue(VAR_XP_WIDTH, math.max(XP_MIN, math.min(XP_MAX, value)), 1)
		Try(ApplyXPBar)
	end)
	local xpUnified = ns.Pseudo(VAR_XP_UNIFIED, T.XP_UNIFIED, T.XP_UNIFIED_DESC, false, function()
		return On(VAR_XP_UNIFIED)
	end, function(on)
		Keep(VAR_XP_UNIFIED, on)
		TW.ResetRep()
		Try(ApplyXPBar)
	end)
	local widthOptions = {
		minValue = XP_MIN, maxValue = XP_MAX,
		steps = math.floor((XP_MAX - XP_MIN) / XP_STEP + 0.5),
		formatters = MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label and FormatPercentageRounded
			and { [MinimalSliderWithSteppersMixin.Label.Right] = FormatPercentageRounded } or nil,
	}
	items[#items + 1] = { kind = "cbslider", setting = xpOn, second = xpWidth, settings = { xpOn, xpWidth }, options = widthOptions,
		name = T.XP_BETTER, tooltip = T.XP_BETTER_DESC, secondName = T.XP_WIDTH, secondTooltip = T.XP_WIDTH_DESC }
	items[#items + 1] = { kind = "checkbox", indent = true, setting = xpUnified, settings = { xpUnified }, name = T.XP_UNIFIED, tooltip = T.XP_UNIFIED_DESC }
	-- the game menu's look, per layout
	items[#items + 1] = { kind = "header", name = T.MICRO }
	items[#items + 1] = { kind = "custom", build = function(page, y, width)
		local W = ns.Widgets
		local var = "SETGO_TWEAK_MICROMENU"
		local label = W.Text(page, W.FONT_BODY, width, T.MICRO_STYLE)
		label:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -y)
		y = y + (label:GetStringHeight() or 14) + 5
		local dd = CreateFrame("DropdownButton", nil, page, "WowStyle1DropdownTemplate")
		dd:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -y)
		dd:SetWidth(math.min(260, width - 4))
		local CHOICES = {
			{ "default", T.MICRO_DEFAULT },
			{ "simple", T.MICRO_SIMPLE },
			{ "mono", T.MICRO_MONO },
			{ "color", T.MICRO_COLOR },
		}
		local function Get()
			local v = ns.db and Store(var)[var]
			for _, c in ipairs(CHOICES) do
				if c[1] == v then
					return v
				end
			end
			return "default"
		end
		local function ShowText()
			local text = T.MICRO_DEFAULT
			for _, c in ipairs(CHOICES) do
				if c[1] == Get() then
					text = c[2]
				end
			end
			if dd.OverrideText then
				dd:OverrideText(text)
			elseif dd.SetDefaultText then
				dd:SetDefaultText(text)
			end
		end
		local function Set(value)
			Store(var, true)[var] = value ~= "default" and value or nil
			Try(ns.ApplyMicroMenu)
			ShowText()
		end
		dd:SetupMenu(function(_, root)
			for _, c in ipairs(CHOICES) do
				root:CreateRadio(c[2], function()
					return Get() == c[1]
				end, function()
					Set(c[1])
				end)
			end
		end)
		W.TipScripts(dd, T.MICRO_STYLE, T.MICRO_DESC, true)
		y = y + 26 + 10
		-- the room between the buttons: 0 is Blizzard's; greyed on Default
		local padVar = "SETGO_TWEAK_MICROPAD"
		local slider
		y, slider = W.Slider(page, y, width, false, T.MICRO_PAD, T.MICRO_PAD_DESC,
			{ minValue = 0, maxValue = 20, steps = 20 },
			function()
				return Value(padVar, 7)
			end, function(value)
				KeepValue(padVar, math.floor((tonumber(value) or 7) + 0.5), 7)
				Try(ns.ApplyMicroMenu)
			end)
		-- the icons faded while the mouse isn't on them (the minimal looks)
		local fadeVar = "SETGO_TWEAK_MICROFADE"
		local fadeBox
		y, fadeBox = W.Checkbox(page, y, width, false, T.MICRO_FADE, T.MICRO_FADE_DESC, function()
			return On(fadeVar)
		end, function(on)
			Keep(fadeVar, on)
			Try(ns.ApplyMicroMenu)
		end)
		local function Shade()
			local on = Get() ~= "default"
			if slider then
				if slider.SetEnabled then
					pcall(slider.SetEnabled, slider, on)
				end
				slider:SetAlpha(on and 1 or 0.5)
			end
			if fadeBox then
				local minimal = Get() == "mono" or Get() == "color"
				fadeBox:SetEnabled(minimal)
				fadeBox:SetAlpha(minimal and 1 or 0.5)
			end
		end
		local Show = ShowText
		function ShowText()
			Show()
			Shade()
		end
		ShowText()
		if page.refreshers then
			table.insert(page.refreshers, ShowText)
		end
		return y
	end }
	-- the tracking button
	items[#items + 1] = { kind = "header", name = T.MINIMAP }
	local track = ns.Pseudo(VAR_TRACK, T.TRACK, T.TRACK_DESC, false, function()
		return On(VAR_TRACK)
	end, function(on)
		Keep(VAR_TRACK, on)
		if InCombatLockdown() then
			ns.Print(L.MSG_COMBAT)
		end
		Try(ApplyTracking)
	end)
	items[#items + 1] = { kind = "checkbox", setting = track, settings = { track }, name = T.TRACK, tooltip = T.TRACK_DESC, newKey = "tracker" }
	-- the other addons' minimap buttons, gathered on top of the Quick Menu
	-- (MinimapButtons.lua): None, All, then a box per button
	items[#items + 1] = { kind = "custom", build = function(page, y, width)
		local W = ns.Widgets
		local mm = ns.MinimapButtons
		local label = W.Text(page, W.FONT_BODY, width, T.MMB)
		label:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -y)
		y = y + (label:GetStringHeight() or 14) + 5
		local dd = CreateFrame("DropdownButton", nil, page, "WowStyle1DropdownTemplate")
		dd:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -y)
		dd:SetWidth(math.min(260, width - 4))
		local function Summary()
			if not (mm and mm.On()) then
				return T.MMB_NONE
			end
			local n, all = 0, 0
			for _, e in ipairs(mm.List()) do
				all = all + 1
				if mm.IsGathered(e.id) then
					n = n + 1
				end
			end
			return n == all and T.MMB_ALL or T.MMB_SOME:format(n)
		end
		local function ShowText()
			local text = Summary()
			if dd.OverrideText then
				dd:OverrideText(text)
			elseif dd.SetDefaultText then
				dd:SetDefaultText(text)
			end
		end
		dd:SetupMenu(function(_, root)
			if not mm then
				return
			end
			local function Done()
				if InCombatLockdown() then
					ns.Print(L.MSG_COMBAT)
				end
				ShowText()
			end
			root:CreateRadio(T.MMB_NONE, function()
				return not mm.On()
			end, function()
				mm.Pick("NONE")
				Done()
			end)
			root:CreateRadio(T.MMB_ALL, function()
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
		end)
		W.TipScripts(dd, T.MMB, T.MMB_DESC, true)
		ShowText()
		if page.refreshers then
			table.insert(page.refreshers, ShowText)
		end
		return y + 26 + 10
	end }
	-- buffs
	items[#items + 1] = { kind = "header", name = T.BUFFS }
	local hidden = ns.Pseudo(VAR_HIDDEN_BUFFS, T.HIDDEN_BUFFS, T.HIDDEN_BUFFS_DESC, false, function()
		return On(VAR_HIDDEN_BUFFS)
	end, function(on)
		Keep(VAR_HIDDEN_BUFFS, on)
		Try(ApplyHiddenBuffs)
	end)
	items[#items + 1] = { kind = "checkbox", setting = hidden, settings = { hidden }, name = T.HIDDEN_BUFFS, tooltip = T.HIDDEN_BUFFS_DESC, newKey = "hiddenbuffs" }
	-- bags
	items[#items + 1] = { kind = "header", name = T.BAGS }
	local bagsAll = ns.Pseudo(VAR_BAGS, T.BAGS_ALL, T.BAGS_ALL_DESC, false, function()
		return On(VAR_BAGS)
	end, function(on)
		Keep(VAR_BAGS, on)
		Try(ApplyBags)
	end)
	items[#items + 1] = { kind = "checkbox", setting = bagsAll, settings = { bagsAll }, name = T.BAGS_ALL, tooltip = T.BAGS_ALL_DESC }
	-- the quest filter button
	items[#items + 1] = { kind = "header", name = T.QUESTS }
	local qfilter = ns.Pseudo(VAR_QFILTER, T.QFILTER, T.QFILTER_DESC, false, function()
		return On(VAR_QFILTER)
	end, function(on)
		Keep(VAR_QFILTER, on)
		Try(ApplyQuestFilter)
	end)
	items[#items + 1] = { kind = "checkbox", setting = qfilter, settings = { qfilter }, name = T.QFILTER, tooltip = T.QFILTER_DESC, newKey = "qshare" }
	local qmin = ns.Pseudo(VAR_QMIN, T.QMIN, T.QMIN_DESC, false, function()
		return On(VAR_QMIN)
	end, function(on)
		Keep(VAR_QMIN, on)
		Try(ApplyTrackerMinTweak)
	end)
	items[#items + 1] = { kind = "checkbox", setting = qmin, settings = { qmin }, name = T.QMIN, tooltip = T.QMIN_DESC }
	local qshared = ns.Pseudo(VAR_QSHARED, T.QSHARED, T.QSHARED_DESC, false, function()
		return On(VAR_QSHARED)
	end, function(on)
		Keep(VAR_QSHARED, on)
		Try(ApplyQuestShared)
	end)
	items[#items + 1] = { kind = "checkbox", setting = qshared, settings = { qshared }, name = T.QSHARED, tooltip = T.QSHARED_DESC, newKey = "qshared" }
	-- the damage meter
	items[#items + 1] = { kind = "header", name = T.DAMAGE }
	local dmreset = ns.Pseudo(VAR_DMRESET, T.DMRESET, T.DMRESET_DESC, false, function()
		return On(VAR_DMRESET)
	end, function(on)
		Keep(VAR_DMRESET, on)
		Try(ApplyDMReset)
	end)
	items[#items + 1] = { kind = "checkbox", setting = dmreset, settings = { dmreset }, name = T.DMRESET, tooltip = T.DMRESET_DESC, newKey = "dmreset" }
	return items
end

