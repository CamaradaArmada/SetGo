local _, ns = ...
local L, Try, Art = ns.L, ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Game menu (the micro menu: Character, Professions...), kept per Edit Mode
-- layout:
--   default: as Blizzard has it
--   simple:  without the bar's frame and background
--   mono, color: as simple, and each button shows the gamepad menu's icon
--     instead of its art: "-disabled" (grey) or "-down" (in colour), and the
--     plain one while the mouse is over it. A button with no such icon keeps
--     its art (in grey, in mono).
-- Blizzard's textures only lose their alpha (and colour), so default puts
-- back what they had. (no new locals in the main chunk: Lua's 200 limit)
--------------------------------------------------------------------------------

ns.ApplyMicroMenu = (function()
	local VAR = "SETGO_TWEAK_MICROMENU"
	-- the button's name: the icon (gamepad-radial-icon-<name>)
	local ICONS = {
		CharacterMicroButton = "character",
		ProfessionMicroButton = "professions",
		PlayerSpellsMicroButton = "talents",
		TalentMicroButton = "talents",
		SpellbookMicroButton = "spellbook",
		QuestLogMicroButton = "quests",
		GuildMicroButton = "guildcommunities-guildcolor",
		LFDMicroButton = "groupfinder",
		CollectionsMicroButton = "collections",
		StoreMicroButton = "shop",
		MainMenuMicroButton = "gamemenu",
	}
	local hidden = {} -- texture or frame = alpha it had
	local greyed = {} -- texture = true (desaturated by us)
	local icons = {} -- button = our icon texture
	local hooked = {} -- button = true
	local mode = "default"
	local updateHooked

	-- hidden stays hidden: Blizzard may give the art its alpha back (the
	-- quest log's and the shop's do), so that is undone while we hide it
	local alphaHooked, settingAlpha = {}, false
	local function Hide(obj)
		if not (obj and obj.SetAlpha) then
			return
		end
		if hidden[obj] == nil then
			hidden[obj] = obj:GetAlpha()
		end
		settingAlpha = true
		obj:SetAlpha(0)
		settingAlpha = false
		if not alphaHooked[obj] then
			alphaHooked[obj] = true
			hooksecurefunc(obj, "SetAlpha", function(self)
				if not settingAlpha and hidden[self] ~= nil then
					settingAlpha = true
					self:SetAlpha(0)
					settingAlpha = false
				end
			end)
		end
	end
	local function Grey(tex)
		if tex and tex.SetDesaturated and not greyed[tex] then
			greyed[tex] = true
			tex:SetDesaturated(true)
		end
	end
	local function Buttons()
		local list, seen = {}, {}
		local menu = _G.MicroMenu
		for _, b in ipairs(menu and { menu:GetChildren() } or {}) do
			if b.IsObjectType and b:IsObjectType("Button") and not seen[b] then
				seen[b] = true
				list[#list + 1] = b
			end
		end
		return list
	end
	-- the icon's name for a button: by its exact name, or else by a word in
	-- it (this client's buttons may be named differently)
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
	local function NameOf(b)
		local name = b:GetName() or ""
		if ICONS[name] then
			return ICONS[name]
		end
		name = name:lower()
		for _, w in ipairs(WORDS) do
			if name:find(w[1], 1, true) then
				return w[2]
			end
		end
	end
	-- the atlas for a state ("disabled", "down", nil: the plain one), or
	-- another of the same icon if that one is missing
	local function IconOf(b, state)
		local name = NameOf(b)
		if not name then
			return
		end
		local base = "gamepad-radial-icon-" .. name
		local tries = { state and (base .. "-" .. state) or base, base, base .. "-down", base .. "-disabled" }
		for _, atlas in ipairs(tries) do
			if Art.AtlasExists(atlas) then
				return atlas
			end
		end
	end
	local over = {} -- button = true while the mouse is over it
	-- our icon for the button's state now
	local function Paint(b)
		local tex = icons[b]
		if not tex or (mode ~= "mono" and mode ~= "color") or not IconOf(b) then
			return
		end
		local state -- nil: the plain one, while the mouse is over it
		if not (over[b] and b:IsEnabled()) then
			state = (mode == "mono" or not b:IsEnabled()) and "disabled" or "down"
		end
		local atlas = IconOf(b, state)
		if atlas then
			tex:SetAtlas(atlas)
		end
		-- fits in the button, with the atlas's own proportions
		local box = math.min(b:GetWidth(), b:GetHeight())
		local info = atlas and C_Texture.GetAtlasInfo(atlas)
		local w, h = info and info.width or 1, info and info.height or 1
		if w <= 0 or h <= 0 then
			w, h = 1, 1
		end
		local k = box / math.max(w, h)
		tex:SetSize(w * k, h * k)
		-- 0.5: as Blizzard's disabled buttons (the Esc menu open); also,
		-- with the fade on, while the mouse is elsewhere
		local dim = not b:IsEnabled() or (not over[b] and On("SETGO_TWEAK_MICROFADE"))
		tex:SetAlpha(dim and 0.5 or 1)
		tex:Show()
	end
	-- more room between the buttons, set with the page's slider: pixels
	-- added to Blizzard's padding (-5: they overlap). Default gets
	-- Blizzard's back.
	local PAD_VAR = "SETGO_TWEAK_MICROPAD"
	local PAD_DEFAULT = 7
	local padWas, padNow, padHooked
	local function SetPadding(menu, extra)
		if not (menu and type(menu.childXPadding) == "number" and menu.Layout) then
			return
		end
		if extra then
			if padWas == nil then
				padWas = menu.childXPadding
			end
			padNow = padWas + extra
			if menu.childXPadding ~= padNow then
				menu.childXPadding = padNow
				menu:Layout()
			end
			if not padHooked then
				padHooked = true
				-- Blizzard laying it out again with its own padding
				hooksecurefunc(menu, "Layout", function(self)
					if padNow and self.childXPadding ~= padNow then
						self.childXPadding = padNow
						self:Layout()
					end
				end)
			end
		elseif padWas ~= nil then
			local was = padWas
			padWas, padNow = nil, nil
			menu.childXPadding = was
			menu:Layout()
		end
	end
	local function Restore()
		local list = {}
		for obj, alpha in pairs(hidden) do
			list[obj] = alpha
		end
		wipe(hidden)
		for obj, alpha in pairs(list) do
			obj:SetAlpha(alpha)
		end
		for tex in pairs(greyed) do
			tex:SetDesaturated(false)
		end
		wipe(greyed)
		for _, tex in pairs(icons) do
			tex:Hide()
		end
	end

	local Apply
	function Apply()
		local menu = _G.MicroMenu
		local want = ns.db and Store(VAR)[VAR]
		want = (want == "simple" or want == "mono" or want == "color") and want or "default"
		-- start again from Blizzard's look: the mode or the buttons may differ
		Restore()
		mode = want
		local extra = ns.db and tonumber(Store(PAD_VAR)[PAD_VAR]) or PAD_DEFAULT
		SetPadding(menu, mode ~= "default" and extra or nil)
		if mode == "default" or not menu then
			return
		end
		Hide(menu.BorderArt)
		Hide(menu.BackgroundArt)
		if mode == "simple" then
			return
		end
		for _, b in ipairs(Buttons()) do
			if IconOf(b) then
				-- Blizzard's art off, our icon on
				Hide(b:GetNormalTexture())
				Hide(b:GetPushedTexture())
				Hide(b:GetDisabledTexture())
				Hide(b:GetHighlightTexture())
				Hide(b.Background)
				Hide(b.PushedBackground)
				Hide(b.Portrait)
				Hide(b.Emblem)
				Hide(b.Tabard)
				if b == _G.CharacterMicroButton then
					Hide(_G.MicroButtonPortrait)
				elseif b == _G.GuildMicroButton then
					Hide(_G.GuildMicroButtonTabard)
				end
				-- any other art of the button's own (the quest log's "!"),
				-- but not its alerts: flash, glow, notifications
				for _, r in ipairs({ b:GetRegions() }) do
					if r ~= icons[b] and r.IsObjectType and r:IsObjectType("Texture") then
						local key = (r:GetDebugName() or ""):lower()
						if not (key:find("flash", 1, true) or key:find("glow", 1, true)
							or key:find("notif", 1, true) or key:find("alert", 1, true)) then
							Hide(r)
						end
					end
				end
				if not icons[b] then
					icons[b] = b:CreateTexture(nil, "OVERLAY", nil, 6)
					icons[b]:SetPoint("CENTER")
				end
				Paint(b)
			elseif mode == "mono" then
				Grey(b:GetNormalTexture())
				Grey(b:GetPushedTexture())
				Grey(b:GetDisabledTexture())
			end
			if not hooked[b] then
				hooked[b] = true
				b:HookScript("OnEnter", function(self)
					over[self] = true
					Paint(self)
				end)
				b:HookScript("OnLeave", function(self)
					over[self] = nil
					Paint(self)
				end)
				b:HookScript("OnHide", function(self)
					over[self] = nil
				end)
				hooksecurefunc(b, "Enable", Paint)
				hooksecurefunc(b, "Disable", Paint)
				-- Blizzard giving the button new art: hidden again
				for _, m in ipairs({ "SetNormalAtlas", "SetPushedAtlas", "SetHighlightAtlas", "SetDisabledAtlas",
					"SetNormalTexture", "SetPushedTexture", "SetHighlightTexture", "SetDisabledTexture" }) do
					if b[m] then
						hooksecurefunc(b, m, function()
							if mode == "mono" or mode == "color" then
								Try(Apply)
							end
						end)
					end
				end
			end
		end
		-- buttons Blizzard adds or redraws later
		if not updateHooked and type(_G.UpdateMicroButtons) == "function" then
			updateHooked = true
			hooksecurefunc("UpdateMicroButtons", function()
				if mode == "mono" or mode == "color" then
					Try(Apply)
				end
			end)
		end
	end
	return Apply
end)()
