local ADDON, ns = ...
local L = ns.L
local Try = ns.Try

--------------------------------------------------------------------------------
-- Minimap button (LibDBIcon, so minimap button collectors pick it up) and the
-- menu it shares with the addon menu by the minimap. Left click: the Quick
-- Menu; Shift+click: SetGo!; right click: the menu.
--------------------------------------------------------------------------------

-- Left click: the Quick Menu (Quick.lua); Shift+click: SetGo!
local function Click(button)
	if ns.ToggleQuick and not IsShiftKeyDown() then
		ns.ToggleQuick()
	else
		ns.Toggle()
	end
end

function ns.ContextMenu(owner)
	if not (MenuUtil and MenuUtil.CreateContextMenu) then
		ns.Toggle()
		return
	end
	MenuUtil.CreateContextMenu(owner, function(_, root)
		root:CreateTitle(L.ADDON)
		-- the profiles' window (the Quick Menu changes profile)
		root:CreateButton(ns.QUICK_L and ns.QUICK_L.PROFILES or "Open Profiles", function()
			ns.Open()
		end)
		root:CreateDivider()
		-- shortcuts the modules switched on offer (RegisterModule's
		-- shortcut): their own windows
		local any = false
		for _, def in ipairs(ns.modules or {}) do
			if type(def.shortcut) == "function" and ns.ModuleOn(def.key) then
				root:CreateButton(def.title, function()
					Try(def.shortcut)
				end)
				any = true
			end
		end
		if any then
			root:CreateDivider()
		end
		-- the modules: their window, as in Edit Mode, without it
		if ns.OpenModules then
			root:CreateButton(L.MODULES, function()
				ns.OpenModules()
			end)
		else
			-- the modules: on and off in the profile in use (the interface reloads
			-- after asking); not the ones off for the account
			local modules = root:CreateButton(L.MODULES)
			for _, m in ipairs(ns.KNOWN_MODULES) do
				if ns.AddonInstalled(m.addon) and ns.ModuleAccountOn(m.key) then
					modules:CreateCheckbox(L[m.title], function()
						return ns.ModuleOn(m.key)
					end, function()
						ns.SetModuleInProfile(m.key, not ns.ModuleOn(m.key))
						ns.OnModuleToggled()
					end)
				end
			end
		end
		-- the other addons' minimap buttons: which are in the Quick Menu (they
		-- move out of combat only)
		local mm = ns.MinimapButtons
		if mm and mm.Menu and #mm.List() > 0 then
			local buttons = root:CreateButton(ns.QUICK_L and ns.QUICK_L.ADDONS or "Addon buttons")
			if InCombatLockdown() then
				buttons:SetEnabled(false)
			else
				mm.Menu(buttons, function() end)
			end
		end
		-- SetGo!'s settings, in the game's Options
		root:CreateDivider()
		root:CreateButton(L.MENU_CONFIGURE, function()
			if InCombatLockdown() then
				ns.Print(L.MSG_COMBAT)
				return
			end
			ns.OpenOptions()
		end)
	end)
end

-- the addon menu by the minimap (## AddonCompartmentFunc in the .toc)
function SetGo_Open(_, button)
	if button == "RightButton" then
		ns.ContextMenu(AddonCompartmentFrame or UIParent)
	else
		Click(button)
	end
end

function ns.SetupMinimapButton()
	local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
	local icon = LibStub and LibStub("LibDBIcon-1.0", true)
	if not (LDB and icon) then
		return
	end
	ns.db.minimap = type(ns.db.minimap) == "table" and ns.db.minimap or {}
	local object = LDB:NewDataObject(ADDON, {
		type = "launcher",
		text = L.ADDON,
		icon = ns.ICON,
		OnClick = function(self, button)
			if button == "RightButton" then
				ns.ContextMenu(self)
			else
				Click(button)
			end
		end,
		OnTooltipShow = function(tooltip)
			tooltip:AddLine(L.ADDON)
			tooltip:AddLine(L.MINIMAP_TIP_MODULE:format(ns.QUICK_L and ns.QUICK_L.TITLE or "Quick Menu"), 1, 1, 1)
		end,
	})
	icon:Register(ADDON, object, ns.db.minimap)
end
