local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Hidden Buffs Icon: while the buff frame's arrow is collapsed, an icon on
-- the outer side of the arrow, with the number of buffs it hides (Blizzard's
-- rule: no duration, or more than BUFF_DURATION_WARNING_TIME left; weapon
-- enchants too), drawn as Cataclysm's consolidated buffs. The tooltip lists
-- them. Only a frame of ours anchored to the arrow, and hooks after
-- Blizzard's own updates: the buff frame isn't touched (its right click to
-- cancel a buff stays Blizzard's).
--------------------------------------------------------------------------------

local VAR_HIDDEN_BUFFS = "SETGO_TWEAK_HIDDENBUFFS"
local hbIcon, hbHooked

local function LongTime(left)
	return left == nil or left > (BUFF_DURATION_WARNING_TIME or 60)
end

local function TimeText(left)
	if not left then
		return ""
	end
	if left >= 3600 then
		return ("%dh"):format(math.floor(left / 3600 + 0.5))
	elseif left >= 60 then
		return ("%dm"):format(math.floor(left / 60 + 0.5))
	end
	return ("%ds"):format(math.floor(left))
end

-- { { name, icon, left } } of the buffs the arrow hides. In combat the game
-- keeps the auras secret from addons: the list read before combat stands
-- (its times counted on), and is read again when combat ends.
local lastHidden, lastHiddenAt = {}, 0

local function ReadHiddenBuffs()
	local list = {}
	local now = GetTime()
	-- weapon enchants, as Blizzard counts them
	if GetWeaponEnchantInfo then
		local info = { GetWeaponEnchantInfo() }
		local slots = { { info[1], info[2], 16 }, { info[5], info[6], 17 }, { info[9], info[10], 18 } }
		for _, e in ipairs(slots) do
			if e[1] and e[2] then
				local left = e[2] / 1000
				if LongTime(left) then
					local link = GetInventoryItemLink("player", e[3])
					list[#list + 1] = {
						name = link and link:match("%[(.-)%]") or "?",
						icon = GetInventoryItemTexture("player", e[3]),
						left = left,
					}
				end
			end
		end
	end
	for i = 1, 40 do
		local name, icon, duration, expiration
		if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
			local a = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
			if a then
				name, icon, duration, expiration = a.name, a.icon, a.duration, a.expirationTime
			end
		elseif UnitBuff then
			local _
			name, icon, _, _, duration, expiration = UnitBuff("player", i)
		end
		if not name then
			break
		end
		local left = (duration and duration > 0 and expiration and expiration > 0) and (expiration - now) or nil
		if LongTime(left) then
			list[#list + 1] = { name = name, icon = icon, left = left }
		end
	end
	return list
end

local function HiddenBuffs()
	if not InCombatLockdown() then
		local ok, list = pcall(ReadHiddenBuffs)
		if ok and list then
			lastHidden, lastHiddenAt = list, GetTime()
			return list
		end
	end
	local gone = GetTime() - lastHiddenAt
	local list = {}
	for _, b in ipairs(lastHidden) do
		local left = b.left and (b.left - gone) or nil
		if not b.left or left > 0 then
			list[#list + 1] = { name = b.name, icon = b.icon, left = left }
		end
	end
	return list
end

local function Collapsed()
	local f = BuffFrame
	local arrow = f and f.CollapseAndExpandButton
	if not (arrow and arrow:IsShown()) then
		return false
	end
	if f.isExpanded ~= nil then
		return not f.isExpanded
	end
	return arrow.GetChecked and not arrow:GetChecked()
end

local function HiddenBuffsTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
	GameTooltip:SetText(T.HIDDEN_BUFFS_TITLE, 1, 1, 1)
	for _, b in ipairs(HiddenBuffs()) do
		GameTooltip:AddDoubleLine(("|T%s:16:16:0:0:64:64:5:59:5:59|t %s"):format(tostring(b.icon or 134400), b.name),
			TimeText(b.left), 1, 0.82, 0, 0.8, 0.8, 0.8)
	end
	GameTooltip:AddLine(T.HIDDEN_BUFFS_HINT, 0.6, 0.6, 0.6)
	GameTooltip:Show()
end

local function PlaceHiddenBuffs()
	local f = BuffFrame
	local arrow = f and f.CollapseAndExpandButton
	local box = f and f.AuraContainer
	if not (hbIcon and arrow) then
		return
	end
	local size = 30
	local first = f.auraFrames and f.auraFrames[1]
	if first and first.GetWidth and first:GetWidth() > 0 then
		size = first:GetWidth()
	end
	hbIcon:SetSize(size, size)
	hbIcon:SetScale((box and box.iconScale) or 1)
	hbIcon:ClearAllPoints()
	-- on the side of the arrow away from the buffs
	local horizontal = not (box and box.isHorizontal == false)
	if horizontal then
		if box and box.addIconsToRight then
			hbIcon:SetPoint("RIGHT", arrow, "LEFT", -2, 0)
		else
			hbIcon:SetPoint("LEFT", arrow, "RIGHT", 2, 0)
		end
	else
		if box and box.addIconsToTop then
			hbIcon:SetPoint("TOP", arrow, "BOTTOM", 0, -2)
		else
			hbIcon:SetPoint("BOTTOM", arrow, "TOP", 0, 2)
		end
	end
end

local function UpdateHiddenBuffs()
	if not hbIcon then
		return
	end
	local n = 0
	if On(VAR_HIDDEN_BUFFS) and Collapsed() then
		n = #HiddenBuffs()
	end
	if n > 0 then
		hbIcon.count:SetText(n)
		PlaceHiddenBuffs()
		hbIcon:Show()
		if GameTooltip:IsOwned(hbIcon) then
			HiddenBuffsTooltip(hbIcon)
		end
	else
		hbIcon:Hide()
	end
end

local function MakeHiddenBuffs()
	if hbIcon or not (BuffFrame and BuffFrame.CollapseAndExpandButton) then
		return hbIcon
	end
	local b = CreateFrame("Frame", nil, BuffFrame)
	b:SetFrameLevel(BuffFrame.CollapseAndExpandButton:GetFrameLevel() + 1)
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetAllPoints()
	b.icon:SetTexture("Interface\\Buttons\\BuffConsolidation")
	b.icon:SetTexCoord(0.109375, 0.390625, 0.21875, 0.78125)
	b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
	b.count:SetPoint("BOTTOMRIGHT", -1, 1)
	b:EnableMouse(true)
	b:SetScript("OnEnter", HiddenBuffsTooltip)
	b:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	-- the times in the tooltip, once a second while it shows
	local wait = 0
	b:SetScript("OnUpdate", function(self, elapsed)
		wait = wait - elapsed
		if wait <= 0 then
			wait = 1
			if GameTooltip:IsOwned(self) then
				HiddenBuffsTooltip(self)
			end
		end
	end)
	b:Hide()
	hbIcon = b
	return b
end

local function ApplyHiddenBuffs()
	if not On(VAR_HIDDEN_BUFFS) and not hbIcon then
		return
	end
	if MakeHiddenBuffs() and not hbHooked then
		hbHooked = true
		for _, method in ipairs({ "Update", "UpdateAuraButtons", "SetBuffsExpandedState", "UpdateAuraContainerAnchor" }) do
			if type(BuffFrame[method]) == "function" then
				hooksecurefunc(BuffFrame, method, function()
					Try(UpdateHiddenBuffs)
				end)
			end
		end
		local watch = CreateFrame("Frame")
		watch:RegisterUnitEvent("UNIT_AURA", "player")
		watch:RegisterEvent("PLAYER_REGEN_ENABLED")
		watch:SetScript("OnEvent", function()
			Try(UpdateHiddenBuffs)
		end)
	end
	UpdateHiddenBuffs()
end

-- for the page and the other UI Tweaks files
TW.ApplyHiddenBuffs = ApplyHiddenBuffs
TW.VAR_HIDDEN_BUFFS = VAR_HIDDEN_BUFFS
