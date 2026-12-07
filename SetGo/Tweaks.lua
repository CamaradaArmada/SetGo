local _, ns = ...
local L = ns.L
local Try = ns.Try

--------------------------------------------------------------------------------
-- UI Tweaks: small changes to Blizzard's interface, still experimental.
-- One page in the SetGo! tab, between SetGo!'s own page and the Backup.
--   Kept per profile but not part of it: SetGoDB.tweaks[profile id], or
--   ["none"] while this character has no profile in use. Not on the profile
--   form, not copied, exported or in presets. A new profile starts with all
--   of them off. Changing one saves it at once into the profile in use;
--   switching profiles applies the other set at once (no reload).
--   Each option is a SetGo.Pseudo with a plain value, so one that stops
--   being experimental can move into the profile under the same name.
--------------------------------------------------------------------------------

local T = {
	TITLE = "UI Tweaks",
	DESC = "Experimental changes to Blizzard's interface. The same for every profile and character.",
	NOTE = "The same for every profile and character on this account. The bars' art and the XP bar's width go with the Edit Mode layout in use.",
	LOOT = "Loot",
	SPARKLES = "Quest item sparkles",
	SPARKLES_DESC = "Quest items on the ground always show the game's loot sparkle, even after a graphics preset turns it off. Switching it off takes effect after restarting the game (/reload is not enough). Forever Loot Sparkles does the same: you don't need both.",
	SPARKLES_MISSING = "This client doesn't have the setting.",
	SPARKLES_RESTART = "Restart the game to remove the quest item sparkles. /reload is not enough.",
	BARS = "Action bars",
	BARS_NOTE = "Action bar 1's art on other bars: the frame around the bar, the slot behind each button and, at the smallest padding, the dividers.",
	LAYOUT_NOW = "The bars' art and the XP bar's width are kept for the Edit Mode layout in use: %s.",
	BAR = "Action Bar %d",
	BAR_DESC = "Draws action bar 1's art on this bar.",
	XP = "Experience bar",
	XP_BETTER = "Better XP bar",
	XP_BETTER_DESC = "The experience and reputation bars with the options below. Off: as Blizzard has them.",
	XP_WIDTH = "Width",
	XP_WIDTH_DESC = "How wide the bars are, from 80% to 100% of Blizzard's width, in 1% steps; the dividers follow. Edit Mode's Size still changes their scale.",
	XP_UNIFIED = "Unified Bar",
	XP_UNIFIED_DESC = "While you track a reputation, one bar instead of two: right click it to switch between experience and reputation. It starts on experience every time you log in.",
	MINIMAP = "Minimap",
	TRACK = "SetGo! Tracker",
	BARS_LABEL = "Bar 1's art on",
	BARS_NONE = "None",
	BARS_SOME = "Bars %s",
	BAGS = "Bags",
	BAGS_ALL = "Open All Bags with Right Click",
	BAGS_ALL_DESC = "A right click on the backpack button opens or closes all your bags at once. A left click still opens only the backpack.",
	QUESTS = "Objective tracker",
	QFILTER = "Quest filter button",
	QFILTER_DESC = "A button next to the objective tracker's minimize button. Right click: choose which quests to track (completed or not, a zone, high level, shared with your group). Left click: apply that filter again, for example after changing zone. While the tracker is empty, the button stays where it was. In a group, a second button shares your tracked quests.",
	QSHARE_TITLE = "Share tracked quests",
	QSHARE_COUNT = "Click: share %d with your group",
	QSHARE_NONE = "Your group already has every tracked quest that can be shared.",
	QSHARE_NOW = "%s (%d of %d)",
	QSHARE_PAUSED = "Paused until combat ends.",
	QSHARE_STOP = "Click: stop sharing",
	QSHARE_HAS = "Has it",
	QSHARE_ACCEPTED = "Accepted",
	QSHARE_DECLINED = "Declined",
	QSHARE_BUSY = "Busy: again at the end",
	QSHARE_CANT = "Can't take it",
	QSHARE_WAIT = "Waiting...",
	QSHARE_NOANSWER = "No answer",
	QFILTER_TITLE = "Quest filter",
	QFILTER_ALL = "All",
	QFILTER_BOTH = "Both",
	QFILTER_DONE = "Completed",
	QFILTER_OPEN = "Not Completed",
	QFILTER_HERE = "Current Zone",
	QFILTER_NOW = "Filter: %s",
	QFILTER_HINT_APPLY = "Left click: apply the filter",
	QFILTER_HINT_MENU = "Right click: choose",
	QFILTER_SKIPPED = "%s (no quests)",
	QFILTER_HIGH = "Untrack High Level",
	QFILTER_HIGH_DESC = "Leaves out the quests the game shows in orange or red: 3 or more levels above yours.",
	QFILTER_SHARED = "Track Shared Quests",
	QFILTER_SHARED_DESC = "Also tracks the quests someone in your group is on too, whatever the zone or level (Completed and Not Completed still apply). Out of a group, it adds none.",
	BUFFS = "Buffs",
	HIDDEN_BUFFS = "Hidden Buffs Icon",
	HIDDEN_BUFFS_DESC = "While the buffs' arrow keeps the long buffs hidden, an icon next to it shows how many there are, as in Cataclysm. Mouse over it for the list, with the time left on each.",
	HIDDEN_BUFFS_TITLE = "Hidden buffs",
	HIDDEN_BUFFS_HINT = "Click the arrow to show them.",
	QMIN = "Simplified Minimized Tracker",
	QMIN_DESC = "While the objective tracker is minimized, only its minimize button shows: no title, no background, no other buttons.",
	QSHARED = "Highlight Shared Quests",
	QSHARED_DESC = "In the objective tracker, a soft glow in the party's blue behind the titles of the quests someone in your group is on too.",
	TRACK_DESC = "A button next to the minimap's day and night button for your tracking skills (herbs, minerals, treasure, beasts and others). In colour while one is on, in grey while it is off; none, while you have no tracking skill. Left click: on or off. Right click: choose which.",
	TRACK_HINT_TOGGLE = "Left click: on or off",
	TRACK_HINT_CHOOSE = "Right click: choose",
	TRACK_OFF = "Off",
	MMB = "Minimap buttons",
	MMB_DESC = "Gathers the other addons' minimap buttons in the Quick Menu, under its other options. None: they stay on the minimap. While any is gathered, buttons from addons you add later are gathered too. Blizzard's buttons and SetGo!'s stay on the minimap.",
	MMB_NONE = "None",
	MMB_ALL = "All",
	MMB_SOME = "%d gathered",
	TRACK_COMBAT = "The tracking skill can't be chosen in combat.",
	TRACK_AT = "SetGo! Tracker: x %.1f, y %.1f from the minimap's middle.",
	DAMAGE = "Damage Meter",
	DMRESET = "Reset Button",
	DMRESET_DESC = "A button next to the damage meter's session menu that clears every session (current and overall).",
	DMRESET_TITLE = "Reset",
	DMRESET_HINT = "Clears every session: current and overall.",
}
if GetLocale() == "ptBR" then
	T.DAMAGE = "Medidor de dano"
	T.DMRESET = "Botão de reset"
	T.DMRESET_DESC = "Um botão ao lado do menu de sessões do medidor de dano que apaga todas as sessões (a actual e a total)."
	T.DMRESET_TITLE = "Reset"
	T.DMRESET_HINT = "Apaga todas as sessões: a actual e a total."
	T.DESC = "Alterações experimentais à interface da Blizzard. Iguais em todos os perfis e personagens."
	T.NOTE = "Iguais em todos os perfis e personagens desta conta. A arte das barras e a largura da barra de XP vão com o layout do Edit Mode em uso."
	T.LOOT = "Saque"
	T.SPARKLES = "Brilho nos objectos de missão"
	T.SPARKLES_DESC = "Os objectos de missão no chão mostram sempre o brilho de saque do jogo, mesmo depois de um preset de gráficos o desligar. Desligar só faz efeito depois de reiniciar o jogo (/reload não chega). O Forever Loot Sparkles faz o mesmo: não precisas dos dois."
	T.SPARKLES_MISSING = "Este cliente não tem esta definição."
	T.SPARKLES_RESTART = "Reinicia o jogo para tirar o brilho dos objectos de missão. /reload não chega."
	T.BARS = "Barras de acção"
	T.BARS_NOTE = "A arte da barra de acção 1 noutras barras: a moldura à volta da barra, o fundo de cada botão e, com o espaçamento mínimo, os separadores."
	T.LAYOUT_NOW = "A arte das barras e a largura da barra de XP ficam guardadas para o layout do Edit Mode em uso: %s."
	T.BAR = "Barra de acção %d"
	T.BAR_DESC = "Desenha a arte da barra de acção 1 nesta barra."
	T.XP = "Barra de experiência"
	T.XP_BETTER = "Better XP bar"
	T.XP_BETTER_DESC = "As barras de experiência e de reputação com as opções abaixo. Desligada: como a Blizzard as tem."
	T.XP_WIDTH = "Largura"
	T.XP_WIDTH_DESC = "A largura das barras, de 80% a 100% da largura da Blizzard, em passos de 1%; os tracinhos acompanham. O Tamanho do Edit Mode continua a mudar a escala."
	T.XP_UNIFIED = "Unified Bar"
	T.XP_UNIFIED_DESC = "Enquanto segues uma reputação, uma barra em vez de duas: clique direito para trocar entre experiência e reputação. Começa sempre na experiência quando entras no jogo."
	T.MINIMAP = "Minimapa"
	T.TRACK = "SetGo! Tracker"
	T.BARS_LABEL = "Arte da barra 1 em"
	T.BARS_NONE = "Nenhuma"
	T.BARS_SOME = "Barras %s"
	T.BAGS = "Sacos"
	T.BAGS_ALL = "Abrir todos os sacos com clique direito"
	T.BAGS_ALL_DESC = "Um clique direito no botão da mochila abre ou fecha todos os teus sacos de uma vez. O clique esquerdo continua a abrir só a mochila."
	T.QUESTS = "Tracker de objectivos"
	T.QFILTER = "Botão de filtro das missões"
	T.QFILTER_DESC = "Um botão ao lado do botão de minimizar do tracker de objectivos. Clique direito: escolher que missões seguir (acabadas ou não, uma zona, de nível alto, partilhadas com o grupo). Clique esquerdo: aplicar outra vez esse filtro, por exemplo depois de mudar de zona. Com o tracker vazio, o botão fica onde estava. Em grupo, um segundo botão partilha as missões seguidas."
	T.QSHARE_TITLE = "Partilhar as missões seguidas"
	T.QSHARE_COUNT = "Clique: partilhar %d com o grupo"
	T.QSHARE_NONE = "O grupo já tem todas as missões seguidas que se podem partilhar."
	T.QSHARE_NOW = "%s (%d de %d)"
	T.QSHARE_PAUSED = "Em pausa até ao fim do combate."
	T.QSHARE_STOP = "Clique: parar a partilha"
	T.QSHARE_HAS = "Já tem"
	T.QSHARE_ACCEPTED = "Aceitou"
	T.QSHARE_DECLINED = "Recusou"
	T.QSHARE_BUSY = "Ocupado: outra vez no fim"
	T.QSHARE_CANT = "Não pode aceitar"
	T.QSHARE_WAIT = "À espera..."
	T.QSHARE_NOANSWER = "Sem resposta"
	T.QFILTER_TITLE = "Filtro das missões"
	T.QFILTER_ALL = "Todas"
	T.QFILTER_BOTH = "Ambas"
	T.QFILTER_DONE = "Acabadas"
	T.QFILTER_OPEN = "Por acabar"
	T.QFILTER_HERE = "Zona actual"
	T.QFILTER_NOW = "Filtro: %s"
	T.QFILTER_HINT_APPLY = "Clique esquerdo: aplicar o filtro"
	T.QFILTER_HINT_MENU = "Clique direito: escolher"
	T.QFILTER_SKIPPED = "%s (sem missões)"
	T.QFILTER_HIGH = "Deixar de seguir as de nível alto"
	T.QFILTER_HIGH_DESC = "Deixa de fora as missões que o jogo mostra a laranja ou a vermelho: 3 ou mais níveis acima do teu."
	T.QFILTER_SHARED = "Seguir as missões partilhadas"
	T.QFILTER_SHARED_DESC = "Segue também as missões que alguém do teu grupo também tem, seja qual for a zona ou o nível (Acabadas e Por acabar continuam a contar). Fora de um grupo, não junta nenhuma."
	T.BUFFS = "Buffs"
	T.HIDDEN_BUFFS = "Ícone dos buffs escondidos"
	T.HIDDEN_BUFFS_DESC = "Enquanto a seta dos buffs esconde os buffs longos, um ícone ao lado mostra quantos são, como no Cataclysm. Passa o rato por cima para ver a lista, com o tempo que falta a cada um."
	T.HIDDEN_BUFFS_TITLE = "Buffs escondidos"
	T.HIDDEN_BUFFS_HINT = "Clica na seta para os mostrar."
	T.QMIN = "Tracker minimizado simplificado"
	T.QMIN_DESC = "Com o tracker de objectivos minimizado, só se vê o botão de minimizar: sem título, sem fundo e sem outros botões."
	T.QSHARED = "Missões partilhadas em destaque"
	T.QSHARED_DESC = "No tracker de objectivos, um brilho suave no azul da party por trás dos títulos das missões que alguém do teu grupo também tem."
	T.TRACK_DESC = "Um botão ao lado do botão do dia e da noite do minimapa para as tuas habilidades de tracking (ervas, minérios, tesouros, bestas e outras). A cores com uma ligada, a cinzento com ela desligada; não aparece se não tiveres nenhuma. Clique esquerdo: ligar ou desligar. Clique direito: escolher qual."
	T.TRACK_HINT_TOGGLE = "Clique esquerdo: ligar ou desligar"
	T.TRACK_HINT_CHOOSE = "Clique direito: escolher"
	T.TRACK_OFF = "Desligado"
	T.MMB = "Botões do minimapa"
	T.MMB_DESC = "Junta os botões do minimapa dos outros addons no Menu rápido, por baixo das outras opções. Nenhum: ficam no minimapa. Enquanto houver algum junto, os botões dos addons que instalares depois também são juntos. Os botões da Blizzard e o do SetGo! ficam no minimapa."
	T.MMB_NONE = "Nenhum"
	T.MMB_ALL = "Todos"
	T.MMB_SOME = "%d juntos"
	T.TRACK_COMBAT = "Não é possível escolher a habilidade de tracking em combate."
	T.TRACK_AT = "SetGo! Tracker: x %.1f, y %.1f a partir do meio do minimapa."
end
L.TWEAKS_TITLE = T.TITLE
L.TWEAKS_DESC = T.DESC
ns.TWEAKS_ICON = "Interface\\Icons\\INV_Misc_Wrench_01"

--------------------------------------------------------------------------------
-- Where they are kept
--------------------------------------------------------------------------------

-- the messages SetGo!'s settings can switch off (Settings.lua)
ns.TWEAK_MESSAGES = { T.TRACK_AT }

-- The tweaks are the account's: one set for every profile and character
-- (SetGoDB.tweakAll), outside the profiles. Two go with the Edit Mode layout
-- in use instead (SetGoDB.tweakLayouts[layout]): which bars have art, and
-- the XP bar's width. A layout without its own yet reads the template
-- (tweakLayouts.default), and gets its own copy the first time one changes.
--   Before (build 85 and older): SetGoDB.tweaks[profile id], one set per
--   profile. Moved once (Migrate): the profile in use gives both.

-- (in a block: this file's main chunk is near Lua's 200 locals)
local LayoutKey, Store
local layoutCache = {} -- key, stamp: the active layout's key, read once per frame
do

-- the ones kept per layout
local function LayoutVar(var)
	return var == "SETGO_TWEAK_XPBAR_WIDTH" or var:find("^SETGO_TWEAK_BARART_") ~= nil
end

-- the active Edit Mode layout: "preset:2" or "layout:<name>", read again
-- once per frame at most
function LayoutKey()
	local now = GetTime()
	if layoutCache.key and layoutCache.stamp == now then
		return layoutCache.key
	end
	local key = "none"
	if ns.GetLayouts then
		local list, active = ns.GetLayouts()
		for _, l in ipairs(list) do
			if l.index == active then
				key = l.preset and ("preset:" .. l.index) or ("layout:" .. tostring(l.name))
				break
			end
		end
	end
	layoutCache.key, layoutCache.stamp = key, now
	return key
end

-- the active layout's name as the player sees it (the page's note)
function ns.TweaksLayoutName()
	local list, active = ns.GetLayouts and ns.GetLayouts()
	for _, l in ipairs(list or {}) do
		if l.index == active then
			return l.name
		end
	end
end

local function Copy(t)
	local out = {}
	for k, v in pairs(type(t) == "table" and t or {}) do
		out[k] = v
	end
	return out
end

-- once: the profile in use's tweaks become everyone's, and its art and XP
-- width every layout's (through the template)
local function Migrate()
	if ns.db.tweakAll then
		return
	end
	local all, layout = {}, {}
	local old = type(ns.db.tweaks) == "table" and ns.db.tweaks or {}
	local name = ns.ActivePreset and ns.ActivePreset()
	local p = name and ns.ProfileOf and ns.ProfileOf(name)
	local src = (p and old[p.id or name]) or old.none
	if not src then
		-- no profile in use: the first set there is
		for _, t in pairs(old) do
			src = t
			break
		end
	end
	for var, v in pairs(type(src) == "table" and src or {}) do
		if LayoutVar(var) then
			layout[var] = v
		else
			all[var] = v
		end
	end
	ns.db.tweakAll = all
	ns.db.tweakLayouts = { default = layout }
	ns.db.tweaks = nil
end

-- where a tweak is kept; write: the layout's own copy (made if needed)
function Store(var, write)
	Migrate()
	if not LayoutVar(var) then
		return ns.db.tweakAll
	end
	local layouts = ns.db.tweakLayouts
	if type(layouts) ~= "table" then
		layouts = { default = {} }
		ns.db.tweakLayouts = layouts
	end
	local key = LayoutKey()
	if type(layouts[key]) ~= "table" then
		if not write then
			return layouts.default or {}
		end
		layouts[key] = Copy(layouts.default)
	end
	return layouts[key]
end

end -- the storage's block

-- the account's tweaks, for the ones kept in another file
-- (MinimapButtons.lua)
function ns.TweaksStore()
	return Store("SETGO_TWEAK")
end

local function On(var)
	return ns.db ~= nil and Store(var)[var] == true
end

local function Keep(var, on)
	Store(var, true)[var] = on and true or nil
end

-- a number (nil: the default)
local function Value(var, default)
	local v = ns.db and tonumber(Store(var)[var])
	return v or default
end

local function KeepValue(var, value, default)
	value = tonumber(value)
	Store(var, true)[var] = (value and value ~= default) and value or nil
end

local pendingCombat = false
local events = CreateFrame("Frame")

--------------------------------------------------------------------------------
-- Quest item sparkles: one hidden setting the graphics presets put back to
-- 0, so it is set again when they change it. Out of combat. Switching it
-- off writes 0 once (only if SetGo! turned it on); the sparkles stay until
-- the game restarts.
--------------------------------------------------------------------------------

local SPARKLE_CVAR = "outlineModeShowLootEffectWhenDisabled"
local SPARKLE_WATCH = {
	graphicsquality = true,
	raidgraphicsquality = true,
	[SPARKLE_CVAR:lower()] = true,
}
local VAR_SPARKLES = "SETGO_TWEAK_SPARKLES"
local sparklesShown = false
local writing = false

local function SparkleCVarExists()
	return C_CVar and C_CVar.GetCVar and C_CVar.GetCVar(SPARKLE_CVAR) ~= nil
end

local function WriteSparkles(value)
	if C_CVar.GetCVar(SPARKLE_CVAR) == value then
		return
	end
	writing = true
	Try(C_CVar.SetCVar, SPARKLE_CVAR, value)
	writing = false
end

-- byPlayer: the box was clicked (the restart note)
local function ApplySparkles(byPlayer)
	if not SparkleCVarExists() then
		return
	end
	if InCombatLockdown() then
		pendingCombat = true
		return
	end
	if On(VAR_SPARKLES) then
		WriteSparkles("1")
		ns.db.tweakSparkles = true
		sparklesShown = true
	elseif ns.db.tweakSparkles then
		-- only what SetGo! turned on is turned off
		ns.db.tweakSparkles = nil
		WriteSparkles("0")
		if sparklesShown and byPlayer then
			ns.Print(T.SPARKLES_RESTART)
		end
	end
end

--------------------------------------------------------------------------------
-- Action bar 1's art on Blizzard's bars 2 to 8 (ns.Art, shared with
-- Fetch!). Textures and plain frames only, out of combat; follows each
-- bar's Edit Mode layout (hooked after Blizzard lays it out). Off: the
-- buttons look as Blizzard draws these bars (no slot art, the wider frame).
--------------------------------------------------------------------------------

local Art = ns.Art
local BARS = {
	{ n = 2, frame = "MultiBarBottomLeft" },
	{ n = 3, frame = "MultiBarBottomRight" },
	{ n = 4, frame = "MultiBarRight" },
	{ n = 5, frame = "MultiBarLeft" },
	{ n = 6, frame = "MultiBar5" },
	{ n = 7, frame = "MultiBar6" },
	{ n = 8, frame = "MultiBar7" },
}
local function BarVar(n)
	return "SETGO_TWEAK_BARART_" .. n
end

local art = {} -- [bar frame] = { n, frame (texture), dividers = {}, on }
local queued = {}

local function SetButtonLook(b, on)
	if not (b.SlotArt and b.SlotBackground) then
		return
	end
	b.SlotArt:SetShown(on)
	b.SlotBackground:SetShown(not on)
	-- the border bar 1 has, or the one the other bars have (as Blizzard's
	-- UpdateButtonArt sets them)
	local normal = on and "UI-HUD-ActionBar-IconFrame" or "UI-HUD-ActionBar-IconFrame-AddRow"
	local pushed = on and "UI-HUD-ActionBar-IconFrame-Down" or "UI-HUD-ActionBar-IconFrame-AddRow-Down"
	local w, h = 46, 45
	if not on then
		w, h = 51, 51
	end
	if Art.AtlasExists(normal) and b.SetNormalAtlas and b.NormalTexture then
		Try(b.SetNormalAtlas, b, normal)
		b.NormalTexture:SetDrawLayer("OVERLAY")
		b.NormalTexture:SetSize(w, h)
	end
	if Art.AtlasExists(pushed) and b.SetPushedAtlas and b.PushedTexture then
		Try(b.SetPushedAtlas, b, pushed)
		b.PushedTexture:SetDrawLayer("OVERLAY")
		b.PushedTexture:SetSize(w, h)
	end
end

local function ButtonScale(bar)
	local b = bar.actionButtons and bar.actionButtons[1]
	local c = b and b.container
	return c and tonumber(c:GetScale()) or 1
end

-- the dividers as bar 1 has them: one row, the smallest padding, between
-- buttons shown side by side
local function Dividers(bar, st, on)
	local keep = {}
	local rows = tonumber(bar.numRows) or 1
	local pad = tonumber(bar.buttonPadding) or Art.MIN_SPACING
	local min = tonumber(bar.minButtonPadding) or Art.MIN_SPACING
	if on and rows <= 1 and pad <= min then
		local side = bar.isHorizontal == false and "TOP" or "LEFT"
		local scale = ButtonScale(bar)
		local lastShown = false
		for i, b in ipairs(bar.actionButtons or {}) do
			if b:IsShown() then
				if lastShown then
					local d = Art.PlaceDivider(st.dividers, bar, i, b, side)
					if d then
						d:SetScale(scale)
						keep[d] = true
					end
				end
				lastShown = true
			else
				lastShown = false
			end
		end
	end
	Art.HideAll(st.dividers, keep)
end

local HookBar

local function ApplyBar(bar, n)
	if InCombatLockdown() then
		pendingCombat = true
		return
	end
	local on = On(BarVar(n))
	local st = art[bar]
	if not st then
		if not on then
			-- never touched: Blizzard's own look stays
			return
		end
		st = { n = n, dividers = {} }
		st.frame = Art.FrameTexture(bar)
		art[bar] = st
		HookBar(bar, st)
	end
	if st.frame then
		st.frame:SetScale(ButtonScale(bar))
		st.frame:SetShown(on)
	end
	if on or st.on then
		for _, b in ipairs(bar.actionButtons or {}) do
			SetButtonLook(b, on)
		end
	end
	st.on = on
	Dividers(bar, st, on)
end

-- once per frame at most, after Blizzard is done laying the bar out
local function Queue(bar)
	local st = art[bar]
	if not st or queued[bar] then
		return
	end
	queued[bar] = true
	C_Timer.After(0, function()
		queued[bar] = nil
		Try(ApplyBar, bar, st.n)
	end)
end

HookBar = function(bar, st)
	local function Again()
		Queue(bar)
	end
	for _, method in ipairs({ "UpdateGridLayout", "UpdateShownButtons", "UpdateSystemSettingIconSize", "UpdateSystemSettingIconPadding" }) do
		if type(bar[method]) == "function" then
			hooksecurefunc(bar, method, Again)
		end
	end
	bar:HookScript("OnShow", Again)
	for _, b in ipairs(bar.actionButtons or {}) do
		-- empty buttons come and go (dragging, the grid)
		b:HookScript("OnShow", Again)
		b:HookScript("OnHide", Again)
		-- Blizzard redrawing the button puts its own look back
		if type(b.UpdateButtonArt) == "function" then
			hooksecurefunc(b, "UpdateButtonArt", function(self)
				if st.on then
					SetButtonLook(self, true)
				end
			end)
		end
	end
end

local function ApplyBars()
	for _, def in ipairs(BARS) do
		local bar = _G[def.frame]
		if bar and bar.actionButtons then
			Try(ApplyBar, bar, def.n)
		end
	end
end


--------------------------------------------------------------------------------
-- Better XP bar: Blizzard's experience and reputation bars
-- (StatusTrackingBarManager: the main container has experience, the second
-- one reputation; at max level reputation moves to the main one).
--   Width: only the bars inside each container and its frame art get
--   narrower, centred. The containers keep their size: Blizzard lays the
--   action bars out around them, and changing that from here would taint it.
--   Unified Bar: while both show, the second one's bars go invisible (not
--   hidden: the layout stays as it is) and its reputation bar sits over the
--   main one; a right click switches which of the two shows. Each container
--   keeps updating its own bar as Blizzard has it. Back to experience at
--   every login.
--------------------------------------------------------------------------------

local VAR_XP = "SETGO_TWEAK_XPBAR"
local VAR_XP_WIDTH = "SETGO_TWEAK_XPBAR_WIDTH"
local VAR_XP_UNIFIED = "SETGO_TWEAK_XPBAR_UNIFIED"
local XP_MIN, XP_MAX, XP_STEP = 0.8, 1, 0.01
local showRep = false
local xpHooked = false
local xpQueued = false

local function Enum_()
	return StatusTrackingBarInfo and StatusTrackingBarInfo.BarsEnum
end

local function Containers()
	local m = StatusTrackingBarManager
	return m and m.MainStatusTrackingBarContainer, m and m.SecondaryStatusTrackingBarContainer
end

local function XPWidth()
	if not On(VAR_XP) then
		return 1
	end
	local w = Value(VAR_XP_WIDTH, 1)
	return math.max(XP_MIN, math.min(XP_MAX, w))
end

-- Each bar as Blizzard placed it in its container (its anchor and width,
-- read the first time): only the width changes, and the bar moves right by
-- half of what it lost, so it stays centred. rel: the container it is
-- drawn against (the main one, for the Unified Bar's reputation bar).
local function BarBase(bar)
	if not bar.sgBase then
		local point, relTo, relPoint, x, y = bar:GetPoint(1)
		local w = bar:GetWidth()
		if not (point and w and w > 0) then
			return nil
		end
		bar.sgBase = { point = point, relPoint = relPoint, x = x or 0, y = y or 0, w = w, home = relTo }
	end
	return bar.sgBase
end

local function PlaceBar(bar, c, pct)
	local b = BarBase(bar)
	if not b then
		return
	end
	local w = b.w * pct
	bar:SetWidth(w)
	if bar.StatusBar then
		bar.StatusBar:SetWidth(w)
	end
	-- against its own container, or the one it is shown over
	local rel = c
	if b.home and b.home ~= bar:GetParent() and c == bar:GetParent() then
		rel = b.home
	end
	bar:ClearAllPoints()
	bar:SetPoint(b.point, rel, b.relPoint, b.x + (b.w - w) / 2, b.y)
end

-- the frame art: narrower, sliced so its ends keep their shape. It keeps
-- Blizzard's own anchor (only its width changes), so it stays exactly
-- where it was against the bar; an anchor on one side only (it would not
-- stay centred) is replaced by its top edge, in whole pixels.
local function PlaceFrameArt(c, pct)
	local tex = c.BarFrameTexture
	if not tex then
		return
	end
	if not tex.sgBase then
		local w, h = tex:GetWidth(), tex:GetHeight()
		if not (w and w > 0) then
			return
		end
		local points = {}
		for i = 1, tex:GetNumPoints() do
			points[i] = { tex:GetPoint(i) }
		end
		local base = { w = w, h = h, points = points }
		-- one centred anchor keeps the art centred as it narrows
		local p1 = points[1] and points[1][1]
		base.keep = #points == 1 and (p1 == "CENTER" or p1 == "TOP" or p1 == "BOTTOM")
		if not base.keep then
			local tx = tex:GetCenter()
			local cx = c:GetCenter()
			local top, ctop = tex:GetTop(), c:GetTop()
			if not (tx and cx and top and ctop) then
				return
			end
			base.x = math.floor(tx - cx + 0.5)
			base.top = math.floor(top - ctop + 0.5)
		end
		tex.sgBase = base
	end
	local b = tex.sgBase
	if pct < 1 and not tex.sgSliced and tex.SetTextureSliceMargins then
		tex.sgSliced = pcall(tex.SetTextureSliceMargins, tex, 24, 0, 24, 0)
		if tex.sgSliced and tex.SetTextureSliceMode then
			pcall(tex.SetTextureSliceMode, tex, 0)
		end
	end
	if b.keep then
		-- Blizzard's anchor, as it was
		tex:ClearAllPoints()
		for _, pt in ipairs(b.points) do
			tex:SetPoint(unpack(pt))
		end
	elseif pct < 1 or #b.points == 0 then
		tex:ClearAllPoints()
		tex:SetPoint("TOP", c, "TOP", b.x, b.top)
	else
		-- full width: Blizzard's anchors back
		tex:ClearAllPoints()
		for _, pt in ipairs(b.points) do
			tex:SetPoint(unpack(pt))
		end
	end
	tex:SetSize(b.w * pct, b.h)
end

-- The dividers this client draws over the bars: small frames of one
-- texture, anchored to the container's left at fixed places. Their places
-- are scaled around the container's middle, as the bars are.
local function PlaceDividers(c, pct)
	local cw = c:GetWidth()
	if not (cw and cw > 0) then
		return
	end
	local isBar = {}
	for _, bar in pairs(c.bars or {}) do
		isBar[bar] = true
	end
	for _, f in ipairs({ c:GetChildren() }) do
		if not isBar[f] and f ~= c.Selection and f:GetNumChildren() == 0 and f:GetNumRegions() == 1 then
			if not f.sgX then
				local point, rel, relPoint, x, y = f:GetPoint(1)
				if point == "LEFT" and rel == c and relPoint == "LEFT" then
					f.sgX, f.sgY = x or 0, y or 0
				end
			end
			if f.sgX then
				f:ClearAllPoints()
				f:SetPoint("LEFT", c, "LEFT", cw / 2 + (f.sgX - cw / 2) * pct, f.sgY)
			end
		end
	end
end

local function ShowBar(bar, on)
	bar:SetAlpha(on and 1 or 0)
	bar:EnableMouse(on)
end

-- the bar a container shows: Blizzard's index, read from the container,
-- its own method, or the bar shown (clients differ)
local function ShownIndex(c)
	if c.shownBarIndex ~= nil then
		return c.shownBarIndex
	end
	local shown
	if c.GetShownBar then
		local ok, bar = pcall(c.GetShownBar, c)
		shown = ok and bar or nil
	end
	for index, bar in pairs(c.bars or {}) do
		if (shown and bar == shown) or (not shown and bar:IsShown()) then
			return index
		end
	end
end

-- While one container shows experience and the other reputation (either
-- way round: the clients differ): the main container's bar, the second
-- one's, and the main one's index. nil otherwise.
local function Pair()
	local E = Enum_()
	local main, second = Containers()
	if not (E and main and second and On(VAR_XP) and On(VAR_XP_UNIFIED) and second:IsShown()) then
		return nil
	end
	local mi, si = ShownIndex(main), ShownIndex(second)
	if (mi == E.Experience and si == E.Reputation) or (mi == E.Reputation and si == E.Experience) then
		return main.bars[mi], second.bars[si], mi
	end
end

local function UnifiedActive()
	return Pair() ~= nil
end

local HookXP

-- the right click: our own invisible button over the main bar (the bars
-- don't take the mouse on every client). It passes the mouse over on to
-- the bar showing, for its tooltip and text.
local catcher
local function VisibleBar()
	local mainBar, otherBar = Pair()
	if not mainBar then
		return nil
	end
	return mainBar:GetAlpha() > 0 and mainBar or otherBar
end

local function Catcher(main)
	if catcher then
		return catcher
	end
	catcher = CreateFrame("Button", nil, main)
	catcher:SetAllPoints(main)
	catcher:SetFrameStrata("MEDIUM")
	catcher:SetFrameLevel(main:GetFrameLevel() + 20)
	catcher:RegisterForClicks("RightButtonUp")
	-- left clicks go on to the bar. Blizzard blocks this call in combat,
	-- so then it waits for combat to end
	if catcher.SetPassThroughButtons then
		local function PassLeft()
			pcall(catcher.SetPassThroughButtons, catcher, "LeftButton")
		end
		if InCombatLockdown() then
			local wait = CreateFrame("Frame")
			wait:RegisterEvent("PLAYER_REGEN_ENABLED")
			wait:SetScript("OnEvent", function(self)
				self:UnregisterAllEvents()
				PassLeft()
			end)
		else
			PassLeft()
		end
	end
	catcher:SetScript("OnClick", function(self)
		if UnifiedActive() then
			local bar = VisibleBar()
			local leave = bar and bar:GetScript("OnLeave")
			if leave then
				pcall(leave, bar)
			end
			showRep = not showRep
			Try(ns.ApplyXPBarNow)
			bar = VisibleBar()
			local enter = bar and bar:GetScript("OnEnter")
			if enter and self:IsMouseOver() then
				pcall(enter, bar)
			end
		end
	end)
	catcher:SetScript("OnEnter", function()
		local bar = VisibleBar()
		local enter = bar and bar:GetScript("OnEnter")
		if enter then
			pcall(enter, bar)
		end
	end)
	catcher:SetScript("OnLeave", function()
		local bar = VisibleBar()
		local leave = bar and bar:GetScript("OnLeave")
		if leave then
			pcall(leave, bar)
		elseif GameTooltip then
			GameTooltip:Hide()
		end
	end)
	catcher:Hide()
	return catcher
end

local function ApplyXPBar()
	local E = Enum_()
	local main, second = Containers()
	if not (E and main and second and main.bars and second.bars) then
		return
	end
	local on = On(VAR_XP)
	if not on and not xpHooked then
		-- never touched: Blizzard's own look stays
		return
	end
	HookXP()
	local pct = XPWidth()
	-- what the Unified Bar made invisible besides the bars (this client's
	-- dividers): back as it was
	for _, f in ipairs({ second:GetChildren() }) do
		if f.sgAlpha then
			f:SetAlpha(f.sgAlpha)
			f.sgAlpha = nil
		end
	end
	for _, c in ipairs({ main, second }) do
		for _, bar in pairs(c.bars) do
			-- its own size back (the Unified Bar scales the second one)
			if bar:GetScale() ~= 1 then
				bar:SetScale(1)
			end
			PlaceBar(bar, c, pct)
			ShowBar(bar, true)
		end
		PlaceFrameArt(c, pct)
		Try(PlaceDividers, c, pct)
		if c.BarFrameTexture then
			c.BarFrameTexture:SetAlpha(1)
		end
		Try(c.UpdateBarTick, c)
	end
	local mainBar, otherBar, mi = Pair()
	if mainBar and otherBar then
		-- the second container: nothing of it shows
		for _, bar in pairs(second.bars) do
			ShowBar(bar, false)
		end
		if second.BarFrameTexture then
			second.BarFrameTexture:SetAlpha(0)
		end
		-- and the rest of what it draws (this client adds dividers of its
		-- own), but Edit Mode's selection
		local isBar = {}
		for _, bar in pairs(second.bars) do
			isBar[bar] = true
		end
		for _, f in ipairs({ second:GetChildren() }) do
			if not isBar[f] and f ~= second.Selection then
				f.sgAlpha = f:GetAlpha()
				f:SetAlpha(0)
			end
		end
		-- its bar over the main one; experience or reputation shows
		-- at the main bar's size and place, whatever size Edit Mode gives
		-- the second container
		local me, se = main:GetEffectiveScale(), second:GetEffectiveScale()
		if me and se and se > 0 then
			otherBar:SetScale(me / se)
		end
		local mb = BarBase(mainBar)
		if mb then
			local w = mb.w * pct
			otherBar:SetWidth(w)
			if otherBar.StatusBar then
				otherBar.StatusBar:SetWidth(w)
			end
			if otherBar.sgBase then
				otherBar.sgBase.home = otherBar.sgBase.home or second
			end
			otherBar:ClearAllPoints()
			otherBar:SetPoint(mb.point, main, mb.relPoint, mb.x + (mb.w - w) / 2, mb.y)
		else
			PlaceBar(otherBar, main, pct)
		end
		otherBar:SetFrameLevel(math.max(mainBar:GetFrameLevel(), 1) + 1)
		local mainIsRep = mi == E.Reputation
		local showMain = showRep == mainIsRep
		ShowBar(mainBar, showMain)
		ShowBar(otherBar, not showMain)
		Catcher(main):Show()
	elseif catcher then
		catcher:Hide()
	end
end
ns.ApplyXPBarNow = ApplyXPBar

local function QueueXP()
	if xpQueued then
		return
	end
	xpQueued = true
	C_Timer.After(0, function()
		xpQueued = false
		Try(ApplyXPBar)
	end)
end

HookXP = function()
	if xpHooked then
		return
	end
	xpHooked = true
	local main, second = Containers()
	if StatusTrackingBarManager and StatusTrackingBarManager.UpdateBarsShown then
		hooksecurefunc(StatusTrackingBarManager, "UpdateBarsShown", QueueXP)
	end
	for _, c in ipairs({ main, second }) do
		if type(c.ApplyPendingBarToShow) == "function" then
			hooksecurefunc(c, "ApplyPendingBarToShow", QueueXP)
		end
		c:HookScript("OnShow", QueueXP)
		c:HookScript("OnHide", QueueXP)
	end
end

--------------------------------------------------------------------------------
-- Tracking button: a minimap button like the other addons' (on the edge,
-- dragged around it), shaped as they are. Only while the character has a
-- tracking skill. Its icon: the one on, in colour; else the last one used
-- (SetGoCharDB.tracking, per character), in grey.
--   Left click: Blizzard's secure button casts it, or cancels its buff (as a
--   right click on the buff does), in combat too. What it does is set out of
--   combat only; a change during combat is caught up when it ends.
--   Right click: a menu to choose which one (out of combat; a menu can't
--   cast, so the left click then turns it on).
--------------------------------------------------------------------------------

local VAR_TRACK = "SETGO_TWEAK_TRACKING"
-- the tracking skills, as spell IDs (the ones this character knows show)
local TRACKING = {
	2383, -- Find Herbs
	2580, -- Find Minerals
	2481, -- Find Treasure
	1494, -- Track Beasts
	19883, -- Track Humanoids (hunter)
	5225, -- Track Humanoids (druid)
	19884, -- Track Undead
	19885, -- Track Hidden
	19880, -- Track Elementals
	19878, -- Track Demons
	19882, -- Track Giants
	19879, -- Track Dragonkin
	5502, -- Sense Undead
	5500, -- Sense Demons
	43308, -- Find Fish
}

local trackButton
local trackPending = false
local PlaceTrackButton

local function SpellName(id)
	if C_Spell and C_Spell.GetSpellInfo then
		local info = C_Spell.GetSpellInfo(id)
		if info then
			return info.name, info.iconID
		end
	end
end

local function Knows(id)
	if IsPlayerSpell then
		return IsPlayerSpell(id) == true
	end
	return IsSpellKnown and IsSpellKnown(id) == true
end

-- { { id, name, icon } } the character knows
local function KnownTracking()
	local list = {}
	for _, id in ipairs(TRACKING) do
		if Knows(id) then
			local name, icon = SpellName(id)
			if name then
				list[#list + 1] = { id = id, name = name, icon = icon }
			end
		end
	end
	return list
end

local function ActiveTracking(list)
	if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then
		return nil
	end
	for _, t in ipairs(list) do
		if C_UnitAuras.GetPlayerAuraBySpellID(t.id) then
			return t
		end
	end
end

-- the one the left click uses: the one chosen in the menu (or last turned
-- on elsewhere), else the one on, else the first
local function Chosen(list, active)
	local last = ns.charDB and tonumber(ns.charDB.tracking)
	for _, t in ipairs(list) do
		if t.id == last then
			return t
		end
	end
	return active or list[1]
end

-- the one on when last looked: one turned on elsewhere (the spellbook, a
-- macro) becomes the chosen one; the menu's choice stands otherwise
local seenActive

local function UpdateTrack()
	local b = trackButton
	if not b then
		return
	end
	-- in combat the game doesn't always say which tracking is on: the icon
	-- stays as it was and catches up when combat ends
	if InCombatLockdown() then
		trackPending = true
		return
	end
	local list = KnownTracking()
	local active = ActiveTracking(list)
	local activeID = active and active.id or nil
	if activeID and activeID ~= seenActive and ns.charDB then
		ns.charDB.tracking = activeID
	end
	seenActive = activeID
	local t = Chosen(list, active)
	-- on: the chosen one is the one on
	local on = t and active and t.id == active.id
	b.current, b.active = t, on and active or nil
	if t then
		b.icon:SetTexture(t.icon)
		b.icon:SetDesaturated(not on)
		b.icon:SetVertexColor(on and 1 or 0.7, on and 1 or 0.7, on and 1 or 0.7)
	end
	if InCombatLockdown() then
		trackPending = true
		return
	end
	local show = On(VAR_TRACK) and t ~= nil
	if show then
		if on then
			b:SetAttribute("type1", "cancelaura")
			b:SetAttribute("unit1", "player")
			b:SetAttribute("spell1", active.name)
		else
			-- casting it replaces the one on, if another is
			b:SetAttribute("type1", "spell")
			b:SetAttribute("unit1", nil)
			b:SetAttribute("spell1", t.name)
		end
	end
	b:SetShown(show)
end

local function TrackTooltip(self)
	local t = self.current
	if not t then
		return
	end
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	GameTooltip:SetText(t.name, 1, 1, 1)
	if not self.active then
		GameTooltip:AddLine(T.TRACK_OFF, 0.6, 0.6, 0.6)
	end
	GameTooltip:AddLine(T.TRACK_HINT_TOGGLE, 0.8, 0.8, 0.8)
	GameTooltip:AddLine(T.TRACK_HINT_CHOOSE, 0.8, 0.8, 0.8)
	GameTooltip:Show()
end

local function TrackMenu(self)
	if InCombatLockdown() then
		ns.Print(T.TRACK_COMBAT)
		return
	end
	if not (MenuUtil and MenuUtil.CreateContextMenu) then
		return
	end
	local list = KnownTracking()
	MenuUtil.CreateContextMenu(self, function(_, root)
		for _, t in ipairs(list) do
			local function IsSelected()
				return self.current and self.current.id == t.id
			end
			local function SetSelected()
				ns.charDB.tracking = t.id
				UpdateTrack()
			end
			-- the skill's icon in its name, as Blizzard's menus show them
			local label = t.icon and ("|T" .. t.icon .. ":16:16:0:0|t " .. t.name) or t.name
			root:CreateRadio(label, IsSelected, SetSelected)
		end
	end)
end

-- Where it sits on the minimap's edge: an angle (SetGoDB.trackingAngle,
-- for the account), round or square minimap, as the other minimap buttons
local TRACK_ANGLE = 200
local SQUARE = { SQUARE = true, CORNER = true }
--------------------------------------------------------------------------------
-- As the minimap's day and night indicator, when there is one (a frame of
-- MinimapCluster.MinimapContainer with no name: the sun or the moon,
-- UI-HUD-Minimap-DayCycle, under a gold ring, UI-HUD-Minimap-Frame-Cycle,
-- 42 wide): the same ring at the same size, with the tracking icon cut round
-- where the sun is. It sits opposite the sun, as far left of the minimap's
-- middle as the sun is right of it, at the same height, until it is moved:
-- unlocked (its menu), dragged or with the arrow keys over it (1 pixel,
-- Shift: 5). Kept in SetGoDB.trackerAt, from the minimap's middle, in the
-- indicator's pixels; locking it again prints the numbers.
-- TUNE: in the indicator's pixels (its ring is 42 wide, its sun 33).
--------------------------------------------------------------------------------
local TUNE = {
	SIZE = 42, -- the ring
	ICON_SIZE = 33, -- the icon, where the sun is
	ICON_X = 0,
	ICON_Y = 0,
}
local RING_ATLAS = "UI-HUD-Minimap-Frame-Cycle"

-- the day and night indicator: the frame whose ring is RING_ATLAS
local cycleFrame
local function Cycle()
	if cycleFrame then
		return cycleFrame
	end
	local container = MinimapCluster and MinimapCluster.MinimapContainer
	if not (container and container.GetChildren) then
		return nil
	end
	for _, f in ipairs({ container:GetChildren() }) do
		for _, r in ipairs({ Try(f.GetRegions, f) }) do
			local atlas = r.GetAtlas and Try(r.GetAtlas, r)
			if type(atlas) == "string" and atlas:lower() == RING_ATLAS:lower() then
				cycleFrame = f
				return f
			end
		end
	end
	return nil
end

local function HasAtlas(atlas)
	return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) ~= nil
end

-- the button as the day and night indicator (or back to a minimap button's
-- look)
local function TrackArt(b, byCycle)
	if byCycle and HasAtlas(RING_ATLAS) then
		local u = 31 / TUNE.SIZE -- the button's units for one of the indicator's pixels
		b.ring:SetAtlas(RING_ATLAS)
		b.ring:SetAllPoints()
		b.ring:Show()
		b.background:Hide()
		b.border:Hide()
		b.icon:ClearAllPoints()
		b.icon:SetPoint("CENTER", b, "CENTER", TUNE.ICON_X * u, TUNE.ICON_Y * u)
		b.icon:SetSize(TUNE.ICON_SIZE * u, TUNE.ICON_SIZE * u)
		b.icon:SetTexCoord(0, 1, 0, 1)
		if b.iconMask and not b.masked then
			b.icon:AddMaskTexture(b.iconMask)
			b.masked = true
		end
		local hl = b:GetHighlightTexture()
		hl:ClearAllPoints()
		hl:SetPoint("CENTER", b.icon, "CENTER")
		hl:SetSize(TUNE.ICON_SIZE * u, TUNE.ICON_SIZE * u)
	else
		b.ring:Hide()
		b.background:Show()
		b.border:Show()
		b.icon:ClearAllPoints()
		b.icon:SetPoint("CENTER")
		b.icon:SetSize(18, 18)
		b.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
		if b.iconMask and b.masked then
			b.icon:RemoveMaskTexture(b.iconMask)
			b.masked = nil
		end
		local hl = b:GetHighlightTexture()
		hl:ClearAllPoints()
		hl:SetAllPoints()
	end
end

PlaceTrackButton = function(b)
	if InCombatLockdown() then
		return
	end
	local cycle = Cycle()
	-- both values (an "and" chain would keep only the first)
	local cx, cy, mx, my
	if cycle then
		cx, cy = cycle:GetCenter()
	end
	mx, my = Minimap:GetCenter()
	if cycle and cx and cy and mx and my then
		-- the ring's size on screen, whatever the minimap's own scale
		local ce = cycle:GetEffectiveScale()
		local pe = b:GetParent():GetEffectiveScale()
		local me = Minimap:GetEffectiveScale()
		b.byClock = true
		b:SetScale((TUNE.SIZE * ce) / (31 * pe))
		-- from the minimap's middle, in the indicator's pixels: where the
		-- player put it, else opposite the indicator
		-- (it no longer moves: a spot kept from before is forgotten)
		if ns.db then
			ns.db.trackerAt = nil
		end
		local x = -(cx * ce - mx * me) / ce
		local y = (cy * ce - my * me) / ce
		-- offsets in the button's own units
		local k = ce / b:GetEffectiveScale()
		b:ClearAllPoints()
		b:SetPoint("CENTER", Minimap, "CENTER", x * k, y * k)
		TrackArt(b, true)
		return
	end
	TrackArt(b, false)
	b.byClock = nil
	b:SetScale(1)
	local angle = tonumber(ns.db and ns.db.trackingAngle) or TRACK_ANGLE
	local rad = math.rad(angle)
	local x, y = math.cos(rad), math.sin(rad)
	local w = (Minimap:GetWidth() / 2) + 5
	local h = (Minimap:GetHeight() / 2) + 5
	local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
	if SQUARE[shape] or (type(shape) == "string" and shape:find("^SIDE")) then
		-- along the square's edge
		local diag = math.sqrt(2)
		x = math.max(-1, math.min(x * diag, 1))
		y = math.max(-1, math.min(y * diag, 1))
	end
	b:ClearAllPoints()
	b:SetPoint("CENTER", Minimap, "CENTER", x * w, y * h)
end

local function MakeTrackButton()
	if trackButton or not Minimap then
		return trackButton
	end
	-- no global name: minimap button collectors (Leatrix Plus's button bag)
	-- take named buttons into their bag, hide them for good and click a copy,
	-- which can't cast. SetGo.trackButton for the author's tools.
	local b = CreateFrame("Button", nil, Minimap, "SecureActionButtonTemplate")
	ns.trackButton = b
	b:SetSize(31, 31)
	b:SetFrameStrata("MEDIUM")
	b:SetFrameLevel(Minimap:GetFrameLevel() + 8)
	-- down and up: Blizzard's secure buttons act on one or the other, as the
	-- player's "cast on key down" option says
	b:RegisterForClicks("AnyUp", "AnyDown")
	-- it acts when the mouse button is released, whatever the game's "cast
	-- on key down" option says
	b:SetAttribute("useOnKeyDown", false)
	b:SetHighlightTexture(136477) -- Interface\Minimap\UI-Minimap-ZoomButton-Highlight
	-- as the other minimap buttons draw (LibDBIcon's, Blizzard's art)
	local background = b:CreateTexture(nil, "BACKGROUND")
	background:SetTexture(136467) -- Interface\Minimap\UI-Minimap-Background
	background:SetSize(24, 24)
	background:SetPoint("CENTER")
	b.background = background
	-- as the day and night indicator: its gold ring, over the icon
	b.ring = b:CreateTexture(nil, "OVERLAY", nil, 1)
	b.ring:SetAllPoints()
	b.ring:Hide()
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetSize(18, 18)
	b.icon:SetPoint("CENTER")
	b.icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
	-- the icon cut round, over the day and night art
	if b.CreateMaskTexture then
		b.iconMask = b:CreateMaskTexture()
		b.iconMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		b.iconMask:SetAllPoints(b.icon)
	end
	local border = b:CreateTexture(nil, "OVERLAY")
	border:SetTexture(136430) -- Interface\Minimap\MiniMap-TrackingBorder
	border:SetSize(50, 50)
	border:SetPoint("TOPLEFT")
	b.border = border
	-- where it was moved to before it was drawn as the day and night
	-- indicator (once): it goes opposite it
	if ns.db then
		ns.db.trackerPos = nil
		if not ns.db.trackerCycle then
			ns.db.trackerAt = nil
			ns.db.trackerCycle = true
		end
	end
	-- on the minimap's edge, dragged around it as the other addons'
	-- buttons (out of combat: a secure button can't move in combat)
	PlaceTrackButton(b)
	b:RegisterForDrag("LeftButton")
	b:SetScript("OnDragStart", function(self)
		if InCombatLockdown() then
			return
		end
		-- next to the calendar: moved freely while unlocked (its menu)
		if self.byClock then
			if self.unlocked then
				self:SetMovable(true)
				self:StartMoving()
				self.moving = true
			end
			return
		end
		self:LockHighlight()
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local px, py = GetCursorPosition()
			local scale = Minimap:GetEffectiveScale()
			if mx and px then
				ns.db.trackingAngle = math.deg(math.atan2(py / scale - my, px / scale - mx)) % 360
				PlaceTrackButton(self)
			end
		end)
	end)
	b:SetScript("OnDragStop", function(self)
		if self.moving then
			self.moving = nil
			self:StopMovingOrSizing()
			-- kept from the minimap's middle, in the day and night
			-- indicator's pixels (for the account), and placed from it again
			local cycle = Cycle()
			local bx, by = self:GetCenter()
			local mx, my = Minimap:GetCenter()
			if cycle and bx and mx then
				local ce, be, me = cycle:GetEffectiveScale(), self:GetEffectiveScale(), Minimap:GetEffectiveScale()
				ns.db.trackerAt = {
					x = (bx * be - mx * me) / ce,
					y = (by * be - my * me) / ce,
				}
			end
			PlaceTrackButton(self)
			return
		end
		self:SetScript("OnUpdate", nil)
		self:UnlockHighlight()
	end)
	-- unlocked: the arrow keys move it, 1 of the day and night button's
	-- pixels a press (Shift: 5), while the mouse is over it. The keys are
	-- bound only then (override bindings, out of combat), so they and every
	-- other key work as usual the rest of the time.
	local nudge = CreateFrame("Button", "SetGoTrackerNudge", UIParent)
	nudge:Hide()
	nudge:SetScript("OnClick", function(_, key)
		if InCombatLockdown() or not b.unlocked then
			return
		end
		local step = IsShiftKeyDown() and 5 or 1
		local dx = (key == "LEFT" and -1) or (key == "RIGHT" and 1) or 0
		local dy = (key == "DOWN" and -1) or (key == "UP" and 1) or 0
		-- from where it is now (opposite the indicator, when never moved)
		local at = ns.db.trackerAt
		if not at then
			local cycle = Cycle()
			local bx, by = b:GetCenter()
			local mx, my = Minimap:GetCenter()
			if not (cycle and bx and mx) then
				return
			end
			local ce, be, me = cycle:GetEffectiveScale(), b:GetEffectiveScale(), Minimap:GetEffectiveScale()
			at = { x = (bx * be - mx * me) / ce, y = (by * be - my * me) / ce }
		end
		ns.db.trackerAt = { x = (tonumber(at.x) or 0) + dx * step, y = (tonumber(at.y) or 0) + dy * step }
		PlaceTrackButton(b)
	end)
	b.ArrowKeys = function(self, on)
		if InCombatLockdown() then
			return
		end
		ClearOverrideBindings(nudge)
		if on then
			for _, key in ipairs({ "UP", "DOWN", "LEFT", "RIGHT" }) do
				SetOverrideBindingClick(nudge, true, key, "SetGoTrackerNudge", key)
				SetOverrideBindingClick(nudge, true, "SHIFT-" .. key, "SetGoTrackerNudge", key)
			end
		end
	end
	b:SetScript("OnEnter", TrackTooltip)
	b:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	-- the arrow keys, while the mouse is over it (after the tooltip's own
	-- scripts, which would replace these)
	b:HookScript("OnEnter", function(self)
		if self.unlocked and self.byClock then
			self:ArrowKeys(true)
		end
	end)
	b:HookScript("OnLeave", function(self)
		self:ArrowKeys(false)
	end)
	b:HookScript("PostClick", function(self, button, down)
		if button == "RightButton" and not down then
			TrackMenu(self)
		end
	end)
	b:Hide()
	trackButton = b
	local watch = CreateFrame("Frame")
	watch:RegisterEvent("SPELLS_CHANGED")
	watch:RegisterEvent("PLAYER_REGEN_ENABLED")
	-- combat: the arrow keys go back to the game first
	watch:RegisterEvent("PLAYER_REGEN_DISABLED")
	-- the day and night button is placed after the login: placed from it again
	watch:RegisterEvent("PLAYER_ENTERING_WORLD")
	pcall(watch.RegisterEvent, watch, "EDIT_MODE_LAYOUTS_UPDATED")
	watch:RegisterUnitEvent("UNIT_AURA", "player")
	watch:SetScript("OnEvent", function(_, event)
		if event == "PLAYER_REGEN_DISABLED" then
			b:ArrowKeys(false)
			return
		end
		if event == "PLAYER_ENTERING_WORLD" or event == "EDIT_MODE_LAYOUTS_UPDATED" then
			C_Timer.After(0, function()
				if not b.moving then
					PlaceTrackButton(b)
				end
			end)
			return
		end
		if event == "PLAYER_REGEN_ENABLED" then
			if trackPending then
				trackPending = false
				Try(UpdateTrack)
			end
			return
		end
		Try(UpdateTrack)
	end)
	return b
end

local function ApplyTracking()
	if not On(VAR_TRACK) and not trackButton then
		return
	end
	if not trackButton then
		if InCombatLockdown() then
			trackPending = true
			return
		end
		MakeTrackButton()
	end
	UpdateTrack()
end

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
		pendingCombat = true
		return
	end
	local b = MakeBagButton()
	if b then
		b:SetShown(On(VAR_BAGS))
	end
end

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
	local parts = { header.Background, header.Text, header.FilterButton, tracker.NineSlice, qButton, qShare }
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
		-- a new header: the block may now hold another quest; read again at
		-- the next pass over the tracker
		hooksecurefunc(block, "SetHeader", function(self)
			self.sgQuestID = nil
			ShowGlow(self, false)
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
	ShowGlow(block, On(VAR_QSHARED) and block:IsShown() and SharedWithGroup(id) or false)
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

--------------------------------------------------------------------------------
-- All of them, as the profile in use has them
--------------------------------------------------------------------------------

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

function ns.ApplyTweaks()
	if not ns.db then
		return
	end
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
	if ns.Refresh then
		Try(ns.Refresh)
	end
end

events:RegisterEvent("PLAYER_LOGIN")
pcall(events.RegisterEvent, events, "EDIT_MODE_LAYOUTS_UPDATED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
pcall(events.RegisterEvent, events, "CVAR_UPDATE")
events:SetScript("OnEvent", function(self, event, arg1)
	if event == "EDIT_MODE_LAYOUTS_UPDATED" then
		-- after Blizzard has laid the bars out for it
		C_Timer.After(0, LayoutChanged)
	elseif event == "PLAYER_LOGIN" then
		-- after the bars are laid out, and again once the graphics settle
		C_Timer.After(1, function()
			appliedLayout = (ns.db and LayoutKey()) or nil
			ns.ApplyTweaks()
		end)
		C_Timer.After(5, function()
			Try(ApplySparkles)
		end)
	elseif event == "PLAYER_REGEN_ENABLED" then
		if pendingCombat then
			pendingCombat = false
			ns.ApplyTweaks()
		end
	elseif event == "CVAR_UPDATE" and not writing and ns.db and type(arg1) == "string"
		and SPARKLE_WATCH[arg1:lower()] and On(VAR_SPARKLES) then
		C_Timer.After(1, function()
			Try(ApplySparkles)
		end)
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
		showRep = false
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
		showRep = false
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
