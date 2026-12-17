local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Damage Meter Reset Button: on Blizzard's damage meter (its main window),
-- next to the session menu, a button that clears every session through the
-- game's own C_DamageMeter.ResetAllCombatSessions. The window loads on
-- demand: placed when Blizzard_DamageMeter loads.
--------------------------------------------------------------------------------

local VAR_DMRESET = "SETGO_TWEAK_DMRESET"
local dmButton

local function DMWindow()
	local dm = DamageMeter
	if not (dm and dm.GetPrimarySessionWindow) then
		return nil
	end
	local ok, w = pcall(dm.GetPrimarySessionWindow, dm)
	return ok and w or nil
end

local function DMResetTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_TOP")
	GameTooltip:SetText(T.DMRESET_TITLE, 1, 1, 1)
	GameTooltip:AddLine(T.DMRESET_HINT, 0.8, 0.8, 0.8, true)
	GameTooltip:Show()
end

local function MakeDMReset()
	if dmButton then
		return dmButton
	end
	local w = DMWindow()
	local menu = w and w.GetSessionDropdown and w:GetSessionDropdown()
	if not menu then
		return nil
	end
	local b = CreateFrame("Button", nil, w)
	-- the same size as the session button next to it, and its very face:
	-- each of its textures copied (atlas or file, colour, size and place),
	-- except the highlight
	b:SetSize(menu:GetSize())
	b:SetPoint("RIGHT", menu, "LEFT", -10, 0)
	b:SetFrameLevel(menu:GetFrameLevel())
	local mx, my = menu:GetCenter()
	local faces = {}
	for _, r in ipairs({ menu:GetRegions() }) do
		-- only what covers the button (its face), not a small icon on it
		local big = r.GetWidth and r:GetWidth() >= 0.8 * (menu:GetWidth() or 0)
		if r.IsObjectType and r:IsObjectType("Texture") and r:IsShown() and big and r:GetDrawLayer() ~= "HIGHLIGHT" then
			local layer, sub = r:GetDrawLayer()
			local t = b:CreateTexture(nil, layer, nil, sub)
			local atlas = r.GetAtlas and r:GetAtlas()
			if atlas and atlas ~= "" then
				t:SetAtlas(atlas)
			else
				t:SetTexture(r:GetTexture())
				t:SetTexCoord(r:GetTexCoord())
			end
			t:SetVertexColor(r:GetVertexColor())
			t:SetSize(r:GetSize())
			local rx, ry = r:GetCenter()
			if rx and mx then
				t:SetPoint("CENTER", b, "CENTER", rx - mx, ry - my)
			else
				t:SetAllPoints()
			end
			faces[#faces + 1] = t
		end
	end
	local h = math.min(b:GetWidth(), b:GetHeight())
	b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	-- the round arrow on it
	local glyph = b:CreateTexture(nil, "OVERLAY", nil, 7)
	glyph:SetPoint("CENTER")
	glyph:SetSize(h * 0.7, h * 0.7)
	glyph:SetTexture("Interface\\Buttons\\UI-RefreshButton")
	local up, over, down
	local face = { SetAtlas = function() end }
	b:SetScript("OnEnter", function(self)
		if over then
			face:SetAtlas(over)
		end
		DMResetTooltip(self)
	end)
	b:SetScript("OnLeave", function()
		if up then
			face:SetAtlas(up)
		end
		GameTooltip:Hide()
	end)
	b:SetScript("OnMouseDown", function()
		if down then
			face:SetAtlas(down)
		end
		glyph:SetPoint("CENTER", 1, -1)
	end)
	b:SetScript("OnMouseUp", function(self)
		local atlas = (self:IsMouseOver() and over) or up
		if atlas then
			face:SetAtlas(atlas)
		end
		glyph:SetPoint("CENTER")
	end)
	b:SetScript("OnClick", function()
		if C_DamageMeter and C_DamageMeter.ResetAllCombatSessions then
			Try(C_DamageMeter.ResetAllCombatSessions)
		end
	end)
	dmButton = b
	return b
end

local dmWatch

local function ApplyDMReset()
	local on = On(VAR_DMRESET)
	if on and not dmButton then
		MakeDMReset()
		-- the window not there yet: when Blizzard's damage meter loads
		if not dmButton and not dmWatch then
			dmWatch = CreateFrame("Frame")
			dmWatch:RegisterEvent("ADDON_LOADED")
			dmWatch:RegisterEvent("PLAYER_ENTERING_WORLD")
			dmWatch:SetScript("OnEvent", function(self)
				C_Timer.After(0, function()
					if On(VAR_DMRESET) and Try(MakeDMReset) then
						self:UnregisterAllEvents()
					end
				end)
			end)
		end
	end
	if dmButton then
		dmButton:SetShown(on)
	end
end

-- for the page and the other UI Tweaks files
TW.ApplyDMReset = ApplyDMReset
TW.VAR_DMRESET = VAR_DMRESET
