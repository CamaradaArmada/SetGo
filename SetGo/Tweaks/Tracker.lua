local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
local SharedWithGroup = TW.SharedWithGroup

--------------------------------------------------------------------------------
-- Simplified Minimized Tracker: while the objective tracker is minimized,
-- only its minimize button shows. The rest (title, background, the header's
-- other buttons, ours) goes invisible, not hidden, and comes back when the
-- tracker opens or the option is off. After each of Blizzard's updates.
--------------------------------------------------------------------------------

local VAR_QMIN = "SETGO_TWEAK_TRACKERMIN"
local qminHooked = false
local qminFaded = {}

local function TrackerParts()
	local tracker = ObjectiveTrackerFrame
	local header = tracker and tracker.Header
	if not header then
		return nil
	end
	local parts = { header.Background, header.Text, header.FilterButton, tracker.NineSlice, TW.qButton, TW.qShare }
	return tracker, header, parts
end

local function ApplyTrackerMin()
	local tracker, _, parts = TrackerParts()
	if not tracker then
		return
	end
	local simple = On(VAR_QMIN) and tracker.IsCollapsed and tracker:IsCollapsed()
	-- some may be missing (nil): every slot, not ipairs
	for i = 1, 6 do
		local part = parts[i]
		if part then
			if simple then
				if qminFaded[part] == nil then
					qminFaded[part] = part:GetAlpha()
				end
				part:SetAlpha(0)
				if part.EnableMouse and part ~= tracker.NineSlice then
					part:EnableMouse(false)
				end
			elseif qminFaded[part] ~= nil then
				part:SetAlpha(qminFaded[part])
				qminFaded[part] = nil
				if part.EnableMouse and part ~= tracker.NineSlice then
					part:EnableMouse(true)
				end
			end
		end
	end
end

local function HookTrackerMin()
	local tracker = ObjectiveTrackerFrame
	if qminHooked or not tracker then
		return
	end
	qminHooked = true
	for _, method in ipairs({ "SetCollapsed", "Update" }) do
		if type(tracker[method]) == "function" then
			hooksecurefunc(tracker, method, function()
				Try(ApplyTrackerMin)
			end)
		end
	end
end

local function ApplyTrackerMinTweak()
	if On(VAR_QMIN) then
		HookTrackerMin()
	end
	ApplyTrackerMin()
end

--------------------------------------------------------------------------------
-- Highlight Shared Quests: in Blizzard's objective tracker, a glow in the
-- party's blue behind the title of each quest someone in the group is on
-- too: a texture of ours under the block's text, as wide as the title,
-- fading at both ends (the title's own colour can't be used: this client
-- draws the text shown elsewhere). After each of Blizzard's updates, and
-- when the group or its quests change.
--------------------------------------------------------------------------------

local VAR_QSHARED = "SETGO_TWEAK_QUESTSHARED"
local GLOW = { 0.35, 0.45, 1, 0.35 }
local qsharedHooked = false
local qsharedQueued = false
local hookedBlocks = {}
-- [title] = true: shared at the last check. A redraw writes the titles again,
-- and the glow must not go out until the next check (it blinked)
local sharedTitles = {}
local TintBlock

local function QuestModules()
	local list = {}
	for _, name in ipairs({ "CampaignQuestObjectiveTracker", "QuestObjectiveTracker", "QUEST_TRACKER_MODULE" }) do
		local m = _G[name]
		if type(m) == "table" then
			list[#list + 1] = m
		end
	end
	return list
end

-- the quest blocks a module shows: its used blocks (by template, then id,
-- or by id alone: the clients differ)
local function EachBlock(module, fn)
	local used = module.usedBlocks
	if type(used) ~= "table" then
		return
	end
	for key, v in pairs(used) do
		if type(v) == "table" then
			if v.HeaderText then
				fn(v, key)
			else
				for id, block in pairs(v) do
					if type(block) == "table" and block.HeaderText then
						fn(block, id)
					end
				end
			end
		end
	end
end

-- one half of the glow: from clear at the end to blue at the middle
local function GlowHalf(block, fromClear)
	local t = block:CreateTexture(nil, "BACKGROUND", nil, -7)
	t:SetColorTexture(1, 1, 1, 1)
	local r, g, b, a = GLOW[1], GLOW[2], GLOW[3], GLOW[4]
	local clear, full = { r, g, b, 0 }, { r, g, b, a }
	local left, right = fromClear and clear or full, fromClear and full or clear
	local ok = CreateColor and pcall(t.SetGradient, t, "HORIZONTAL", CreateColor(unpack(left)), CreateColor(unpack(right)))
	if not ok and t.SetGradientAlpha then
		ok = pcall(t.SetGradientAlpha, t, "HORIZONTAL", left[1], left[2], left[3], left[4], right[1], right[2], right[3], right[4])
	end
	if not ok then
		t:SetColorTexture(r, g, b, a * 0.6)
	end
	return t
end

local function Glow(block)
	local g = block.sgGlow
	if not g then
		g = { left = GlowHalf(block, true), right = GlowHalf(block, false) }
		block.sgGlow = g
	end
	local text = block.HeaderText
	local w = (text:GetStringWidth() or 0) + 16
	local h = (text:GetStringHeight() or text:GetHeight() or 12) + 6
	g.left:ClearAllPoints()
	g.left:SetPoint("LEFT", text, "LEFT", -8, 0)
	g.left:SetSize(w / 2, h)
	g.right:ClearAllPoints()
	g.right:SetPoint("LEFT", g.left, "RIGHT")
	g.right:SetSize(w / 2, h)
	return g
end

local function ShowGlow(block, on)
	if on then
		local g = Glow(block)
		g.left:Show()
		g.right:Show()
	elseif block.sgGlow then
		block.sgGlow.left:Hide()
		block.sgGlow.right:Hide()
	end
end

local function HookBlock(block)
	if hookedBlocks[block] then
		return
	end
	hookedBlocks[block] = true
	if type(block.SetHeader) == "function" then
		-- a new header: the block may now hold another quest. Its glow as
		-- that title had it, until the next pass over the tracker
		hooksecurefunc(block, "SetHeader", function(self)
			self.sgQuestID = nil
			local title = self.HeaderText and self.HeaderText:GetText()
			ShowGlow(self, On(VAR_QSHARED) and title and sharedTitles[title] or false)
		end)
	end
end

-- the quest's ID: the key Blizzard keeps the block under (this client's
-- blocks don't carry it), kept on the block for the hooks
function TintBlock(block, key)
	local text = block.HeaderText
	local id = tonumber(key) or block.sgQuestID or tonumber(block.id or block.questID)
	if not (text and id) then
		return
	end
	block.sgQuestID = id
	HookBlock(block)
	local shared = On(VAR_QSHARED) and block:IsShown() and SharedWithGroup(id) or false
	local title = text:GetText()
	if title then
		sharedTitles[title] = shared or nil
	end
	ShowGlow(block, shared)
end

local function TintAll()
	for _, m in ipairs(QuestModules()) do
		EachBlock(m, function(block, id)
			Try(TintBlock, block, id)
		end)
	end
end

local function QueueTint()
	if qsharedQueued then
		return
	end
	qsharedQueued = true
	C_Timer.After(0.2, function()
		qsharedQueued = false
		Try(TintAll)
	end)
end

local function HookQuestShared()
	if qsharedHooked then
		return
	end
	qsharedHooked = true
	for _, m in ipairs(QuestModules()) do
		for _, method in ipairs({ "Update", "LayoutContents", "OnBlockHeaderEnter", "OnBlockHeaderLeave" }) do
			if type(m[method]) == "function" then
				hooksecurefunc(m, method, function(_, block)
					if type(block) == "table" and block.HeaderText then
						Try(TintBlock, block)
					else
						QueueTint()
					end
				end)
			end
		end
	end
	if type(ObjectiveTracker_Update) == "function" then
		hooksecurefunc("ObjectiveTracker_Update", QueueTint)
	end
	local watch = CreateFrame("Frame")
	watch:RegisterEvent("GROUP_ROSTER_UPDATE")
	watch:RegisterEvent("QUEST_LOG_UPDATE")
	pcall(watch.RegisterEvent, watch, "UNIT_QUEST_LOG_CHANGED")
	watch:SetScript("OnEvent", QueueTint)
end

local function ApplyQuestShared()
	if On(VAR_QSHARED) then
		HookQuestShared()
	end
	TintAll()
end

-- for the page and the other UI Tweaks files
TW.ApplyTrackerMinTweak = ApplyTrackerMinTweak
TW.ApplyQuestShared = ApplyQuestShared
TW.VAR_QMIN = VAR_QMIN
TW.VAR_QSHARED = VAR_QSHARED
