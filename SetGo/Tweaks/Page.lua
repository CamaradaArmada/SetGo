local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
local ApplySparkles, SparkleCVarExists, VAR_SPARKLES = TW.ApplySparkles, TW.SparkleCVarExists, TW.VAR_SPARKLES
local ApplyBars, BarVar, BARS = TW.ApplyBars, TW.BarVar, TW.BARS
local VAR_XP = TW.VAR_XP
-- the bars of our own: Edit Mode's window for them follows this page
local function ApplyXPBar()
	Try(TW.ApplyXPBar)
	ns.RefreshBox(_G.SetGoXPBar)
end
local ApplyTracking, VAR_TRACK = TW.ApplyTracking, TW.VAR_TRACK
local ApplyBags, VAR_BAGS = TW.ApplyBags, TW.VAR_BAGS
local ApplyQuestFilter, VAR_QFILTER = TW.ApplyQuestFilter, TW.VAR_QFILTER
local ApplyTrackerMinTweak, ApplyQuestShared = TW.ApplyTrackerMinTweak, TW.ApplyQuestShared
local VAR_QMIN, VAR_QSHARED = TW.VAR_QMIN, TW.VAR_QSHARED
local ApplyHiddenBuffs, VAR_HIDDEN_BUFFS = TW.ApplyHiddenBuffs, TW.VAR_HIDDEN_BUFFS
local ApplyDMReset, VAR_DMRESET = TW.ApplyDMReset, TW.VAR_DMRESET
local ApplyDMWindow = TW.ApplyDMWindow
local ApplyToasts, VAR_TOASTS = TW.ApplyToasts, TW.VAR_TOASTS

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
	Try(ApplyDMWindow)
	Try(ApplyToasts)
end

-- at login and when another Edit Mode layout comes into use: from
-- LayoutOptions.lua
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function()
	if TW.pendingCombat then
		TW.pendingCombat = false
		ns.ApplyTweaks()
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
	local toasts = ns.Pseudo(VAR_TOASTS, T.TOASTS, T.TOASTS_DESC, false, function()
		return On(VAR_TOASTS)
	end, function(on)
		Keep(VAR_TOASTS, on)
		Try(ApplyToasts)
	end)
	items[#items + 1] = { kind = "checkbox", setting = toasts, settings = { toasts }, name = T.TOASTS, tooltip = T.TOASTS_DESC }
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
	-- our own bars: on or off here, the rest in Edit Mode, on the bar itself
	items[#items + 1] = { kind = "header", name = T.XP }
	local xpOn = ns.Pseudo(VAR_XP, T.XP_BETTER, T.XP_BETTER_DESC, false, function()
		return On(VAR_XP)
	end, function(on)
		Keep(VAR_XP, on)
		TW.ResetRep()
		Try(ApplyXPBar)
	end)
	items[#items + 1] = { kind = "checkbox", setting = xpOn, settings = { xpOn }, name = T.XP_BETTER, tooltip = T.XP_BETTER_DESC }
	items[#items + 1] = { kind = "header", name = T.MICRO_HEAD }
	local microOn = ns.Pseudo("SETGO_TWEAK_MICROON", T.MICRO, T.MICRO_DESC, false, function()
		return TW.MicroMode() ~= "default"
	end, function(on)
		TW.MicroOn(on)
		ns.RefreshBox(_G.SetGoMicroBar)
		if InCombatLockdown() then
			ns.Print(L.MSG_COMBAT)
		end
	end)
	items[#items + 1] = { kind = "checkbox", setting = microOn, settings = { microOn }, name = T.MICRO, tooltip = T.MICRO_DESC }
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
			mm.Menu(root, ShowText)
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
	for _, o in ipairs({
		{ TW.VAR_DMTITLE, T.DMTITLE, T.DMTITLE_DESC },
		{ TW.VAR_DMSTRETCH, T.DMSTRETCH, T.DMSTRETCH_DESC },
	}) do
		local var, name, desc = unpack(o)
		local setting = ns.Pseudo(var, name, desc, false, function()
			return On(var)
		end, function(on)
			Keep(var, on)
			Try(ApplyDMWindow)
		end)
		items[#items + 1] = { kind = "checkbox", setting = setting, settings = { setting }, name = name, tooltip = desc }
	end
	-- the bars: kept as on or off, off being Blizzard's way
	for _, o in ipairs({
		{ TW.VAR_DMUP, T.DMGROW, T.DMGROW_DESC, "down", T.DMGROW_DOWN, "up", T.DMGROW_UP },
		{ TW.VAR_DMLOW, T.DMORDER, T.DMORDER_DESC, "high", T.DMORDER_HIGH, "low", T.DMORDER_LOW },
	}) do
		local var, name, desc, usual, usualName, other, otherName = unpack(o)
		local setting = ns.Pseudo(var, name, desc, usual, function()
			return On(var) and other or usual
		end, function(value)
			Keep(var, value == other)
			Try(ApplyDMWindow)
		end)
		items[#items + 1] = { kind = "dropdown", setting = setting, settings = { setting }, name = name, tooltip = desc,
			options = { { value = usual, label = usualName }, { value = other, label = otherName } } }
	end
	return items
end

