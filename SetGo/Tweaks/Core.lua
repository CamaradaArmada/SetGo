local _, ns = ...
local L = ns.L
local Try = ns.Try

--------------------------------------------------------------------------------
-- UI Tweaks: small changes to Blizzard's interface, still experimental.
-- This file: the strings, where they are kept and the helpers; each Tweak in
-- a file of its own (Tweaks\*.lua), the page and the events last (Page.lua).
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
	NOTE = "The same for every profile and character on this account. The bars' art, the XP bar's width and the game menu's style go with the Edit Mode layout in use.",
	LOOT = "Loot",
	SPARKLES = "Quest item sparkles",
	SPARKLES_DESC = "Quest items on the ground always show the game's loot sparkle, even after a graphics preset turns it off. Switching it off takes effect after restarting the game (/reload is not enough). Forever Loot Sparkles does the same: you don't need both.",
	SPARKLES_MISSING = "This client doesn't have the setting.",
	SPARKLES_RESTART = "Restart the game to remove the quest item sparkles. /reload is not enough.",
	BARS = "Action bars",
	BARS_NOTE = "Action bar 1's art on other bars: the frame around the bar, the slot behind each button and, at the smallest padding, the dividers.",
	LAYOUT_NOW = "The bars' art, the XP bar's width and the game menu's style are kept for the Edit Mode layout in use: %s.",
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
	MICRO = "Game menu",
	MICRO_STYLE = "Style",
	MICRO_DEFAULT = "Default",
	MICRO_SIMPLE = "Simplified",
	MICRO_MONO = "Minimal Monochrome",
	MICRO_COLOR = "Minimal Colored",
	MICRO_PAD = "Spacing",
	MICRO_FADE = "Fade Icons",
	MICRO_FADE_DESC = "With a Minimal style: the icons at half opacity, as when the Esc menu is open, and in full while the mouse is over one.",
	MICRO_PAD_DESC = "Extra room between the buttons, in pixels. 0: as Blizzard has it. Not used with Default.",
	MICRO_DESC = "The small bar with the Character, Professions and other buttons. Default: as Blizzard has it. Simplified: the same buttons, without the bar's frame and background. Minimal: also without the buttons' art, each shows a simple icon instead, in grey (Monochrome) or in colour (Colored), lit up while the mouse is over it. Kept for the Edit Mode layout in use.",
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
	QFILTER_ZONES = "All Zones",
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
	T.NOTE = "Iguais em todos os perfis e personagens desta conta. A arte das barras, a largura da barra de XP e o estilo do menu do jogo vão com o layout do Edit Mode em uso."
	T.LOOT = "Saque"
	T.SPARKLES = "Brilho nos objectos de missão"
	T.SPARKLES_DESC = "Os objectos de missão no chão mostram sempre o brilho de saque do jogo, mesmo depois de um preset de gráficos o desligar. Desligar só faz efeito depois de reiniciar o jogo (/reload não chega). O Forever Loot Sparkles faz o mesmo: não precisas dos dois."
	T.SPARKLES_MISSING = "Este cliente não tem esta definição."
	T.SPARKLES_RESTART = "Reinicia o jogo para tirar o brilho dos objectos de missão. /reload não chega."
	T.BARS = "Barras de acção"
	T.BARS_NOTE = "A arte da barra de acção 1 noutras barras: a moldura à volta da barra, o fundo de cada botão e, com o espaçamento mínimo, os separadores."
	T.LAYOUT_NOW = "A arte das barras, a largura da barra de XP e o estilo do menu do jogo ficam guardados para o layout do Edit Mode em uso: %s."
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
	T.MICRO = "Menu do jogo"
	T.MICRO_STYLE = "Estilo"
	T.MICRO_DEFAULT = "Padrão"
	T.MICRO_SIMPLE = "Simplificado"
	T.MICRO_MONO = "Minimal monocromático"
	T.MICRO_COLOR = "Minimal a cores"
	T.MICRO_PAD = "Espaçamento"
	T.MICRO_FADE = "Ícones esbatidos"
	T.MICRO_FADE_DESC = "Com um estilo Minimal: os ícones a meia opacidade, como quando o menu do Esc está aberto, e a cheio com o rato por cima de um."
	T.MICRO_PAD_DESC = "Espaço a mais entre os botões, em píxeis. 0: como a Blizzard o tem. Não se usa com o Padrão."
	T.MICRO_DESC = "A barra pequena com os botões Personagem, Profissões e os outros. Padrão: como a Blizzard o tem. Simplificado: os mesmos botões, sem a moldura e o fundo da barra. Minimal: também sem a arte dos botões, cada um mostra um ícone simples, a cinzento (monocromático) ou a cores, que se acende com o rato por cima. Fica guardado para o layout do Edit Mode em uso."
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
	T.QFILTER_ZONES = "Todas as zonas"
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

-- (in a block: its helpers stay here)
local LayoutKey, Store
local layoutCache = {} -- key, stamp: the active layout's key, read once per frame
do

-- the ones kept per layout
local function LayoutVar(var)
	return var == "SETGO_TWEAK_XPBAR_WIDTH" or var == "SETGO_TWEAK_MICROMENU" or var == "SETGO_TWEAK_MICROPAD"
		or var == "SETGO_TWEAK_MICROFADE"
		or var:find("^SETGO_TWEAK_BARART_") ~= nil
end

-- the active Edit Mode layout: "preset:2" or "layout:<name>", read again
-- once per frame at most
function LayoutKey()
	-- Edit Mode open: the one it opened on (meanwhile the game may report
	-- another, and the tweaks went back to the default ones)
	if layoutCache.frozen then
		return layoutCache.frozen
	end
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
	-- (not "ns.GetLayouts and ns.GetLayouts()": "and" keeps only the list)
	if not ns.GetLayouts then
		return
	end
	local list, active = ns.GetLayouts()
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

-- shared with the other UI Tweaks files, loaded after this one
ns.TW = {
	T = T, LayoutKey = LayoutKey, Store = Store, layoutCache = layoutCache,
	On = On, Keep = Keep, Value = Value, KeepValue = KeepValue,
	-- a Tweak that had to wait for combat to end: all of them again then
	pendingCombat = false,
}