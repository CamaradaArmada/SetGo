local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Quest filter button: next to the objective tracker's minimize button.
-- The tracker shows the quests being watched, so the filter changes which
-- are (C_QuestLog's own watch calls; Questie follows them). Zones are the
-- quest log's headers. Each click filters once: nothing follows the player.
--   Right click: the menu. All; Both, Completed or Not Completed; Current Zone or
--   one zone; Untrack High Level; Track Shared Quests. Each choice is kept
--   per character and applied at once.
--   Left click: applies the kept filter again (Current Zone after moving).
--   A zone with no quest in the log keeps the quests already tracked; high
--   level and Completed or Not Completed are skipped when they would leave
--   nothing to track. The tooltip shows the skipped parts in grey.
--------------------------------------------------------------------------------

local VAR_QFILTER = "SETGO_TWEAK_QUESTFILTER"
local qButton, qShare, qEmpty
local Q = C_QuestLog

-- { { zone, ids = { questID, ... }, levels, done } } in the log's order
local function QuestZones()
	local zones, current = {}, nil
	if not (Q and Q.GetNumQuestLogEntries and Q.GetInfo) then
		return zones
	end
	for i = 1, Q.GetNumQuestLogEntries() do
		local info = Q.GetInfo(i)
		if info then
			if info.isHeader then
				current = { zone = info.title, ids = {}, levels = {}, done = {} }
				zones[#zones + 1] = current
			elseif info.questID and not info.isHidden and current then
				local id = info.questID
				current.ids[#current.ids + 1] = id
				current.levels[id] = tonumber(info.level)
				local done = info.isComplete
				if Q.IsComplete then
					done = Try(Q.IsComplete, id)
				end
				current.done[id] = done and true or false
			end
		end
	end
	for i = #zones, 1, -1 do
		if #zones[i].ids == 0 then
			table.remove(zones, i)
		end
	end
	return zones
end

local function Watched(id)
	if Q.GetQuestWatchType then
		return Q.GetQuestWatchType(id) ~= nil
	end
	return Q.IsQuestWatched and Q.IsQuestWatched(id) or false
end

-- the zone's names to look for among the headers: the zone of the map you
-- are on, and the game's zone name
local function HereNames()
	local names = {}
	local add = function(n)
		if type(n) == "string" and n ~= "" then
			names[n] = true
		end
	end
	add(GetRealZoneText and GetRealZoneText())
	add(GetZoneText and GetZoneText())
	if C_Map and C_Map.GetBestMapForUnit then
		local id = C_Map.GetBestMapForUnit("player")
		local zoneType = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
		local guard = 0
		while id and guard < 10 do
			local info = C_Map.GetMapInfo(id)
			if not info then
				break
			end
			add(info.name)
			if info.mapType and info.mapType <= zoneType then
				break
			end
			id, guard = info.parentMapID, guard + 1
		end
	end
	return names
end

-- the kept filter: status (nil, "done", "open"), place (nil, "here" or a
-- zone), high, shared. Builds before 43 kept only a zone name.
local function Filter()
	local db = ns.charDB
	if not db then
		return {}
	end
	if type(db.questFilter) ~= "table" then
		local old = db.questFilter
		db.questFilter = { place = type(old) == "string" and old or nil }
	end
	return db.questFilter
end

local function InGroup()
	return IsInGroup and IsInGroup() or false
end

local function SharedWithGroup(id)
	if not (Q.IsUnitOnQuest and InGroup()) then
		return false
	end
	local raid = IsInRaid and IsInRaid()
	local n = raid and (GetNumGroupMembers and GetNumGroupMembers() or 0) or 4
	for i = 1, n do
		local unit = raid and ("raid" .. i) or ("party" .. i)
		if UnitExists(unit) and not UnitIsUnit(unit, "player") and Try(Q.IsUnitOnQuest, unit, id) then
			return true
		end
	end
	return false
end

-- quests 3 or more levels above yours (orange and red in the game)
local HIGH_LEVEL = 3

-- the parts skipped at the last apply (they left nothing to track)
local skipped = {}

-- Each click: first what to start from, then what to take out.
--   Start: the zone's quests; with no zone chosen, every quest; with a zone
--   that has none in the log, the quests already tracked (the zone is
--   skipped). The quests shared with the group join in.
--   Take out: high level (shared ones stay), then Completed or Not
--   Completed, each only if something is left; else it is skipped.
local filterWait

local function ApplyFilter()
	-- in combat the tracker's redraw, started from here, would read secret
	-- auras (Blizzard's scenario module): the filter waits for combat to end
	if InCombatLockdown() then
		if not filterWait then
			filterWait = CreateFrame("Frame")
			filterWait:SetScript("OnEvent", function(self)
				self:UnregisterAllEvents()
				Try(ApplyFilter)
			end)
		end
		filterWait:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end
	local f = Filter()
	local zones = QuestZones()
	local place = f.place
	if place == "here" then
		local names = HereNames()
		place = false -- no header for this zone
		for _, z in ipairs(zones) do
			if names[z.zone] then
				place = z.zone
				break
			end
		end
	elseif place then
		local found = false
		for _, z in ipairs(zones) do
			if z.zone == place then
				found = true
				break
			end
		end
		if not found then
			place = false
		end
	end
	skipped = {}
	if place == false then
		skipped.place = true
	end
	local me = UnitLevel("player") or 0
	-- every quest in the log: { id, level, done, shared }, and the start
	local all, keep = {}, {}
	for _, z in ipairs(zones) do
		for _, id in ipairs(z.ids) do
			local q = { id = id, level = z.levels[id], done = z.done[id] }
			q.shared = f.shared and SharedWithGroup(id) or false
			all[#all + 1] = q
			local start
			if place == nil then
				start = true
			elseif place == false then
				start = Watched(id)
			else
				start = z.zone == place
			end
			if start or q.shared then
				keep[#keep + 1] = q
			end
		end
	end
	if #keep == 0 then
		-- nothing to start from: the tracker stays as it was
		return
	end
	local function TakeOut(part, drop)
		local left = {}
		for _, q in ipairs(keep) do
			if not drop(q) then
				left[#left + 1] = q
			end
		end
		if #left > 0 then
			keep = left
		else
			skipped[part] = true
		end
	end
	if f.high then
		TakeOut("high", function(q)
			return not q.shared and q.level and q.level - me >= HIGH_LEVEL
		end)
	end
	if f.status == "done" then
		TakeOut("status", function(q)
			return not q.done
		end)
	elseif f.status == "open" then
		TakeOut("status", function(q)
			return q.done
		end)
	end
	local want = {}
	for _, q in ipairs(keep) do
		want[q.id] = true
	end
	for _, q in ipairs(all) do
		local on = Watched(q.id)
		if want[q.id] and not on then
			Try(Q.AddQuestWatch, q.id)
		elseif not want[q.id] and on then
			Try(Q.RemoveQuestWatch, q.id)
		end
	end
end

local function FilterText()
	local f = Filter()
	local parts = {}
	-- a part skipped at the last apply: in grey
	local function Add(text, part)
		if skipped[part] then
			text = "|cff999999" .. T.QFILTER_SKIPPED:format(text) .. "|r"
		end
		parts[#parts + 1] = text
	end
	if f.status == "done" then
		Add(T.QFILTER_DONE, "status")
	elseif f.status == "open" then
		Add(T.QFILTER_OPEN, "status")
	end
	if f.place == "here" then
		Add(T.QFILTER_HERE, "place")
	elseif f.place then
		Add(f.place, "place")
	end
	if #parts == 0 then
		parts[1] = T.QFILTER_ALL
	end
	if f.high then
		Add(T.QFILTER_HIGH, "high")
	end
	if f.shared then
		parts[#parts + 1] = T.QFILTER_SHARED
	end
	return table.concat(parts, ", ")
end

local function QFilterTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	GameTooltip:SetText(T.QFILTER_TITLE, 1, 1, 1)
	GameTooltip:AddLine(T.QFILTER_NOW:format(FilterText()), 1, 0.82, 0, true)
	GameTooltip:AddLine(T.QFILTER_HINT_APPLY, 0.8, 0.8, 0.8)
	GameTooltip:AddLine(T.QFILTER_HINT_MENU, 0.8, 0.8, 0.8)
	GameTooltip:Show()
end

-- the menu stays open, so several choices can be made in one go
local function MenuStay()
	return MenuResponse and MenuResponse.Refresh
end

local function Tip(desc, title, text)
	if desc and desc.SetTooltip then
		desc:SetTooltip(function(tooltip)
			GameTooltip_SetTitle(tooltip, title)
			GameTooltip_AddNormalLine(tooltip, text)
		end)
	end
end

local function QFilterMenu(self)
	if not (MenuUtil and MenuUtil.CreateContextMenu) then
		return
	end
	local Divider = function(root)
		if root.CreateDivider then
			root:CreateDivider()
		end
	end
	MenuUtil.CreateContextMenu(self, function(_, root)
		local f = Filter()
		-- choosing the one already chosen keeps it (All clears)
		local function Pick(key, value)
			return function()
				f[key] = value
				ApplyFilter()
				return MenuStay()
			end
		end
		root:CreateRadio(T.QFILTER_ALL, function()
			return f.status == nil and f.place == nil
		end, function()
			f.status, f.place = nil, nil
			ApplyFilter()
			return MenuStay()
		end)
		Divider(root)
		-- completed and not: clears the status and keeps the zone
		root:CreateRadio(T.QFILTER_BOTH, function()
			return f.status == nil
		end, Pick("status", nil))
		root:CreateRadio(T.QFILTER_DONE, function()
			return f.status == "done"
		end, Pick("status", "done"))
		root:CreateRadio(T.QFILTER_OPEN, function()
			return f.status == "open"
		end, Pick("status", "open"))
		Divider(root)
		-- every zone: clears the zone and keeps the status
		root:CreateRadio(T.QFILTER_ZONES, function()
			return f.place == nil
		end, Pick("place", nil))
		root:CreateRadio(T.QFILTER_HERE, function()
			return f.place == "here"
		end, Pick("place", "here"))
		for _, z in ipairs(QuestZones()) do
			root:CreateRadio(("%s (%d)"):format(z.zone, #z.ids), function()
				return f.place == z.zone
			end, Pick("place", z.zone))
		end
		Divider(root)
		local high = root:CreateCheckbox(T.QFILTER_HIGH, function()
			return f.high and true or false
		end, function()
			f.high = not f.high or nil
			ApplyFilter()
			return MenuStay()
		end)
		Tip(high, T.QFILTER_HIGH, T.QFILTER_HIGH_DESC)
		Divider(root)
		local shared = root:CreateCheckbox(T.QFILTER_SHARED, function()
			return f.shared and true or false
		end, function()
			f.shared = not f.shared or nil
			ApplyFilter()
			return MenuStay()
		end)
		Tip(shared, T.QFILTER_SHARED, T.QFILTER_SHARED_DESC)
		if shared and shared.SetEnabled and not Q.IsUnitOnQuest then
			shared:SetEnabled(false)
		end
	end)
end

-- the look: Blizzard's tracker filter button where the game has it, else
-- another of its filter pieces, else the minimap's tracking magnifier
local QFILTER_ATLASES = {
	{ "ui-questtrackerbutton-filter", "ui-questtrackerbutton-filter-pressed" },
	{ "questlog-icon-filter" },
	{ "Map-Filter-Button" },
}

local function MakeQFilterButton()
	local header = ObjectiveTrackerFrame and ObjectiveTrackerFrame.Header
	local minimize = header and header.MinimizeButton
	if qButton or not minimize then
		return qButton
	end
	local b = CreateFrame("Button", nil, header)
	local w, h = minimize:GetSize()
	b:SetSize(w or 16, h or 16)
	b:SetPoint("RIGHT", minimize, "LEFT", -2, 0)
	b:SetFrameLevel(minimize:GetFrameLevel())
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	local done = false
	for _, set in ipairs(QFILTER_ATLASES) do
		if Art.AtlasExists(set[1]) then
			b:SetNormalAtlas(set[1])
			if set[2] and Art.AtlasExists(set[2]) then
				b:SetPushedAtlas(set[2])
			end
			b:SetHighlightAtlas(set[1], "ADD")
			done = true
			break
		end
	end
	if not done then
		b:SetNormalTexture("Interface\\Minimap\\Tracking\\None")
		b:SetHighlightTexture("Interface\\Minimap\\Tracking\\None", "ADD")
	end
	b:SetScript("OnClick", function(self, button)
		if button == "RightButton" then
			QFilterMenu(self)
		else
			ApplyFilter()
		end
	end)
	b:SetScript("OnEnter", QFilterTooltip)
	b:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	b:Hide()
	qButton = b
	TW.qButton = b
	return b
end

--------------------------------------------------------------------------------
-- Share tracked quests: a button left of the filter, in a group. Shares each
-- tracked quest that can be shared and that someone in the group hasn't got,
-- one at a time: the next goes once everyone who lacked it has answered (the
-- game's own system messages: accepted, declined, busy...) or after 10
-- seconds. Busy: that quest again at the end, once. In combat the next one
-- waits for combat to end. While sharing, the button spins and its tooltip
-- shows the quest and each member's answer; a click stops.
--------------------------------------------------------------------------------

local QSHARE_ATLASES = { "socialqueuing-icon-group", "groupfinder-icon-friend", "UI-LFG-RoleIcon-Leader" }
local shareQueue, shareTicker = {}, nil

local function CanShare()
	return InGroup() and Q.SetSelectedQuest and QuestLogPushQuest and Q.IsPushableQuest and Q.IsUnitOnQuest
end

-- someone in the group hasn't got it
local function SomeoneLacks(id)
	local raid = IsInRaid and IsInRaid()
	local n = raid and (GetNumGroupMembers and GetNumGroupMembers() or 0) or 4
	for i = 1, n do
		local unit = raid and ("raid" .. i) or ("party" .. i)
		if UnitExists(unit) and not UnitIsUnit(unit, "player") and not Try(Q.IsUnitOnQuest, unit, id) then
			return true
		end
	end
	return false
end

local function ToShare()
	local list = {}
	if not CanShare() then
		return list
	end
	for _, z in ipairs(QuestZones()) do
		for _, id in ipairs(z.ids) do
			if Watched(id) and Try(Q.IsPushableQuest, id) and SomeoneLacks(id) then
				list[#list + 1] = id
			end
		end
	end
	return list
end

local SHARE_WAIT = 10
local share -- { queue, total, n, id, sentAt, members = { {name, state} }, retried, paused }
local shareTicker
local UpdateShareLook

-- the game's answers to a shared quest: its own strings, as patterns
local SHARE_ANSWERS = {
	{ "ERR_QUEST_PUSH_SUCCESS_S", "wait" },
	{ "ERR_QUEST_PUSH_ACCEPTED_S", "accepted" },
	{ "ERR_QUEST_PUSH_ONQUEST_S", "has" },
	{ "ERR_QUEST_PUSH_ALREADY_DONE_S", "has" },
	{ "ERR_QUEST_PUSH_DECLINED_S", "declined" },
	{ "ERR_QUEST_PUSH_BUSY_S", "busy" },
	{ "ERR_QUEST_PUSH_INVALID_S", "cant" },
	{ "ERR_QUEST_PUSH_INVALID2_S", "cant" },
	{ "ERR_QUEST_PUSH_LOG_FULL_S", "cant" },
	{ "ERR_QUEST_PUSH_TOO_FAR_S", "cant" },
	{ "ERR_QUEST_PUSH_NOT_IN_PARTY_S", "cant" },
	{ "ERR_QUEST_PUSH_DIFFERENTSERVERDAILY_S", "cant" },
	{ "ERR_QUEST_PUSH_TIMER_EXPIRED_S", "cant" },
	{ "ERR_QUEST_PUSH_NOT_ALLOWED_S", "cant" },
	{ "ERR_QUEST_PUSH_LOW_LEVEL_S", "cant" },
	{ "ERR_QUEST_PUSH_HIGH_LEVEL_S", "cant" },
	{ "ERR_QUEST_PUSH_CLASS_S", "cant" },
	{ "ERR_QUEST_PUSH_RACE_S", "cant" },
	{ "ERR_QUEST_PUSH_DEAD_S", "cant" },
	{ "ERR_QUEST_PUSH_EXPANSION_S", "cant" },
	{ "ERR_QUEST_PUSH_NEW_PLAYER_EXPERIENCE_S", "cant" },
}
local sharePatterns

local function SharePatterns()
	if sharePatterns then
		return sharePatterns
	end
	sharePatterns = {}
	for _, a in ipairs(SHARE_ANSWERS) do
		local text = _G[a[1]]
		if type(text) == "string" and text:find("%%s") then
			local pattern = "^" .. text:gsub("([%(%)%.%+%-%*%?%[%]%^%$%%])", "%%%1"):gsub("%%%%s", "(.+)") .. "$"
			sharePatterns[#sharePatterns + 1] = { pattern, a[2] }
		end
	end
	return sharePatterns
end

local SHARE_LOOK = {
	has = { "QSHARE_HAS", 0.3, 0.9, 0.3 },
	accepted = { "QSHARE_ACCEPTED", 0.3, 0.9, 0.3 },
	declined = { "QSHARE_DECLINED", 1, 0.3, 0.3 },
	cant = { "QSHARE_CANT", 1, 0.3, 0.3 },
	busy = { "QSHARE_BUSY", 1, 0.82, 0 },
	wait = { "QSHARE_WAIT", 0.6, 0.6, 0.6 },
	noanswer = { "QSHARE_NOANSWER", 0.6, 0.6, 0.6 },
}

local function GroupUnits()
	local list = {}
	local raid = IsInRaid and IsInRaid()
	local n = raid and (GetNumGroupMembers and GetNumGroupMembers() or 0) or 4
	for i = 1, n do
		local unit = raid and ("raid" .. i) or ("party" .. i)
		if UnitExists(unit) and not UnitIsUnit(unit, "player") then
			list[#list + 1] = unit
		end
	end
	return list
end

local function StopSharing()
	share = nil
	if shareTicker then
		shareTicker:Cancel()
		shareTicker = nil
	end
	if UpdateShareLook then
		UpdateShareLook()
	end
end

-- the next quest in the queue, to everyone who lacks it
local function ShareNext()
	if not share then
		return
	end
	if InCombatLockdown() then
		share.paused = true
		return
	end
	share.paused = nil
	while true do
		local id = table.remove(share.queue, 1)
		if not id then
			StopSharing()
			return
		end
		local members, lacking = {}, false
		for _, unit in ipairs(GroupUnits()) do
			local has = Try(Q.IsUnitOnQuest, unit, id) and true or false
			members[#members + 1] = { name = UnitName(unit) or "?", state = has and "has" or "wait" }
			lacking = lacking or not has
		end
		share.n = share.n + 1
		if lacking then
			share.id, share.members, share.sentAt = id, members, GetTime()
			Try(Q.SetSelectedQuest, id)
			Try(QuestLogPushQuest)
			return
		end
	end
end

-- every half second: on to the next one once nobody is waiting, or after
-- SHARE_WAIT seconds
local function ShareStep()
	if not share then
		return
	end
	if share.paused or not share.id then
		ShareNext()
	else
		local waiting = false
		for _, m in ipairs(share.members) do
			if m.state == "wait" then
				waiting = true
			end
		end
		if not waiting or GetTime() - share.sentAt > SHARE_WAIT then
			for _, m in ipairs(share.members) do
				if m.state == "wait" then
					m.state = "noanswer"
				end
			end
			share.id = nil
			ShareNext()
		end
	end
	if UpdateShareLook then
		UpdateShareLook()
	end
end

-- an answer in the system messages
local function ShareAnswer(msg)
	if not (share and share.id and type(msg) == "string") then
		return
	end
	for _, p in ipairs(SharePatterns()) do
		local who = msg:match(p[1])
		if who then
			who = who:gsub("%-.*", "")
			for _, m in ipairs(share.members) do
				if m.name == who then
					-- "sharing with" only marks the ones still waiting
					if p[2] ~= "wait" or m.state == "wait" then
						m.state = p[2]
					end
					if p[2] == "busy" and not share.retried[share.id] then
						share.retried[share.id] = true
						share.queue[#share.queue + 1] = share.id
						share.total = share.total + 1
					end
				end
			end
			if UpdateShareLook then
				UpdateShareLook()
			end
			return
		end
	end
end

local shareWatch

local function ShareTracked()
	if share then
		StopSharing()
		return
	end
	local queue = ToShare()
	if #queue == 0 then
		return
	end
	share = { queue = queue, total = #queue, n = 0, retried = {} }
	if not shareWatch then
		shareWatch = CreateFrame("Frame")
		shareWatch:SetScript("OnEvent", function(_, _, msg)
			Try(ShareAnswer, msg)
		end)
	end
	shareWatch:RegisterEvent("CHAT_MSG_SYSTEM")
	ShareNext()
	shareTicker = shareTicker or C_Timer.NewTicker(0.5, function()
		Try(ShareStep)
	end)
	UpdateShareLook()
end

local function QShareTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	GameTooltip:SetText(T.QSHARE_TITLE, 1, 1, 1)
	if share then
		if share.id then
			local title = Q.GetTitleForQuestID and Q.GetTitleForQuestID(share.id) or tostring(share.id)
			GameTooltip:AddLine(T.QSHARE_NOW:format(title, share.n, share.total), 1, 0.82, 0)
			for _, m in ipairs(share.members or {}) do
				local look = SHARE_LOOK[m.state] or SHARE_LOOK.wait
				GameTooltip:AddDoubleLine(m.name, T[look[1]], 1, 1, 1, look[2], look[3], look[4])
			end
		end
		if share.paused then
			GameTooltip:AddLine(T.QSHARE_PAUSED, 1, 0.5, 0.25)
		end
		GameTooltip:AddLine(T.QSHARE_STOP, 0.8, 0.8, 0.8)
	else
		local n = #ToShare()
		if n > 0 then
			GameTooltip:AddLine(T.QSHARE_COUNT:format(n), 0.8, 0.8, 0.8)
		else
			GameTooltip:AddLine(T.QSHARE_NONE, 0.6, 0.6, 0.6, true)
		end
	end
	GameTooltip:Show()
end

-- the button while sharing: a spinning wheel in place of its icon (still,
-- and grey, while paused); the tooltip kept up to date
function UpdateShareLook()
	local b = qShare
	if not b then
		return
	end
	local on = share ~= nil
	local normal = b:GetNormalTexture()
	if normal then
		normal:SetAlpha(on and 0 or 1)
	end
	if b.spin then
		b.spin:SetShown(on)
		b.spin:SetDesaturated(on and share.paused and true or false)
		if on and not share.paused then
			if not b.spinAnim:IsPlaying() then
				b.spinAnim:Play()
			end
		else
			b.spinAnim:Stop()
		end
	end
	if not on and shareWatch then
		shareWatch:UnregisterEvent("CHAT_MSG_SYSTEM")
	end
	if GameTooltip:IsOwned(b) then
		QShareTooltip(b)
	end
end

local function MakeQShareButton()
	if qShare or not qButton then
		return qShare
	end
	local b = CreateFrame("Button", nil, qButton:GetParent())
	b:SetSize(qButton:GetSize())
	b:SetPoint("RIGHT", qButton, "LEFT", -2, 0)
	b:SetFrameLevel(qButton:GetFrameLevel())
	local done = false
	for _, atlas in ipairs(QSHARE_ATLASES) do
		if Art.AtlasExists(atlas) then
			b:SetNormalAtlas(atlas)
			b:SetHighlightAtlas(atlas, "ADD")
			done = true
			break
		end
	end
	if not done then
		b:SetNormalTexture("Interface\\FriendsFrame\\UI-Toast-FriendOnlineIcon")
		b:SetHighlightTexture("Interface\\FriendsFrame\\UI-Toast-FriendOnlineIcon", "ADD")
	end
	-- the wheel while sharing
	local spin = b:CreateTexture(nil, "OVERLAY")
	spin:SetAllPoints()
	-- the first spinner this client has (the queue's, then the auction
	-- house's), else the old refresh arrow
	local spinAtlas
	for _, atlas in ipairs({ "plunderstorm-glues-queue-pending-spinner-back", "auctionhouse-ui-loadingspinner" }) do
		if Art.AtlasExists(atlas) then
			spinAtlas = atlas
			break
		end
	end
	if spinAtlas then
		spin:SetAtlas(spinAtlas)
	else
		spin:SetTexture("Interface\\Buttons\\UI-RefreshButton")
	end
	spin:Hide()
	local anim = spin:CreateAnimationGroup()
	local rot = anim:CreateAnimation("Rotation")
	rot:SetDegrees(-360)
	rot:SetDuration(1)
	anim:SetLooping("REPEAT")
	b.spin, b.spinAnim = spin, anim
	b:SetScript("OnClick", function(self)
		ShareTracked()
		if GameTooltip:IsOwned(self) then
			QShareTooltip(self)
		end
	end)
	b:SetScript("OnEnter", QShareTooltip)
	b:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	b:Hide()
	qShare = b
	TW.qShare = b
	return b
end

--------------------------------------------------------------------------------
-- The filter while the tracker is empty: Blizzard hides the whole tracker,
-- the filter with it. A button of our own, on UIParent, where the filter
-- was (kept as an offset from the tracker's top right, which holds its place
-- while hidden): only the filter's shape, white, with a light shadow.
--------------------------------------------------------------------------------

local EMPTY_ATLASES = { "questlog-icon-filter", "Map-Filter-Button", "ui-questtrackerbutton-filter" }
local emptyAt = { x = -38, y = -14 }

-- where the filter is now, from the tracker's top right
local function KeepFilterPlace()
	local t = ObjectiveTrackerFrame
	if not (qButton and qButton:IsVisible() and t) then
		return
	end
	local bx, by = qButton:GetCenter()
	local right, top = t:GetRight(), t:GetTop()
	if not (bx and right) then
		return
	end
	local bs, ts = qButton:GetEffectiveScale(), t:GetEffectiveScale()
	emptyAt.x = (bx * bs - right * ts) / ts
	emptyAt.y = (by * bs - top * ts) / ts
end

-- no quest tracked, and the tracker (or its header) not showing: clients
-- differ in which one they hide
local function TrackerEmpty()
	local t = ObjectiveTrackerFrame
	if not t then
		return false
	end
	local n = Q.GetNumQuestWatches and Q.GetNumQuestWatches() or 0
	if n > 0 then
		return false
	end
	return not t:IsVisible() or not (t.Header and t.Header:IsVisible())
end

local function PlaceEmpty()
	local b, t = qEmpty, ObjectiveTrackerFrame
	if not (b and t) then
		return
	end
	local show = On(VAR_QFILTER) and TrackerEmpty()
	if show then
		-- the tracker's own scale, so the offset holds
		b:SetScale(t:GetEffectiveScale() / UIParent:GetEffectiveScale())
		b:ClearAllPoints()
		b:SetPoint("CENTER", t, "TOPRIGHT", emptyAt.x, emptyAt.y)
	end
	b:SetShown(show)
end

local function MakeQEmptyButton()
	if qEmpty or not ObjectiveTrackerFrame then
		return qEmpty
	end
	local b = CreateFrame("Button", nil, UIParent)
	local w, h = 16, 16
	if qButton then
		w, h = qButton:GetSize()
	end
	b:SetSize(w, h)
	b:SetFrameStrata("LOW")
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	local atlas
	for _, a in ipairs(EMPTY_ATLASES) do
		if Art.AtlasExists(a) then
			atlas = a
			break
		end
	end
	local function Shape(layer, sub)
		local t = b:CreateTexture(nil, layer, nil, sub)
		if atlas then
			t:SetAtlas(atlas)
		else
			t:SetTexture("Interface\\Minimap\\Tracking\\None")
		end
		t:SetDesaturated(true)
		return t
	end
	b.shadow = Shape("BACKGROUND", 0)
	b.shadow:SetPoint("TOPLEFT", 1, -1)
	b.shadow:SetPoint("BOTTOMRIGHT", 1, -1)
	b.shadow:SetVertexColor(0, 0, 0, 0.7)
	b.shape = Shape("ARTWORK", 0)
	b.shape:SetAllPoints()
	b.shape:SetVertexColor(1, 1, 1, 0.9)
	b:SetScript("OnEnter", function(self)
		self.shape:SetVertexColor(1, 1, 1, 1)
		QFilterTooltip(self)
	end)
	b:SetScript("OnLeave", function(self)
		self.shape:SetVertexColor(1, 1, 1, 0.9)
		GameTooltip:Hide()
	end)
	b:SetScript("OnClick", function(self, button)
		if button == "RightButton" then
			QFilterMenu(self)
		else
			ApplyFilter()
		end
	end)
	b:Hide()
	qEmpty = b
	return b
end

local qHooked = false

local function UpdateQButtons()
	local on = On(VAR_QFILTER)
	if qButton then
		qButton:SetShown(on)
	end
	if qShare then
		qShare:SetShown(on and CanShare() and true or false)
	end
	KeepFilterPlace()
	PlaceEmpty()
end

local function ApplyQuestFilter()
	if not On(VAR_QFILTER) and not qButton then
		return
	end
	MakeQFilterButton()
	MakeQShareButton()
	MakeQEmptyButton()
	if not qHooked and ObjectiveTrackerFrame then
		qHooked = true
		ObjectiveTrackerFrame:HookScript("OnShow", function()
			Try(UpdateQButtons)
		end)
		ObjectiveTrackerFrame:HookScript("OnHide", function()
			Try(UpdateQButtons)
		end)
		local header = ObjectiveTrackerFrame.Header
		if header then
			header:HookScript("OnShow", function()
				Try(UpdateQButtons)
			end)
			header:HookScript("OnHide", function()
				Try(UpdateQButtons)
			end)
		end
		local watch = CreateFrame("Frame")
		watch:RegisterEvent("GROUP_ROSTER_UPDATE")
		watch:RegisterEvent("PLAYER_ENTERING_WORLD")
		pcall(watch.RegisterEvent, watch, "QUEST_WATCH_LIST_CHANGED")
		watch:SetScript("OnEvent", function()
			C_Timer.After(0, function()
				Try(UpdateQButtons)
			end)
		end)
	end
	UpdateQButtons()
end

-- for the page and the other UI Tweaks files
TW.ApplyQuestFilter = ApplyQuestFilter
TW.VAR_QFILTER = VAR_QFILTER
TW.SharedWithGroup = SharedWithGroup
