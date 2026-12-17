local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Open All Bags with Right Click: an invisible secure button over the
-- backpack button. Blizzard's bag windows opened from addon code are
-- tainted, and using an item from them is then blocked (UseContainerItem),
-- so the bags are opened by the game's secure code instead:
--   left click: clicks the backpack button itself (Blizzard's own click);
--   right click: a macro of /click on the backpack and each bag button
--   (Blizzard's own clicks, so the windows stay clean): each one opens or
--   closes; an item on the cursor goes into the backpack.
-- Items dropped on it go to the backpack button. Shown and hidden only out
-- of combat (it is protected).
--------------------------------------------------------------------------------

local VAR_BAGS = "SETGO_TWEAK_BAGS_ALL"
local bagButton
-- each bag button clicked in turn (/click is Blizzard's own, secure; /run
-- would mark the bag windows as an addon's): each bag opens or closes
local function BagsMacro()
	local lines = { "/click MainMenuBarBackpackButton" }
	for i = 0, 3 do
		local name = "CharacterBag" .. i .. "Slot"
		if _G[name] then
			lines[#lines + 1] = "/click " .. name
		end
	end
	if _G.CharacterReagentBag0Slot then
		lines[#lines + 1] = "/click CharacterReagentBag0Slot"
	end
	return table.concat(lines, "\n")
end

local function MakeBagButton()
	local pack = MainMenuBarBackpackButton
	if bagButton or not pack then
		return bagButton
	end
	local b = CreateFrame("Button", nil, pack, "SecureActionButtonTemplate")
	b:SetAllPoints(pack)
	b:SetFrameLevel(pack:GetFrameLevel() + 5)
	b:RegisterForClicks("AnyUp", "AnyDown")
	b:SetAttribute("useOnKeyDown", false)
	b:SetAttribute("type1", "click")
	b:SetAttribute("clickbutton1", pack)
	b:SetAttribute("type2", "macro")
	b:SetAttribute("macrotext2", BagsMacro())
	-- the backpack's own tooltip, highlight and drop
	b:SetScript("OnEnter", function()
		pack:LockHighlight()
		local enter = pack:GetScript("OnEnter")
		if enter then
			Try(enter, pack)
		end
	end)
	b:SetScript("OnLeave", function()
		pack:UnlockHighlight()
		local leave = pack:GetScript("OnLeave")
		if leave then
			Try(leave, pack)
		end
	end)
	b:SetScript("OnReceiveDrag", function()
		if GetCursorInfo() then
			Try(PutItemInBackpack)
		end
	end)
	b:Hide()
	bagButton = b
	return b
end

local function ApplyBags()
	if not On(VAR_BAGS) and not bagButton then
		return
	end
	if InCombatLockdown() then
		TW.pendingCombat = true
		return
	end
	local b = MakeBagButton()
	if b then
		b:SetShown(On(VAR_BAGS))
	end
end

-- for the page and the other UI Tweaks files
TW.ApplyBags = ApplyBags
TW.VAR_BAGS = VAR_BAGS
