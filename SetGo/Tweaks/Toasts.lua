local _, ns = ...
local Try, Art = ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep = TW.T, TW.On, TW.Keep
--------------------------------------------------------------------------------
-- Toasts: Blizzard's own pop-ups for loot, achievements and the like
-- (AlertFrame), where the player wants them.
--   Blizzard makes them, shows them and puts them away; after each time it
--   stacks them (AlertFrame:UpdateAnchors) they are stacked again from our
--   box, up or down. The loot roll windows (GroupLootContainer) are at the
--   start of Blizzard's stack, so they are of ours too.
--   In combat (an option) the toasts wait: Blizzard's own switch keeps them
--   for later; the ones already out are stacked off the screen, their time
--   stopped, and come back when it ends (without the switch, all of them go
--   off the screen). The roll windows stay: they have a
--   time limit.
--------------------------------------------------------------------------------

local VAR = "SETGO_TWEAK_TOASTS"
local VAR_POS = "SETGO_TWEAK_TOASTS_POS"
local VAR_DOWN = "SETGO_TWEAK_TOASTS_DOWN"
local VAR_COMBAT = "SETGO_TWEAK_TOASTS_COMBAT"
local GAP = 10 -- as Blizzard's
local REASON = "SetGoToasts"

local box = CreateFrame("Frame", "SetGoToasts", UIParent)
box:SetSize(276, 96)
box:SetPoint("BOTTOM", 0, 220)
box:Hide()

local active = false
local fighting = InCombatLockdown() and true or false -- a reload in the middle of a fight

-- Blizzard's toasts out now, in its order
local function Toasts()
	local list = {}
	for _, sub in ipairs(AlertFrame.alertFrameSubSystems or {}) do
		local pool = sub.alertFramePool
		if pool and pool.EnumerateActive then
			for f in pool:EnumerateActive() do
				list[#list + 1] = f
			end
		elseif sub.alertFrame and sub.alertFrame.IsShown and sub.alertFrame:IsShown() then
			list[#list + 1] = sub.alertFrame
		end
	end
	return list
end

-- the ones out when combat started: Blizzard would put them away while they
-- can't be seen, so their time stops, and starts again after it
local paused = {}
local function Pause(f)
	if not paused[f] and f.waitAndAnimOut and _G.AlertFrame_PauseOutAnimation then
		paused[f] = true
		Try(_G.AlertFrame_PauseOutAnimation, f)
	end
end

local function Resume()
	for f in pairs(paused) do
		paused[f] = nil
		if f:IsShown() then
			Try(_G.AlertFrame_PlayOutAnimation, f, 4)
		end
	end
end

local moving = false
local rollPoints -- where Blizzard had the roll windows

local function Stack()
	if not active or moving then
		return
	end
	moving = true
	local down = On(VAR_DOWN)
	local from, to = down and "TOP" or "BOTTOM", down and "BOTTOM" or "TOP"
	local gap = down and -GAP or GAP
	local toasts = Toasts()
	-- all loose first: one still hanging from another can't hold it
	for _, f in ipairs(toasts) do
		if not (f:IsProtected() and InCombatLockdown()) then
			f:ClearAllPoints()
		end
	end
	local last
	local function Put(f)
		f:ClearAllPoints()
		if last then
			f:SetPoint(from, last, to, 0, gap)
		else
			f:SetPoint(from, box, from)
		end
		last = f
	end
	local rolls = _G.GroupLootContainer
	if rolls and rolls:IsShown() and not (rolls:IsProtected() and InCombatLockdown()) then
		Put(rolls)
	end
	local away = fighting and On(VAR_COMBAT)
	for _, f in ipairs(toasts) do
		if not (f:IsProtected() and InCombatLockdown()) then
			if away then
				Pause(f)
				f:SetPoint("BOTTOM", UIParent, "TOP", 0, 2000)
			else
				Put(f)
			end
		end
	end
	moving = false
end

local function Restack()
	Try(Stack)
	moving = false -- also after an error
end

-- Blizzard's switch: off, new toasts wait in line; on, they come out
local held = false
local function Hold()
	local want = active and fighting and On(VAR_COMBAT)
	if want ~= held and type(AlertFrame.SetAlertsEnabled) == "function" then
		held = want
		Try(AlertFrame.SetAlertsEnabled, AlertFrame, not want, REASON)
		-- Blizzard brings out only the first of each kind, and the next when
		-- that one goes: all there is room for, before another fight starts
		for _, sub in ipairs(want and {} or AlertFrame.alertFrameSubSystems or {}) do
			for _ = 1, 6 do
				if not (sub.alertFramePool and Try(sub.CheckQueuedAlerts, sub)) then
					break
				end
			end
		end
	end
	if not want then
		Resume()
	end
end

local hooked = false
local function Hook()
	if hooked then
		return
	end
	hooked = true
	hooksecurefunc(AlertFrame, "UpdateAnchors", Restack)
	local rolls = _G.GroupLootContainer
	if rolls then
		rolls:HookScript("OnShow", Restack)
		-- Blizzard's own layout putting it back
		hooksecurefunc(rolls, "SetPoint", function()
			if active and not moving then
				Restack()
			end
		end)
	end
end

local function Apply()
	if not (ns.db and AlertFrame and type(AlertFrame.UpdateAnchors) == "function") then
		return
	end
	local rolls = _G.GroupLootContainer
	if not On(VAR) then
		box:Hide()
		if active then
			active = false
			Hold()
			if rolls and rollPoints and not (rolls:IsProtected() and InCombatLockdown()) then
				rolls:ClearAllPoints()
				for _, p in ipairs(rollPoints) do
					rolls:SetPoint(unpack(p, 1, 5))
				end
			end
			for _, f in ipairs(Toasts()) do
				f:ClearAllPoints()
			end
			Try(AlertFrame.UpdateAnchors, AlertFrame)
		end
		return
	end
	if not active and rolls then
		rollPoints = {}
		for i = 1, rolls:GetNumPoints() do
			rollPoints[i] = { rolls:GetPoint(i) }
		end
	end
	active = true
	Hook()
	ns.PlaceBox(box)
	box:SetShown(ns.boxesEditing and true or false)
	Hold()
	Restack()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event)
	fighting = event == "PLAYER_REGEN_DISABLED"
	if active then
		Hold()
		Restack()
	end
end)

--------------------------------------------------------------------------------
-- Edit Mode: an example toast to drag
--------------------------------------------------------------------------------

local ground = box:CreateTexture(nil, "BACKGROUND")
ground:SetAllPoints()
if Art.AtlasExists("LootToast-LessAwesome") then
	ground:SetAtlas("LootToast-LessAwesome")
else
	ground:SetColorTexture(0, 0, 0, 0.7)
end
local icon = box:CreateTexture(nil, "ARTWORK")
icon:SetSize(52, 52)
icon:SetPoint("LEFT", 23, 0)
icon:SetTexture("Interface\\Icons\\INV_Chest_Plate06")
icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
local text = box:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
text:SetPoint("LEFT", icon, "RIGHT", 14, 0)
text:SetText(T.TOASTS)

local function Done()
	Try(Apply)
	if ns.Refresh then
		Try(ns.Refresh)
	end
end

local settings = {}
local Type = ns.LibEditMode and ns.LibEditMode.SettingType
if Type then
	settings = {
		{
			kind = Type.Dropdown, name = T.TOASTS_GROW, default = "up",
			values = { { text = T.TOASTS_UP, value = "up" }, { text = T.TOASTS_DOWN, value = "down" } },
			get = function()
				return On(VAR_DOWN) and "down" or "up"
			end,
			set = function(_, value)
				Keep(VAR_DOWN, value == "down")
				Done()
			end,
		},
		{
			kind = Type.Checkbox, name = T.TOASTS_COMBAT, desc = T.TOASTS_COMBAT_DESC, default = false,
			get = function()
				return On(VAR_COMBAT)
			end,
			set = function(_, on)
				Keep(VAR_COMBAT, on)
				Done()
			end,
		},
	}
end

ns.AddBox(box, {
	var = VAR_POS, name = T.TOASTS, settings = settings, onMove = Restack,
	onEdit = function()
		box:SetShown(active and ns.boxesEditing and true or false)
	end,
	start = function()
		return "BOTTOM", 0, 220
	end,
})

-- for the page and the other UI Tweaks files
TW.ApplyToasts = Apply
TW.VAR_TOASTS = VAR
