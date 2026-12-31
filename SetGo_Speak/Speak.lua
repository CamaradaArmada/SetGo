local ADDON, ns = ...

--------------------------------------------------------------------------------
-- LAYOUT: every size and distance in pixels, in one place, to fine tune by
-- hand. Change a number, save, /reload.
--
-- Margins are { left, right, top, bottom }: how far a frame reaches past what
-- it surrounds. A bigger number pushes that side out, a negative one pulls it
-- in.
--------------------------------------------------------------------------------

local LAYOUT = {
	-- Look "Soft": the damage meter's soft background
	soft = {
		body = { 12, 12, 6, 8 }, -- around the messages
		expand = { 12, 12, 8, 8 }, -- around the expanded chat
		expandBox = -4, -- from it down to the typing box (negative: closer)
		editBox = { 0, 0, -4, -4 }, -- around the typing box
		-- the typing box without and with the cursor in it
		editBoxAlpha = { rest = 0.25, focus = 0.5 },
		-- where the tabs sit: x sideways (negative to the left), y up
		-- (negative down)
		tabs = { x = -8, y = 0 },
	},
	-- Look "Bordered": the tooltip's border
	bordered = {
		body = { 6, 2, 2, 0 }, -- around the messages
		expand = { 0, 0, 0, 0 }, -- around the expanded chat
		expandBox = -4, -- from it down to the typing box (negative: closer)
		editBox = { -4, -4, -4, -4 }, -- around the typing box
		-- around each tab. The bottom number sets the gap between the tabs
		-- and the messages: lower it to open the gap, raise it to close it.
		tab = { -2, -2, -10, 0 },
		-- the typing box without and with the cursor in it
		editBoxAlpha = { rest = 0.6, focus = 0.85 },
		-- where the tabs sit: x sideways (negative to the left), y up
		-- (negative down)
		tabs = { x = -6, y = 4 },
	},
	-- (tabs, in both looks: higher than about 28 and Blizzard stops counting
	-- the tabs as part of the chat for its hover)
	-- the settings button, above the scroll bar of the main chat window
	button = {
		size = 20,
		x = 0, -- sideways from the middle of the scroll bar
		y = 2, -- up from the top of the scroll bar
	},
	-- top of the main window's scroll bar, down from the top of the chat (it
	-- leaves room for the button)
	scrollBarTop = -22,
	-- Bordered look: the border of the tabs that are not selected and of the
	-- typing box without the cursor (0 black, 1 full colour)
	dimBorder = 0.5,
}

--------------------------------------------------------------------------------

local L = {
	TITLE = "Speak!",
	SEC_LOOK = "Look",
	LOOK = "Style",
	LOOK_DESC = "Soft: the damage meter's soft background. Bordered: the tooltip's border around the messages, each tab and the typing box.",
	LOOK_SOFT = "Soft",
	LOOK_BORDERED = "Bordered",
	FONT = "Chat font",
	FONT_DESC = "The font of the chat messages, the typing box and the tab names. Only the game's own fonts. The size of the messages is the Chat text size option.",
	FONT_BLIZZARD = "Blizzard default",
	SEC_ALPHA = "Transparency",
	ALPHA_NOTE = "How visible each one is while the mouse is away from the chat.",
	BG_ALPHA = "Background",
	BG_ALPHA_DESC = "How visible the background is while the mouse is away from the chat. 100% is Blizzard's Opacity, in the menu of each chat window; 0% is fully transparent. With the mouse over the chat it is Blizzard's Opacity, or 25% if that is lower.",
	SEC_SIZE = "Text size",
	TABS_NOTE = "How visible the tabs are while the mouse is away from the chat. Over the chat they are always fully visible.",
	TAB_SELECTED = "Selected tab",
	TAB_OTHER = "Other tabs",
	TAB_SIZE = "Tab text size",
	TAB_SIZE_DESC = "The size of the tab names. The tabs grow with it.",
	MENU_CHANNELS = "Channels",
	MENU_SOCIAL = "Social",
	MENU_TTS = "Text to speech",
	MENU_MUTE = "Mute microphone",
	MENU_DEAFEN = "Mute voice chat",
	CHANNELS = "Expand the chat",
	TAB_NEW = "Tab %d",
	TAB_HISTORY = "Keep history",
	MENU_PIN = "When pinned",
	PIN_SOUND = "Alert sound",
	PIN_SOUND_NONE = "None",
	PIN_SOUND_WHISPER = "Whisper",
	PIN_SOUND_RAID = "Raid warning",
	PIN_SOUND_READY = "Ready check",
	PIN_FLASH = "Flash the game's icon on the task bar",
	SIDE_WHISPERS = "Whispers",
	NO_WHISPERS = "No whispers yet.",
	CONV_FAV = "Add to favorites",
	CONV_UNFAV = "Remove from favorites",
	CONV_CLOSE = "Close",
	MENU_SETTINGS = "Speak! settings",
	MENU_HIDE = "Hide from the main chat",
	HIDE_NONE = "No addon has written in the chat this session.",
	PRINT_COMMANDS = "Commands (/dump, /run)",
	PIN_OPACITY = "Background opacity",
	PIN_LOCK = "Lock the window",
	TAB_RENAME = "Rename...",
	NAME_PROMPT = "Name of the tab:",
	EMPTY_PICK = "This tab shows nothing yet. Right click its name, on the left, to choose its channels and messages.",
	MENU_CHANNELS = "Channels",
	ALL_CHANNELS = "All channels",
	MENU_GAME = "Game messages",
	MENU_PLAYERS = "Player chat",
	KIND_SYSTEM = "System",
	KIND_PRINT = "Commands and addons",
	KIND_LOOT = "Loot",
	KIND_MONEY = "Money",
	KIND_CURRENCY = "Currency",
	KIND_COMBAT_XP_GAIN = "Experience",
	KIND_COMBAT_HONOR_GAIN = "Honor",
	KIND_COMBAT_FACTION_CHANGE = "Reputation",
	KIND_SKILL = "Skill ups",
	KIND_TRADESKILLS = "Crafting",
	KIND_OPENING = "Opening",
	KIND_ACHIEVEMENT = "Achievements",
	KIND_GUILD_ACHIEVEMENT = "Guild achievements",
	KIND_PET_INFO = "Pet info",
	KIND_BG = "Battlegrounds",
	KIND_MONSTER = "Creatures",
	KIND_SAY = "Say",
	KIND_YELL = "Yell",
	KIND_EMOTE = "Emote",
	KIND_PARTY = "Party",
	KIND_RAID = "Raid",
	KIND_INSTANCE_CHAT = "Instance",
	KIND_GUILD = "Guild",
	KIND_OFFICER = "Officer",
	KIND_WHISPER = "Whispers",
	KIND_BN_WHISPER = "Battle.net",
	TAB_DELETE = "Delete",
	FILTER = "Filter",
	EMPTY = "No messages here yet.",
	SELECT_ALL = "All",
	SELECT_NONE = "None",
	COPY_N = "Copy (%d)",
	BACK = "Back",
	COPY_HINT = "Ctrl+C to copy, Esc to go back.",
	BINDING = "Expand the chat",
	SEC_CHANNELS = "Expanded chat",
	CHANNELS_NOTE = "A bigger window over the chat, with its tabs, your own tabs, your whispers and your friends online. It can show what the small chat doesn't, so that one can stay clean. Pin a tab to keep it on screen with the window closed.",
	KEY = "Key to expand the chat",
	KEY_DESC = "Expands the chat or closes it. Click, then press a key; right click clears it. It is also in the menu of the settings button.",
	OFF_IN_SETGO = "Speak! is switched off. Switch it on in SetGo!'s Modules window or in the game's Options, AddOns, SetGo!.",
	CHAT_SIZE = "Chat text size",
	CHAT_SIZE_DESC = "One size for the messages in every chat window. Each window: every window keeps the size set in Blizzard's chat menu. Changing it reloads the interface.",
	CHAT_SIZE_EACH = "Each window",
	POPUP_RELOAD_SIZE = "Reload the interface to change the chat text size?",
	OLD_CHAT = "SetGo! Speak!: the old SetGo_Chat is still installed. Its settings were copied. Delete the SetGo_Chat folder and reload; until then Speak! stays off.",
}
if GetLocale() == "ptBR" then
	L.SEC_LOOK = "Aspecto"
	L.LOOK = "Estilo"
	L.LOOK_DESC = "Esbatido: o fundo esbatido do damage meter. Com moldura: a moldura das tooltips à volta das mensagens, de cada separador e da caixa de escrita."
	L.LOOK_SOFT = "Esbatido"
	L.LOOK_BORDERED = "Com moldura"
	L.FONT = "Fonte do chat"
	L.FONT_DESC = "A fonte das mensagens, da caixa de escrita e dos nomes dos separadores. Só as fontes do jogo. O tamanho das mensagens é a opção Tamanho do texto do chat."
	L.FONT_BLIZZARD = "A da Blizzard"
	L.SEC_ALPHA = "Transparência"
	L.ALPHA_NOTE = "Quão visível fica cada um com o rato fora do chat."
	L.BG_ALPHA = "Fundo"
	L.BG_ALPHA_DESC = "Quão visível fica o fundo com o rato fora do chat. 100% é a Opacidade da Blizzard, no menu de cada janela de chat; 0% é totalmente transparente. Com o rato por cima do chat é a Opacidade da Blizzard, ou 25% se esta for menor."
	L.SEC_SIZE = "Tamanho do texto"
	L.TABS_NOTE = "Quão visíveis ficam os separadores com o rato fora do chat. Por cima do chat ficam sempre totalmente visíveis."
	L.TAB_SELECTED = "Separador seleccionado"
	L.TAB_OTHER = "Outros separadores"
	L.TAB_SIZE = "Tamanho da letra dos separadores"
	L.TAB_SIZE_DESC = "O tamanho dos nomes dos separadores. Os separadores crescem com ele."
	L.MENU_CHANNELS = "Canais"
	L.MENU_SOCIAL = "Social"
	L.MENU_TTS = "Texto para fala"
	L.MENU_MUTE = "Silenciar o microfone"
	L.MENU_DEAFEN = "Silenciar o chat de voz"
	L.CHANNELS = "Expandir o chat"
	L.TAB_NEW = "Separador %d"
	L.TAB_HISTORY = "Guardar histórico"
	L.MENU_PIN = "Quando fixado"
	L.PIN_SOUND = "Som de alerta"
	L.PIN_SOUND_NONE = "Nenhum"
	L.PIN_SOUND_WHISPER = "Sussurro"
	L.PIN_SOUND_RAID = "Aviso de raide"
	L.PIN_SOUND_READY = "Ready check"
	L.PIN_FLASH = "Piscar o ícone do jogo na barra de tarefas"
	L.SIDE_WHISPERS = "Sussurros"
	L.NO_WHISPERS = "Ainda não há sussurros."
	L.CONV_FAV = "Pôr nos favoritos"
	L.CONV_UNFAV = "Tirar dos favoritos"
	L.CONV_CLOSE = "Fechar"
	L.MENU_SETTINGS = "Definições do Speak!"
	L.MENU_HIDE = "Esconder do chat principal"
	L.HIDE_NONE = "Nenhum addon escreveu no chat nesta sessão."
	L.PRINT_COMMANDS = "Comandos (/dump, /run)"
	L.PIN_OPACITY = "Opacidade do fundo"
	L.PIN_LOCK = "Trancar a janela"
	L.TAB_RENAME = "Renomear..."
	L.NAME_PROMPT = "Nome do separador:"
	L.EMPTY_PICK = "Este separador ainda não mostra nada. Clica com o botão direito no nome dele, à esquerda, para escolheres os canais e as mensagens."
	L.MENU_CHANNELS = "Canais"
	L.ALL_CHANNELS = "Todos os canais"
	L.MENU_GAME = "Mensagens do jogo"
	L.MENU_PLAYERS = "Conversas de jogadores"
	L.KIND_SYSTEM = "Sistema"
	L.KIND_PRINT = "Comandos e addons"
	L.KIND_LOOT = "Saque"
	L.KIND_MONEY = "Dinheiro"
	L.KIND_CURRENCY = "Moedas"
	L.KIND_COMBAT_XP_GAIN = "Experiência"
	L.KIND_COMBAT_HONOR_GAIN = "Honra"
	L.KIND_COMBAT_FACTION_CHANGE = "Reputação"
	L.KIND_SKILL = "Perícias"
	L.KIND_TRADESKILLS = "Profissões"
	L.KIND_OPENING = "Abrir"
	L.KIND_ACHIEVEMENT = "Conquistas"
	L.KIND_GUILD_ACHIEVEMENT = "Conquistas da guilda"
	L.KIND_PET_INFO = "Animais"
	L.KIND_BG = "Campos de batalha"
	L.KIND_MONSTER = "Criaturas"
	L.KIND_SAY = "Dizer"
	L.KIND_YELL = "Gritar"
	L.KIND_EMOTE = "Emote"
	L.KIND_PARTY = "Grupo"
	L.KIND_RAID = "Raide"
	L.KIND_INSTANCE_CHAT = "Instância"
	L.KIND_GUILD = "Guilda"
	L.KIND_OFFICER = "Oficial"
	L.KIND_WHISPER = "Sussurros"
	L.KIND_BN_WHISPER = "Battle.net"
	L.TAB_DELETE = "Apagar"
	L.FILTER = "Filtro"
	L.EMPTY = "Ainda não há mensagens aqui."
	L.SELECT_ALL = "Todas"
	L.SELECT_NONE = "Nenhuma"
	L.COPY_N = "Copiar (%d)"
	L.BACK = "Voltar"
	L.COPY_HINT = "Ctrl+C para copiar, Esc para voltar."
	L.BINDING = "Expandir o chat"
	L.SEC_CHANNELS = "Chat expandido"
	L.CHANNELS_NOTE = "Uma janela maior por cima do chat, com os separadores dele, os teus, os sussurros e os amigos online. Pode mostrar o que o chat pequeno não mostra, para esse ficar limpo. Fixa um separador para o teres no ecrã com a janela fechada."
	L.KEY = "Tecla para expandir o chat"
	L.KEY_DESC = "Expande o chat ou fecha-o. Clica e carrega numa tecla; clique direito para a limpar. Também está no menu do botão de definições."
	L.OFF_IN_SETGO = "O Speak! está desligado. Liga-o na janela Módulos do SetGo! ou nas Opções do jogo, AddOns, SetGo!."
	L.CHAT_SIZE = "Tamanho do texto do chat"
	L.CHAT_SIZE_DESC = "Um só tamanho para as mensagens de todas as janelas do chat. Cada janela: cada uma fica com o tamanho escolhido no menu do chat da Blizzard. Mudar isto recarrega a interface."
	L.CHAT_SIZE_EACH = "Cada janela"
	L.POPUP_RELOAD_SIZE = "Recarregar a interface para mudar o tamanho do texto do chat?"
	L.OLD_CHAT = "SetGo! Speak!: o antigo SetGo_Chat ainda está instalado. As definições dele foram copiadas. Apaga a pasta SetGo_Chat e recarrega; até lá o Speak! fica desligado."
end

BINDING_HEADER_SETGO = BINDING_HEADER_SETGO or "SetGo!"
BINDING_NAME_SETGO_SPEAK_CHANNELS = L.BINDING

--------------------------------------------------------------------------------
-- A cleaner chat built on Blizzard's own pieces. Nothing polls: everything
-- follows Blizzard's chat functions through hooks.
--   Looks: our own textures, drawn around Blizzard's (hidden) art. Blizzard's
--     chat colour and Opacity still apply.
--   Font: the same way Blizzard sets the chat size (a font file on each
--     window), with one of the game's fonts.
--   Tabs: the tab art is hidden and each name (and, in the Bordered look, its
--     border) is drawn by a frame of ours, so its visibility doesn't touch
--     Blizzard's tab values (Blizzard keeps those away from addons to avoid
--     taint). Hover follows Blizzard's own chat fade. The text size goes
--     through a font object on the tab, so Blizzard sizes the tab itself.
--   Buttons: Blizzard's chat menu button becomes a settings cog, and the other
--     buttons move into its menu through Blizzard's menu API.
--   Channels: a big window with the public channels, kept by Speak! even
--     when they are out of the chat windows. In the cog's menu and on a key.
-- SetGoSpeakDB: look, font, bgAlpha, tabSelected, tabOther,
--   tabSize
-- SetGoSpeakCharDB: history (the Channels window's messages)
-- SetGoSpeakDB.tabs: the Channels window's tabs
--------------------------------------------------------------------------------

-- the module's switch in SetGo! (kept from SetGo_Chat, so profiles still work)
local KEY = "chat"
local OpenSettings -- forward: Speak!'s page, from the chat's menu

local db
local FONTS = {
	{ value = "FRIZ", file = "Fonts\\FRIZQT__.TTF", label = "Friz Quadrata" },
	{ value = "ARIALN", file = "Fonts\\ARIALN.TTF", label = "Arial Narrow" },
	{ value = "MORPHEUS", file = "Fonts\\MORPHEUS.TTF", label = "Morpheus" },
	{ value = "SKURRI", file = "Fonts\\SKURRI.TTF", label = "Skurri" },
}

-- Blizzard's tab text size, read from the font the tabs use
local function BlizzardTabSize()
	local _, size = GameFontNormalSmall:GetFont()
	return math.floor((size or 10) + 0.5)
end

local DEFAULTS = {
	look = "bordered", font = "BLIZZARD", bgAlpha = 0.5,
	tabSelected = 0.5, tabOther = 0.25, tabSize = 12,
	chatSize = 0,
}

local function Get(key)
	local v = db and db[key]
	if v == nil then
		return DEFAULTS[key]
	end
	return v
end

local function Look()
	-- "tooltip": the Bordered look's first name
	local look = Get("look")
	return (look == "bordered" or look == "tooltip") and "bordered" or "soft"
end

local function FontFile()
	local key = Get("font")
	for _, f in ipairs(FONTS) do
		if f.value == key then
			return f.file
		end
	end
end

-- Blizzard's own list (read only, never changed here), or the default
-- windows before it exists
local DEFAULT_NAMES = {}
for i = 1, NUM_CHAT_WINDOWS or 10 do
	DEFAULT_NAMES[i] = "ChatFrame" .. i
end

local function ChatNames()
	if CHAT_FRAMES and #CHAT_FRAMES > 0 then
		return CHAT_FRAMES
	end
	return DEFAULT_NAMES
end

local function HasAtlas(atlas)
	return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) ~= nil
end

--------------------------------------------------------------------------------
-- Fades
--------------------------------------------------------------------------------

local function NewFade(region)
	region.fade = region:CreateAnimationGroup()
	region.fadeAlpha = region.fade:CreateAnimation("Alpha")
	region.fade:SetScript("OnFinished", function()
		region:SetAlpha(region.fadeTarget or region:GetAlpha())
	end)
end

local function FadeTo(region, target, duration)
	region.fade:Stop()
	region.fadeTarget = target
	local from = region:GetAlpha()
	if math.abs(from - target) < 0.01 or (duration or 0) <= 0 then
		region:SetAlpha(target)
		return
	end
	region.fadeAlpha:SetFromAlpha(from)
	region.fadeAlpha:SetToAlpha(target)
	region.fadeAlpha:SetDuration(duration)
	region.fade:Play()
end

--------------------------------------------------------------------------------
-- Skins: the textures of both looks around one thing (the messages, a tab or
-- the typing box), drawn on a host frame under its text.
--   Soft: one texture, the damage meter's soft background.
--   Bordered: Blizzard's tooltip nine slice, built by hand so it can hang off
--     any region with our margins.
--------------------------------------------------------------------------------

local SOFT = "common-dropdown-bg"
local TOOLTIP_LAYOUT = "TooltipDefaultLayout"
-- the same order and anchors as Blizzard's NineSliceUtil
local SLICES = {
	{ key = "TopLeftCorner", point = "TOPLEFT", corner = true },
	{ key = "TopRightCorner", point = "TOPRIGHT", corner = true },
	{ key = "BottomLeftCorner", point = "BOTTOMLEFT", corner = true },
	{ key = "BottomRightCorner", point = "BOTTOMRIGHT", corner = true },
	{ key = "TopEdge", point = "TOPLEFT", relativePoint = "TOPRIGHT", from = "TopLeftCorner", to = "TopRightCorner" },
	{ key = "BottomEdge", point = "BOTTOMLEFT", relativePoint = "BOTTOMRIGHT", from = "BottomLeftCorner", to = "BottomRightCorner" },
	{ key = "LeftEdge", point = "TOPLEFT", relativePoint = "BOTTOMLEFT", from = "TopLeftCorner", to = "BottomLeftCorner" },
	{ key = "RightEdge", point = "TOPRIGHT", relativePoint = "BOTTOMRIGHT", from = "TopRightCorner", to = "BottomRightCorner" },
}

local function TooltipLayout()
	local layout = NineSliceUtil and NineSliceUtil.GetLayout and NineSliceUtil.GetLayout(TOOLTIP_LAYOUT)
	if layout and layout.TopLeftCorner and HasAtlas(layout.TopLeftCorner.atlas) then
		return layout
	end
end

local function SetSliceAtlas(tex, atlas)
	local info = C_Texture.GetAtlasInfo(atlas)
	tex:SetHorizTile(info and info.tilesHorizontally or false)
	tex:SetVertTile(info and info.tilesVertically or false)
	if info then
		tex:SetAtlas(atlas, true)
	end
end

local Skin = {}
Skin.__index = Skin

-- host: the frame that draws it; sublevel: under the host's other art
function Skin.New(host, layer, sublevel)
	local self = setmetatable({ host = host, all = {}, fill = {} }, Skin)
	self.soft = host:CreateTexture(nil, layer, nil, sublevel)
	self.fill[self.soft] = true
	if HasAtlas(SOFT) then
		self.soft:SetAtlas(SOFT)
	end
	self.all[#self.all + 1] = self.soft
	local layout = TooltipLayout()
	if layout then
		self.tip = {}
		self.center = host:CreateTexture(nil, layer, nil, sublevel)
		self.fill[self.center] = true
		SetSliceAtlas(self.center, layout.Center.atlas)
		self.all[#self.all + 1] = self.center
		for _, s in ipairs(SLICES) do
			local tex = host:CreateTexture(nil, layer, nil, math.min(sublevel + 1, 7))
			SetSliceAtlas(tex, layout[s.key].atlas)
			self.tip[s.key] = tex
			self.all[#self.all + 1] = tex
		end
		self.layout = layout
	end
	for _, tex in ipairs(self.all) do
		NewFade(tex)
	end
	self.shown = true
	return self
end

-- margins = { left, right, top, bottom }, see LAYOUT
function Skin:Place(anchor, soft, tip)
	self.soft:ClearAllPoints()
	if soft then
		self.soft:SetPoint("TOPLEFT", anchor, "TOPLEFT", -soft[1], soft[3])
		self.soft:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", soft[2], -soft[4])
	end
	if not (self.tip and tip) then
		return
	end
	local l, r, t, b = tip[1], tip[2], tip[3], tip[4]
	local corner = { TOPLEFT = { -l, t }, TOPRIGHT = { r, t }, BOTTOMLEFT = { -l, -b }, BOTTOMRIGHT = { r, -b } }
	for _, s in ipairs(SLICES) do
		local tex = self.tip[s.key]
		tex:ClearAllPoints()
		if s.corner then
			tex:SetPoint(s.point, anchor, s.point, corner[s.point][1], corner[s.point][2])
		else
			tex:SetPoint(s.point, self.tip[s.from], s.relativePoint)
			tex:SetPoint(s.relativePoint, self.tip[s.to], s.point)
		end
	end
	local c = self.layout.Center
	self.center:ClearAllPoints()
	self.center:SetPoint("TOPLEFT", self.tip.TopLeftCorner, "BOTTOMRIGHT", c.x or 0, c.y or 0)
	self.center:SetPoint("BOTTOMRIGHT", self.tip.BottomRightCorner, "TOPLEFT", c.x1 or 0, c.y1 or 0)
end

-- which look's textures show; nil hides them all
function Skin:Show(look)
	self.look = look
	local on = self.shown
	self.soft:SetShown(on and look == "soft")
	if self.tip then
		local tip = on and look == "bordered"
		self.center:SetShown(tip)
		for _, tex in pairs(self.tip) do
			tex:SetShown(tip)
		end
	end
end

-- follows Blizzard's own background being shown or hidden
function Skin:SetVisible(on)
	self.shown = on and true or false
	self:Show(self.look)
end

-- the fill: Blizzard's chat colour
function Skin:SetColor(r, g, b)
	self.soft:SetVertexColor(r, g, b)
	if self.center then
		self.center:SetVertexColor(r, g, b)
	end
end

function Skin:SetBorderColor(r, g, b)
	if self.tip then
		for _, tex in pairs(self.tip) do
			tex:SetVertexColor(r, g, b)
		end
	end
end

-- border: the border's own alpha (active: full), or the fill's when nil
function Skin:FadeTo(alpha, duration, border)
	local fill = self.fill
	for _, tex in ipairs(self.all) do
		FadeTo(tex, (fill[tex] or not border) and alpha or border, duration)
	end
end

--------------------------------------------------------------------------------
-- The messages
--------------------------------------------------------------------------------

local BORDER = { "TopLeftTexture", "BottomLeftTexture", "TopRightTexture", "BottomRightTexture",
	"LeftTexture", "RightTexture", "BottomTexture", "TopTexture" }
local bodies = {} -- [chatFrame] = skin
local hovered = {} -- [chatFrame] = true while Blizzard shows it faded in
local typing -- the chat window whose typing box has the cursor
local Refresh -- forward: a window's frames to active or faded

-- active: the mouse over the chat (Blizzard's fade) or the cursor in its
-- typing box. Typing in a docked window counts for every docked window, the
-- way Blizzard's hover does. Only our frames follow it, Blizzard's fade is
-- left alone.
local function Active(chatFrame)
	if hovered[chatFrame] then
		return true
	end
	if not typing then
		return false
	end
	return typing == chatFrame or (typing.isDocked and chatFrame.isDocked and true) or false
end

-- Blizzard's Opacity for the window (what it fades back to)
local function BlizzardAlpha(chatFrame)
	return chatFrame.oldAlpha or DEFAULT_CHATFRAME_ALPHA or 0.25
end

-- mouse away: a share of Blizzard's Opacity
local function RestAlpha(chatFrame)
	return BlizzardAlpha(chatFrame) * Get("bgAlpha")
end

-- mouse over: Blizzard's own (its Opacity, at least 25%)
local function HoverAlpha(chatFrame)
	return math.max(BlizzardAlpha(chatFrame), DEFAULT_CHATFRAME_ALPHA or 0.25)
end

local function BodyAlpha(chatFrame)
	return Active(chatFrame) and HoverAlpha(chatFrame) or RestAlpha(chatFrame)
end

local function PlaceBody(chatFrame)
	local skin = bodies[chatFrame]
	local bg = _G[chatFrame:GetName() .. "Background"]
	if skin and bg then
		skin:Place(bg, LAYOUT.soft.body, LAYOUT.bordered.body)
		skin:Show(Look())
	end
end

local function StyleBody(name)
	local frame = _G[name]
	if not frame or bodies[frame] then
		return
	end
	-- Blizzard's hover fade skips hidden textures
	for _, part in ipairs(BORDER) do
		local tex = _G[name .. part]
		if tex then
			tex:Hide()
		end
		local button = _G[name .. "ButtonFrame" .. part]
		if button then
			button:Hide()
		end
	end
	local buttonBg = _G[name .. "ButtonFrameBackground"]
	if buttonBg then
		buttonBg:Hide()
	end
	-- Blizzard's background stays where it is (the resize button hangs off
	-- it) but draws nothing. Ours is drawn around it in its colour; its
	-- opacity is Blizzard's Opacity, or ours with the mouse over.
	local bg = _G[name .. "Background"]
	if not bg then
		return
	end
	local skin = Skin.New(frame, "BACKGROUND", -8)
	bodies[frame] = skin
	skin:SetColor(bg:GetVertexColor())
	skin:SetBorderColor(1, 1, 1)
	skin.shown = bg:IsShown()
	PlaceBody(frame)
	skin:FadeTo(bg:GetAlpha(), 0)
	bg:SetTexture(nil)
	hooksecurefunc(bg, "SetVertexColor", function(_, r, g, b)
		skin:SetColor(r, g, b)
	end)
	hooksecurefunc(bg, "Show", function()
		skin:SetVisible(true)
	end)
	hooksecurefunc(bg, "Hide", function()
		skin:SetVisible(false)
	end)
end

local function FadeBody(chatFrame, duration)
	local skin = bodies[chatFrame]
	if skin then
		-- mouse over: the border at full, whatever the background is
		skin:FadeTo(BodyAlpha(chatFrame), duration or 0, Active(chatFrame) and 1 or nil)
	end
end

local function StyleCombatLog()
	local tex = _G.CombatLogQuickButtonFrame_CustomTexture
	-- the chat background already reaches over the filter bar, so its own
	-- dark strip goes
	if tex and not tex.setGoSpeak then
		tex.setGoSpeak = true
		tex:SetAlpha(0)
	end
end

--------------------------------------------------------------------------------
-- The typing box
--------------------------------------------------------------------------------

local EDIT_ART = { "Left", "Mid", "Right" }
local edits = {} -- [editBox] = skin

local function UpdateEdit(box)
	local skin = edits[box]
	if not skin then
		return
	end
	local focus = box.setGoFocus
	local alpha = LAYOUT[Look()].editBoxAlpha
	-- with the cursor in it: the border at full, whatever the fill is
	skin:FadeTo(focus and alpha.focus or alpha.rest, 0, focus and 1 or nil)
	if focus and box.setGoColor then
		local c = box.setGoColor
		skin:SetBorderColor(c[1], c[2], c[3])
	else
		local d = LAYOUT.dimBorder
		skin:SetBorderColor(d, d, d)
	end
end

local function PlaceEdit(box)
	local skin = edits[box]
	if skin then
		skin:Place(box, LAYOUT.soft.editBox, LAYOUT.bordered.editBox)
		skin:Show(Look())
	end
end

local function StyleEdit(name)
	local box = _G[name .. "EditBox"]
	if not box or edits[box] then
		return
	end
	-- Blizzard shows and hides its own art; it just can't be seen
	for _, part in ipairs(EDIT_ART) do
		local tex = _G[box:GetName() .. part]
		if tex then
			tex:SetAlpha(0)
		end
	end
	for _, key in ipairs({ "focusLeft", "focusMid", "focusRight" }) do
		if box[key] then
			box[key]:SetAlpha(0)
		end
	end
	local skin = Skin.New(box, "BACKGROUND", -8)
	edits[box] = skin
	skin:SetColor(0, 0, 0)
	PlaceEdit(box)

	-- focus: Blizzard shows its focus art, in the colour of the chat type
	-- at login Blizzard opens and closes the box once; with the classic chat
	-- style the focus art stays marked as shown on the hidden box, so only a
	-- box that is really open counts
	box.setGoFocus = (box:IsVisible() and box.focusLeft and box.focusLeft:IsShown()) and true or false
	if box.focusLeft then
		local r, g, b = box.focusLeft:GetVertexColor()
		box.setGoColor = { r or 1, g or 1, b or 1 }
	end
	if box.SetFocusRegionsShown then
		-- Blizzard shows its focus art when the box opens and hides it when
		-- the box closes; with the classic chat style it just hides the box
		local function Focus(shown)
			shown = shown and true or false
			if box.setGoFocus == shown then
				return
			end
			box.setGoFocus = shown
			UpdateEdit(box)
			-- the chat it types into is active while it has the cursor
			local frame = box.chatFrame or _G[(box:GetName():gsub("EditBox$", ""))]
			if shown then
				typing = frame
			elseif typing == frame then
				typing = nil
			end
			if Refresh then
				local duration = shown and (CHAT_FRAME_FADE_TIME or 0.15) or (CHAT_FRAME_FADE_OUT_TIME or 2)
				for _, name in ipairs(ChatNames()) do
					if _G[name] then
						Refresh(_G[name], duration)
					end
				end
			end
		end
		hooksecurefunc(box, "SetFocusRegionsShown", function(_, shown)
			Focus(shown)
		end)
		box:HookScript("OnHide", function()
			Focus(false)
		end)
	end
	if box.SetFocusRegionVertexColors then
		hooksecurefunc(box, "SetFocusRegionVertexColors", function(_, color)
			if color and color.r then
				local c = box.setGoColor or {}
				c[1], c[2], c[3] = color.r, color.g, color.b
				box.setGoColor = c
				UpdateEdit(box)
			end
		end)
	end
	UpdateEdit(box)
end

--------------------------------------------------------------------------------
-- Font
--------------------------------------------------------------------------------

-- A font file set by an addon has only its own letters: Friz Quadrata, no
-- Cyrillic. The file for a text with others: the chat's own for Cyrillic and
-- Greek, the game's for Korean and Chinese. nil: any will do.
function Skin.FileFor(text)
	if type(text) ~= "string" or issecretvalue and issecretvalue(text) then
		return nil
	end
	if text:find("[\206-\211][\128-\191]") then
		return "Fonts\\ARIALN.TTF"
	elseif text:find("[\234-\237][\128-\191][\128-\191]") then
		return "Fonts\\2002.TTF"
	elseif text:find("[\227-\233][\128-\191][\128-\191]") then
		return "Fonts\\ARHei.ttf"
	end
end

-- a message frame: each line in the file its text needs, after the game has
-- filled them. The lines are used again for other texts: changed ones go back.
local otherFile, watched = setmetatable({}, { __mode = "k" }), {}
function Skin.Alphabets(frame)
	if watched[frame] or not frame.AddOnDisplayRefreshedCallback then
		return
	end
	watched[frame] = true
	frame:AddOnDisplayRefreshedCallback(function(f)
		for _, line in ipairs(f.visibleLines or {}) do
			local file = line.messageInfo and Skin.FileFor(line.messageInfo.message)
			if file or otherFile[line] then
				local own, size, flags = f:GetFont()
				if own and size then
					line:SetFont(file or own, size, flags or "")
					otherFile[line] = file
				end
			end
		end
	end)
end

local original = {} -- [fontInstance] = Blizzard's file, to go back to

-- forceSize: the messages' size (Chat text size), else the object's own
local function SetFontOn(object, forceSize)
	if not object or not object.GetFont then
		return
	end
	local file, size, flags = object:GetFont()
	if not size then
		return
	end
	if original[object] == nil then
		original[object] = file or false
	end
	local want = FontFile() or original[object] or file
	local wantSize = forceSize or size
	if want and (want ~= file or math.abs(wantSize - size) > 0.01) then
		object:SetFont(want, wantSize, flags)
	end
end

-- the box to write in, and the name before it ("To ...:"): in the file their
-- letters need. A name the game hides from addons can have any: the chat's
-- own font. With Blizzard's font there is nothing to do.
local function BoxFont(object)
	local own = FontFile()
	local file, size, flags = object:GetFont()
	if not (own and file and size) then
		return
	end
	local text = object:GetText()
	local want
	if issecretvalue and issecretvalue(text) then
		want = "Fonts\\ARIALN.TTF"
	else
		want = Skin.FileFor(text) or own
	end
	if want:lower() ~= file:lower() then
		object:SetFont(want, size, flags)
	end
end

local boxesWatched = {}
function Skin.WatchBox(box)
	if not boxesWatched[box] then
		boxesWatched[box] = true
		box:HookScript("OnTextChanged", BoxFont)
		if box.header then
			-- before Blizzard measures it to place the text after it
			hooksecurefunc(box.header, "SetText", BoxFont)
			hooksecurefunc(box.header, "SetFormattedText", BoxFont)
		end
	end
	BoxFont(box)
	if box.header then
		BoxFont(box.header)
	end
end

-- Chat text size: one size for every window's messages (0: each window
-- keeps Blizzard's own). Set on the window only, not saved in Blizzard's
-- chat settings, so going back to 0 (and a reload) gives each window its
-- own size again. Changing it reloads (see Items).
local function ChatSize()
	local n = tonumber(Get("chatSize"))
	if n and n > 0 then
		return n
	end
end

-- the text goes out softly at the top of a message frame instead of being
-- cut: a gradient on what holds its lines, so the background stays whole
-- Only for windows of ours: on Blizzard's chat windows it left a tab with none
-- of its text drawn, now and then, even set again each time the tab opened.
function Skin.TopFade(frame)
	local lines = frame.FontStringContainer
	if not (lines and lines.SetAlphaGradient and CreateVector2D) then
		return
	end
	local _, size = frame:GetFont()
	lines:SetAlphaGradient(0, CreateVector2D(0, (size or 14) * 2))
end

local Tabs -- forward

local function ApplyFont(name)
	local frame = _G[name]
	if not frame then
		return
	end
	SetFontOn(frame, ChatSize())
	Skin.Alphabets(frame)
	local box = _G[name .. "EditBox"]
	if box then
		SetFontOn(box)
		if box.header then
			SetFontOn(box.header)
		end
		Skin.WatchBox(box)
	end
	if Tabs then
		Tabs.Font(name)
	end
end

--------------------------------------------------------------------------------
-- Tabs: a frame of ours over each tab, with its name and its border
--------------------------------------------------------------------------------

local TAB_ART = { "Left", "Middle", "Right", "ActiveLeft", "ActiveMiddle", "ActiveRight",
	"HighlightLeft", "HighlightMiddle", "HighlightRight" }
local GLOW_FILE = "Interface\\ChatFrame\\ChatFrameTab-NewMessage"
local holder = CreateFrame("Frame", "SetGoSpeakTabNames", UIParent)
holder:SetAllPoints()
holder:SetFrameStrata("MEDIUM")
holder:SetFrameLevel(20)

local tabFont = CreateFont("SetGoSpeakTabFont")
local boxes = {} -- [tab] = our frame

local function Selected(chatFrame)
	if not chatFrame.isDocked then
		return true
	end
	return FCFDock_GetSelectedWindow and GENERAL_CHAT_DOCK and FCFDock_GetSelectedWindow(GENERAL_CHAT_DOCK) == chatFrame
end

local function TabRestAlpha(chatFrame)
	return Selected(chatFrame) and Get("tabSelected") or Get("tabOther")
end

-- Blizzard keeps whisper names secret and gives those tabs a fixed width
local function SecretName(chatFrame)
	return chatFrame.chatTarget and (chatFrame.chatType == "WHISPER" or chatFrame.chatType == "BN_WHISPER")
end

Tabs = {}

function Tabs.Get(tab)
	local box = boxes[tab]
	if box then
		return box
	end
	local blizzard = tab.GetFontString and tab:GetFontString()
	if not blizzard then
		return nil
	end
	box = CreateFrame("Frame", nil, holder)
	box:SetFrameLevel(holder:GetFrameLevel() + 1)
	box:SetAllPoints(tab)
	NewFade(box)
	box.skin = Skin.New(box, "BACKGROUND", -8)
	box.skin:SetColor(0, 0, 0)
	box.skin:Place(box, nil, LAYOUT.bordered.tab)

	local label = box:CreateFontString(nil, "OVERLAY")
	label:SetFontObject(blizzard:GetFontObject() or GameFontNormalSmall)
	label:SetPoint("CENTER", blizzard, "CENTER")
	label:SetText(blizzard:GetText() or "")
	label:SetTextColor(blizzard:GetTextColor())
	box.label = label
	-- the flashing copy on top, while the tab has unread messages
	local flash = box:CreateFontString(nil, "OVERLAY")
	flash:SetFontObject(label:GetFontObject())
	flash:SetPoint("CENTER", label, "CENTER")
	flash:SetText(label:GetText())
	flash:SetTextColor(blizzard:GetTextColor())
	flash:Hide()
	local pulse = flash:CreateAnimationGroup()
	pulse:SetLooping("BOUNCE")
	local a = pulse:CreateAnimation("Alpha")
	a:SetFromAlpha(0)
	a:SetToAlpha(1)
	a:SetDuration(0.8)
	box.flash, box.pulse = flash, pulse
	boxes[tab] = box

	-- Blizzard's own name stays, invisible; ours follows it
	blizzard:SetAlpha(0)
	hooksecurefunc(blizzard, "SetText", function(_, text)
		label:SetText(text or "")
		flash:SetText(text or "")
	end)
	hooksecurefunc(blizzard, "SetTextColor", function(_, r, g, b)
		label:SetTextColor(r, g, b)
		flash:SetTextColor(r, g, b)
	end)
	tab:HookScript("OnShow", function()
		box:Show()
	end)
	tab:HookScript("OnHide", function()
		box:Hide()
		flash:Hide()
	end)
	box:SetShown(tab:IsShown())
	for _, key in ipairs(TAB_ART) do
		local tex = tab[key]
		if tex then
			tex:SetAlpha(0)
		end
	end
	return box
end

-- the tab's width, the way Blizzard sizes it
local function Resize(tab, chatFrame)
	if not PanelTemplates_TabResize or SecretName(chatFrame) then
		return
	end
	if chatFrame.isDocked then
		-- the dock sizes the temporary tabs (whispers) to share the room
		if chatFrame.isStaticDocked then
			PanelTemplates_TabResize(tab, tab.sizePadding or 0)
		end
	else
		PanelTemplates_TabResize(tab, tab.sizePadding or 0, nil, nil, nil, tab.textWidth)
	end
end

-- the text size goes on the tab itself, so Blizzard sizes the tab to fit
function Tabs.Size(name)
	local tab = _G[name .. "Tab"]
	local chatFrame = _G[name]
	if not (tab and chatFrame and tab.SetNormalFontObject) then
		return
	end
	local size = Get("tabSize")
	local font = GameFontNormalSmall
	if size ~= BlizzardTabSize() then
		font = tabFont
	end
	if tab:GetNormalFontObject() ~= font then
		tab:SetNormalFontObject(font)
		Resize(tab, chatFrame)
	end
end

function Tabs.Font(name)
	local tab = _G[name .. "Tab"]
	local box = tab and boxes[tab]
	local blizzard = tab and tab.GetFontString and tab:GetFontString()
	if not (box and blizzard) then
		return
	end
	local file, size, flags = blizzard:GetFont()
	local want = FontFile() or file
	if want and size then
		box.label:SetFont(want, size, flags)
		box.flash:SetFont(want, size, flags)
	end
end

function Tabs.SetupFont()
	local file, _, flags = GameFontNormalSmall:GetFont()
	tabFont:CopyFontObject(GameFontNormalSmall)
	tabFont:SetFont(file, Get("tabSize"), flags)
end

function Tabs.Update(chatFrame, duration)
	local tab = _G[chatFrame:GetName() .. "Tab"]
	local box = tab and Tabs.Get(tab)
	if not box then
		return
	end
	box.skin:Show(Look() == "bordered" and "bordered" or nil)
	local c = Selected(chatFrame) and 1 or LAYOUT.dimBorder
	box.skin:SetBorderColor(c, c, c)
	FadeTo(box, Active(chatFrame) and 1 or TabRestAlpha(chatFrame), duration or 0)
end

function Tabs.UpdateAll()
	for _, name in ipairs(ChatNames()) do
		local frame = _G[name]
		if frame then
			Tabs.Update(frame, 0)
		end
	end
end

function Tabs.Glow()
	for tab in pairs(boxes) do
		if tab.glow then
			tab.glow:SetTexture(GLOW_FILE)
		end
	end
end

local function Alert(chatFrame, on)
	local tab = _G[chatFrame:GetName() .. "Tab"]
	local box = tab and Tabs.Get(tab)
	if not box then
		return
	end
	if on then
		box.flash:Show()
		box.pulse:Play()
	else
		box.pulse:Stop()
		box.flash:Hide()
	end
end

--------------------------------------------------------------------------------
-- Channels: a window for everything that isn't players talking to the
-- player: the public channels, system messages, loot, money, the output of
-- commands and addons, and the rest. The chat windows stay for talking.
--   Speak! keeps every message of these kinds it hears, also the ones taken
--   out of the chat windows in Blizzard's menu. Nothing polls: each message
--   arrives as an event (or, for commands and addons, as a line written to
--   the main chat window outside an event) and goes into a list with a
--   maximum size. The last ones go to the character's saved variables.
--   Tabs are the player's (SetGoSpeakDB.tabs), as in the chat: a right click
--   on the main tab makes a new one; the cog picks what each shows.
--   A search, and a box per message to copy the ones ticked (click,
--   Shift+click or drag). Addons can't write to the clipboard: they open as
--   text, already selected, for Ctrl+C.
-- SetGoSpeakCharDB.history: the messages kept between sessions
--------------------------------------------------------------------------------

local Channels = {}
-- everything else of the Board stays inside this block (Lua allows only so
-- many locals in one file's main body)
do
-- how many messages: per kind (or channel), and per person for whispers;
-- between sessions, and how old (seconds) they can be at login. A
-- favourite's whispers have no age.
local KEEP = {
	chat = { session = 1000, saved = 300, age = 86400 },
	whisper = { session = 500, saved = 200, age = 30 * 86400 },
}

-- the kinds of message, in the cog's order, with their chat events. The
-- game's go in a new main tab; the players' are there to choose.
local GAME = {
	{ key = "SYSTEM", events = { "CHAT_MSG_SYSTEM" } },
	{ key = "PRINT" }, -- commands and addons: lines written to the chat
	{ key = "LOOT", events = { "CHAT_MSG_LOOT" } },
	{ key = "MONEY", events = { "CHAT_MSG_MONEY" } },
	{ key = "CURRENCY", events = { "CHAT_MSG_CURRENCY" } },
	{ key = "COMBAT_XP_GAIN", events = { "CHAT_MSG_COMBAT_XP_GAIN" } },
	{ key = "COMBAT_HONOR_GAIN", events = { "CHAT_MSG_COMBAT_HONOR_GAIN" } },
	{ key = "COMBAT_FACTION_CHANGE", events = { "CHAT_MSG_COMBAT_FACTION_CHANGE" } },
	{ key = "SKILL", events = { "CHAT_MSG_SKILL" } },
	{ key = "TRADESKILLS", events = { "CHAT_MSG_TRADESKILLS" } },
	{ key = "OPENING", events = { "CHAT_MSG_OPENING" } },
	{ key = "ACHIEVEMENT", events = { "CHAT_MSG_ACHIEVEMENT" } },
	{ key = "GUILD_ACHIEVEMENT", events = { "CHAT_MSG_GUILD_ACHIEVEMENT" } },
	{ key = "PET_INFO", events = { "CHAT_MSG_PET_INFO" } },
	{ key = "BG", events = { "CHAT_MSG_BG_SYSTEM_HORDE", "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_NEUTRAL" } },
	{ key = "MONSTER", events = { "CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_EMOTE",
		"CHAT_MSG_MONSTER_WHISPER", "CHAT_MSG_RAID_BOSS_EMOTE", "CHAT_MSG_RAID_BOSS_WHISPER" } },
}
local PLAYERS = {
	{ key = "SAY", events = { "CHAT_MSG_SAY" } },
	{ key = "YELL", events = { "CHAT_MSG_YELL" } },
	{ key = "EMOTE", events = { "CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE" } },
	{ key = "PARTY", events = { "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER" } },
	{ key = "RAID", events = { "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING" } },
	{ key = "INSTANCE_CHAT", events = { "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER" } },
	{ key = "GUILD", events = { "CHAT_MSG_GUILD" } },
	{ key = "OFFICER", events = { "CHAT_MSG_OFFICER" } },
	{ key = "WHISPER", events = { "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM" } },
	{ key = "BN_WHISPER", events = { "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM" } },
}
local GROUP_OF = {} -- [event] = kind
for _, list in ipairs({ GAME, PLAYERS }) do
	for _, g in ipairs(list) do
		for _, event in ipairs(g.events or {}) do
			GROUP_OF[event] = g.key
		end
	end
end
-- the player types: a name to click and the class colour
local SPOKEN = {
	SAY = true, YELL = true, EMOTE = true, PARTY = true, PARTY_LEADER = true, RAID = true, RAID_LEADER = true,
	RAID_WARNING = true, INSTANCE_CHAT = true, INSTANCE_CHAT_LEADER = true, GUILD = true, OFFICER = true,
	WHISPER = true, WHISPER_INFORM = true, CHANNEL = true, ACHIEVEMENT = true, GUILD_ACHIEVEMENT = true,
}
-- the game leaves a %s in the line for the name
local NAMED = {
	ACHIEVEMENT = true, GUILD_ACHIEVEMENT = true, MONSTER_EMOTE = true, RAID_BOSS_EMOTE = true,
	RAID_BOSS_WHISPER = true,
}
-- the game writes the whole line itself: no "Name says:" in front
local WHOLE = {
	SYSTEM = true, LOOT = true, MONEY = true, CURRENCY = true, COMBAT_XP_GAIN = true, COMBAT_HONOR_GAIN = true,
	COMBAT_FACTION_CHANGE = true, SKILL = true, TRADESKILLS = true, OPENING = true, PET_INFO = true,
	BG_SYSTEM_HORDE = true, BG_SYSTEM_ALLIANCE = true, BG_SYSTEM_NEUTRAL = true, TEXT_EMOTE = true, PRINT = true,
}

local history = {} -- [source] = { entries, oldest first }; a source is a kind, "C:<channel>" or "W:<person>"
local everything = {} -- every entry, oldest first
local order = {} -- channel names, in the order they were first heard
local seq = 0

local function Secret(...)
	local secret = issecretvalue
	if not secret then
		return false
	end
	for i = 1, select("#", ...) do
		if secret((select(i, ...))) then
			return true
		end
	end
	return false
end

-- whispers: one conversation per person ("with": the name, or "BN:" and the
-- BattleTag). Kept between sessions (KEEP), the closed ones aside. bn is the
-- Battle.net id, another one each session: 0 until this one's is known (Names).
local convs = {} -- [with] = { with, name, short, class, guid, bn, fav, unread, at, closed }
local function Conversation(with, name, class, bn)
	local c = convs[with]
	if not c then
		c = { with = with }
		convs[with] = c
	end
	if c.bn == 0 and bn and bn ~= 0 then
		-- the messages from before, under the name of this session
		for _, entry in ipairs(name and history["W:" .. with] or {}) do
			entry.author = name
		end
	end
	if name and name ~= "" then
		c.name = name
		c.short = (not bn and Ambiguate) and Ambiguate(name, "short") or name
	end
	c.class = class or c.class
	c.bn = bn or c.bn
	c.closed = nil
	return c
end

-- a Battle.net friend's conversation, by BattleTag; by the session's id when
-- the game doesn't tell it, and then it isn't kept (Lasts)
local tags = {} -- [Battle.net id] = BattleTag
local function BNKey(id, tag)
	if tag == nil and not tags[id] and C_BattleNet and C_BattleNet.GetAccountInfoByID then
		local info = C_BattleNet.GetAccountInfoByID(id)
		tag = info and info.battleTag
	end
	if not Secret(tag) and type(tag) == "string" and tag:find("#", 1, true) then
		tags[id] = tag
	end
	return "BN:" .. (tags[id] or id)
end

local function Lasts(with)
	return not with:find("^BN:") or with:find("#", 1, true) ~= nil
end

-- "Name" of "BN:Name#1234": the name the game gives (Battle.net's own) is
-- only good for the session
local function TagName(with)
	return with:match("^BN:(.-)#")
end

-- the kept conversations with Battle.net friends: this session's id and
-- name. True if any was found.
local function Names()
	local wait = false
	for _, c in pairs(convs) do
		wait = wait or c.bn == 0 and not c.closed
	end
	if not (wait and BNGetNumFriends and C_BattleNet and C_BattleNet.GetFriendAccountInfo) then
		return false
	end
	local found = false
	for i = 1, BNGetNumFriends() or 0 do
		local info = C_BattleNet.GetFriendAccountInfo(i)
		if info and info.bnetAccountID and not Secret(info.accountName, info.bnetAccountID) and info.accountName then
			local with = BNKey(info.bnetAccountID, info.battleTag)
			local c = convs[with]
			if c and c.bn == 0 and not c.closed then
				Conversation(with, info.accountName, nil, info.bnetAccountID)
				found = true
			end
		end
	end
	return found
end

local function Plain(text)
	text = text:gsub("|c%x%x%x%x%x%x%x%x", "")
	text = text:gsub("|cn[^:|]*:", "")
	text = text:gsub("|r", "")
	text = text:gsub("|H.-|h(.-)|h", "%1")
	text = text:gsub("|T.-|t", "")
	text = text:gsub("|A.-|a", "")
	text = text:gsub("|K.-|k", "?")
	text = text:gsub("|n", " ")
	text = text:gsub("||", "|")
	return text
end

local function Hex(r, g, b)
	return ("%02x%02x%02x"):format((r or 1) * 255, (g or 1) * 255, (b or 1) * 255)
end

local function ClassHex(class)
	local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
	if c then
		return Hex(c.r, c.g, c.b)
	end
end

local function AddChannel(name)
	for _, n in ipairs(order) do
		if n == name then
			return
		end
	end
	order[#order + 1] = name
end

local function Remove(list, entry)
	for i = 1, #list do
		if list[i] == entry then
			table.remove(list, i)
			return i
		end
	end
end

-- the zone channels come as "General - Elwynn Forest": one name for every
-- zone ("General"). The player's own channels can't have spaces, so " - "
-- is only ever a zone.
local function ChannelKey(name)
	return name:match("^(.-) %- ") or name
end

local Alert -- forward: a pinned tab's sound

local function Add(entry, live)
	seq = seq + 1
	entry.seq = seq
	if entry.chan then
		AddChannel(entry.chan)
	end
	local source = entry.with and ("W:" .. entry.with) or entry.src
	local list = history[source]
	if not list then
		list = {}
		history[source] = list
	end
	list[#list + 1] = entry
	everything[#everything + 1] = entry
	if #list > (entry.with and KEEP.whisper or KEEP.chat).session then
		Remove(everything, table.remove(list, 1))
	end
	if live and Channels.watch then
		Channels.watch(entry)
	end
end

local function ClassOf(guid)
	if guid and guid ~= "" and GetPlayerInfoByGUID then
		local _, class = GetPlayerInfoByGUID(guid)
		return class
	end
end

local function Colour(kind)
	local info = ChatTypeInfo and ChatTypeInfo[kind]
	if info then
		return info.r, info.g, info.b
	end
	return 1, 1, 1
end

local function OnChannelMessage(text, author, _, _, _, _, _, index, base, _, _, guid)
	if type(text) ~= "string" or Secret(text, author, base) then
		return
	end
	if author and C_FriendList and C_FriendList.IsIgnored and C_FriendList.IsIgnored(author) then
		return
	end
	local chan = ChannelKey((base and base ~= "") and base or ("#" .. (index or "?")))
	local r, g, b = Colour("CHANNEL" .. (index or ""))
	Add({
		t = time(), text = text, author = author or "", class = ClassOf(guid), kind = "CHANNEL",
		src = "C:" .. chan, chan = chan, index = index, r = r, g = g, b = b,
	}, true)
end

local function OnMessage(event, text, author, _, _, _, _, _, _, _, _, _, guid, bnID)
	local group = GROUP_OF[event]
	if not group or type(text) ~= "string" or Secret(text, author) then
		return
	end
	local kind = event:sub(10)
	if SPOKEN[kind] and author and author ~= "" and C_FriendList and C_FriendList.IsIgnored
		and C_FriendList.IsIgnored(author) then
		return
	end
	local r, g, b = Colour(kind)
	local entry = {
		t = time(), text = text, author = type(author) == "string" and author or "", class = SPOKEN[kind] and ClassOf(guid) or nil,
		kind = kind, src = group, r = r, g = g, b = b,
	}
	-- a whisper, to or from someone: their conversation
	if group == "WHISPER" or group == "BN_WHISPER" then
		local bn = group == "BN_WHISPER" and type(bnID) == "number" and bnID or nil
		local with = bn and BNKey(bn) or entry.author
		if with ~= "" then
			local conv = Conversation(with, entry.author, entry.class, bn)
			conv.at = time()
			conv.guid = type(guid) == "string" and not Secret(guid) and guid ~= "" and guid or conv.guid
			if kind == "WHISPER" or kind == "BN_WHISPER" then
				-- how many
				conv.unread = (tonumber(conv.unread) or 0) + 1
			end
			entry.with = with
		end
	end
	Add(entry, true)
end

-- a line written to the main chat window outside a chat event: print, /dump
-- and the like (the chat's own lines come with their type's id). Which
-- addon wrote it is read from the call stack: the first addon that isn't
-- Blizzard's; none (the game's /dump, a /run) is the player's commands.
local COMMANDS = "\001commands"
local printers = {} -- [source] = true, the ones that wrote this session

local function PrintSource()
	local stack = debugstack and debugstack(2, 30, 0) or ""
	for addon in stack:gmatch("AddOns[/\\]([^/\\]+)[/\\]") do
		if addon ~= ADDON and not addon:find("^Blizzard_") then
			return addon
		end
	end
	return COMMANDS
end

local function Printed(text, r, g, b)
	if not Channels.on or type(text) ~= "string" or Secret(text) or text == "" then
		return
	end
	local ok, from = pcall(PrintSource)
	from = ok and from or COMMANDS
	printers[from] = true
	Add({ t = time(), text = text, author = "", kind = "PRINT", src = "PRINT", r = r or 1, g = g or 1, b = b or 1 }, true)
	return from
end

local function OnPrint(_, text, r, g, b, id)
	if id == nil then
		Printed(text, r, g, b)
	end
end

-- hiding an addon's lines from the main chat: its AddMessage goes through
-- Speak! first, only once the player hides one (the lines still come here)
local wrapped = false
local function Hidden(from)
	return type(db.hidePrint) == "table" and db.hidePrint[from] and true or false
end

local function WrapChat()
	local frame = DEFAULT_CHAT_FRAME or ChatFrame1
	if wrapped or not (frame and frame.AddMessage) then
		return
	end
	wrapped = true
	local original = frame.AddMessage
	frame.AddMessage = function(self, text, r, g, b, id, ...)
		if id == nil and Channels.on and type(text) == "string" and not Secret(text) then
			local ok, from = pcall(PrintSource)
			if ok and Hidden(from) then
				printers[from] = true
				Add({ t = time(), text = text, author = "", kind = "PRINT", src = "PRINT", r = r or 1, g = g or 1, b = b or 1 }, true)
				return
			end
		end
		return original(self, text, r, g, b, id, ...)
	end
end

-- the messages kept from the last session, the old ones left out
local function Load(saved)
	if type(saved) ~= "table" then
		return
	end
	local now = time()
	local all = {}
	local function Fresh(e)
		local c = e.with and convs[e.with]
		if c and c.fav then
			return true
		end
		return now - e.t <= (e.with and KEEP.whisper or KEEP.chat).age
	end
	for _, list in pairs(saved) do
		if type(list) == "table" then
			for _, e in ipairs(list) do
				if type(e) == "table" and type(e.text) == "string" and type(e.t) == "number" and Fresh(e) then
					-- kept before the other kinds: a channel
					if not e.src then
						e.chan = ChannelKey(type(e.chan) == "string" and e.chan or "?")
						e.src, e.kind = "C:" .. e.chan, "CHANNEL"
					end
					all[#all + 1] = e
				end
			end
		end
	end
	table.sort(all, function(a, b)
		if a.t ~= b.t then
			return a.t < b.t
		end
		return (a.seq or 0) < (b.seq or 0)
	end)
	for _, e in ipairs(all) do
		Add(e, false)
	end
end

local function Save(wanted)
	local out = {}
	for src, list in pairs(history) do
		local first = math.max(1, #list - (list[1] and list[1].with and KEEP.whisper or KEEP.chat).saved + 1)
		local keep = {}
		for i = first, #list do
			local e = list[i]
			keep[#keep + 1] = (not wanted or wanted(e)) and {
				t = e.t, seq = e.seq, text = e.text, author = e.with and TagName(e.with) or e.author, class = e.class, kind = e.kind,
				src = e.src, chan = e.chan, index = e.index, r = e.r, g = e.g, b = e.b, with = e.with,
			} or nil
		end
		if #keep > 0 then
			out[src] = keep
		end
	end
	return out
end

--------------------------------------------------------------------------------
-- How a message reads, in Blizzard's colours: [time] [channel] [name]: text,
-- or the game's own line
--------------------------------------------------------------------------------

-- words separated by commas; a link (Shift+click) counts by its name
local function Terms(filter)
	local terms = {}
	for word in (filter or ""):gmatch("[^,]+") do
		word = strtrim(Plain(word)):lower()
		if word ~= "" then
			terms[#terms + 1] = word
		end
	end
	return terms
end

local function Matches(entry, terms)
	if #terms == 0 then
		return true
	end
	local text = Plain(entry.text):lower()
	local name = (entry.author or ""):lower()
	for _, term in ipairs(terms) do
		if text:find(term, 1, true) or name:find(term, 1, true) then
			return true
		end
	end
	return false
end

-- the words found, in gold; only in text without links or colours, where
-- adding colour can't break anything
local MARK = "|cffffd100"
local function Mark(text, terms, line)
	if #terms == 0 or text:find("|", 1, true) then
		return text
	end
	local lower = text:lower()
	local out, pos = {}, 1
	while pos <= #text do
		local best, bestEnd
		for _, term in ipairs(terms) do
			local s, e = lower:find(term, pos, true)
			if s and (not best or s < best) then
				best, bestEnd = s, e
			end
		end
		if not best then
			break
		end
		out[#out + 1] = text:sub(pos, best - 1)
		out[#out + 1] = MARK .. text:sub(best, bestEnd) .. "|r" .. line
		pos = bestEnd + 1
	end
	out[#out + 1] = text:sub(pos)
	return table.concat(out)
end

local function Name(entry)
	local author = entry.author or ""
	if author == "" then
		return ""
	end
	if not SPOKEN[entry.kind] then
		return author
	end
	local short = Ambiguate and Ambiguate(author, "short") or author
	local hex = ClassHex(entry.class)
	local shown = hex and ("|cff" .. hex .. short .. "|r") or short
	return "|Hplayer:" .. author .. "|h" .. shown .. "|h"
end

-- bare: without who and where, for one that follows another of theirs
-- white: in a bubble, which has the colour and the time itself
local function Line(entry, terms, bare, white)
	local line = "|cff" .. (white and "ffffff" or Hex(entry.r, entry.g, entry.b))
	local parts = {}
	if not white and CHAT_TIMESTAMP_FORMAT and BetterDate then
		parts[#parts + 1] = BetterDate(CHAT_TIMESTAMP_FORMAT, entry.t)
	end
	local text = Mark(entry.text, terms or {}, line)
	local name = Name(entry)
	if bare then
		parts[#parts + 1] = text
	elseif entry.kind == "CHANNEL" then
		parts[#parts + 1] = entry.index and ("[%d. %s] "):format(entry.index, entry.chan) or ("[" .. entry.chan .. "] ")
		parts[#parts + 1] = "[" .. name .. "]: "
		parts[#parts + 1] = text
	elseif NAMED[entry.kind] and name ~= "" and text:find("%s", 1, true) then
		-- achievements, emotes of creatures: the name goes in the line
		parts[#parts + 1] = (text:gsub("%%s", (name:gsub("%%", "%%%%")), 1))
	else
		local fmt = name ~= "" and not WHOLE[entry.kind] and _G["CHAT_" .. entry.kind .. "_GET"]
		if type(fmt) == "string" then
			local ok, head = pcall(string.format, fmt, SPOKEN[entry.kind] and ("[" .. name .. "]") or name)
			if ok then
				parts[#parts + 1] = head
			end
		end
		parts[#parts + 1] = text
	end
	local full = table.concat(parts)
	-- in a font string |r goes back to white, not to the message's colour
	full = full:gsub("|r", "|r" .. line)
	return line .. full .. "|r"
end

-- does b go with a, the message before it: the same person in the same place
-- within five minutes (then bare is true too: no need to say who again), or
-- two lines of the game's own
local function Follows(a, b)
	if not a then
		return false, false
	end
	local plain, before = WHOLE[b.kind] or (b.author or "") == "", WHOLE[a.kind] or (a.author or "") == ""
	if plain or before then
		return plain and before or false, false
	end
	local same = a.kind == b.kind and a.author == b.author and a.chan == b.chan and b.t - a.t <= 300
	return same, same and SPOKEN[b.kind] and not NAMED[b.kind] and b.kind ~= "EMOTE" or false
end

--------------------------------------------------------------------------------
-- The window
--------------------------------------------------------------------------------

local function GameKinds()
	local set = {}
	for _, g in ipairs(GAME) do
		set[g.key] = true
	end
	return set
end

-- the player's tabs (SetGoSpeakDB.tabs): a name, the channels (nil: all of
-- them), the kinds of message and words a message must have
local function TabList()
	local tabs = db.tabs
	if type(tabs) ~= "table" or #tabs == 0 then
		tabs = { { name = GENERAL or "General", types = GameKinds() } }
		db.tabs = tabs
	end
	for i, t in ipairs(tabs) do
		-- tabs made before one name served every zone
		if type(t.channels) == "table" and not t.zoneFree then
			local set = {}
			for name in pairs(t.channels) do
				set[ChannelKey(name)] = true
			end
			t.channels = set
		end
		t.zoneFree = true
		-- tabs made before the other kinds: the main one gets the game's
		if type(t.types) ~= "table" then
			t.types = i == 1 and GameKinds() or {}
		end
	end
	return tabs
end

local function InTab(tab, entry)
	if entry.kind == "CHANNEL" then
		return not tab.channels or tab.channels[entry.chan] and true or false
	end
	return tab.types[entry.src] and true or false
end

-- a new message on the pinned tab: its sound (not more than one every 10
-- seconds) and, if chosen, the game's icon flashing on the task bar
local SOUNDS = {
	{ key = "whisper", kit = "TELL_MESSAGE" },
	{ key = "raid", kit = "RAID_WARNING" },
	{ key = "ready", kit = "READY_CHECK" },
}
local lastAlert = 0
function Alert(tab)
	local now = GetTime()
	if tab.sound and now - lastAlert >= 10 and SOUNDKIT then
		for _, sound in ipairs(SOUNDS) do
			if sound.key == tab.sound and SOUNDKIT[sound.kit] then
				PlaySound(SOUNDKIT[sound.kit], "Master")
				lastAlert = now
			end
		end
	end
	if tab.flash and FlashClientIcon then
		FlashClientIcon()
	end
end

-- a name or words, in Blizzard's pop-up with a box
StaticPopupDialogs["SETGO_SPEAK_TEXT"] = {
	text = "%s",
	button1 = ACCEPT or OKAY,
	button2 = CANCEL,
	hasEditBox = true,
	maxLetters = 200,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
	OnShow = function(self, data)
		local box = self.editBox or self.EditBox
		if box and data then
			box:SetText(data.value or "")
			box:HighlightText()
			box:SetFocus()
		end
	end,
	OnAccept = function(self, data)
		local box = self.editBox or self.EditBox
		if box and data then
			data.apply(strtrim(box:GetText() or ""))
		end
	end,
	EditBoxOnEnterPressed = function(self)
		local dialog = self:GetParent()
		local data = dialog and dialog.data
		if data then
			data.apply(strtrim(self:GetText() or ""))
		end
		dialog:Hide()
	end,
	EditBoxOnEscapePressed = function(self)
		self:GetParent():Hide()
	end,
}

local function Ask(question, value, apply)
	StaticPopup_Show("SETGO_SPEAK_TEXT", question, nil, { value = value, apply = apply })
end

-- the channels to choose from: the ones joined now, then any other heard
local function ChannelChoices()
	if GetChannelList then
		local list = { GetChannelList() }
		for i = 1, #list, 3 do
			local name = list[i + 1]
			if type(name) == "string" and name ~= "" then
				AddChannel(ChannelKey(name))
			end
		end
	end
	return order
end

-- a menu for every tab: which addons' lines leave the main chat
local function HideMenu(root)
	local sources = {}
	for from in pairs(printers) do
		sources[#sources + 1] = from
	end
	for from in pairs(type(db.hidePrint) == "table" and db.hidePrint or {}) do
		if not printers[from] then
			sources[#sources + 1] = from
		end
	end
	table.sort(sources, function(x, y)
		if x == COMMANDS or y == COMMANDS then
			return x == COMMANDS and y ~= COMMANDS
		end
		return x:lower() < y:lower()
	end)
	if #sources == 0 then
		root:CreateTitle(L.HIDE_NONE)
	end
	for _, from in ipairs(sources) do
		root:CreateCheckbox(from == COMMANDS and L.PRINT_COMMANDS or from, function()
			return Hidden(from)
		end, function()
			db.hidePrint = type(db.hidePrint) == "table" and db.hidePrint or {}
			db.hidePrint[from] = (not db.hidePrint[from]) or nil
			if db.hidePrint[from] then
				WrapChat()
			end
			return MenuResponse and MenuResponse.Refresh
		end)
	end
end

-- the conversations, favourites first, then the latest
local function ConvList()
	local list = {}
	for _, c in pairs(convs) do
		if not c.closed then
			list[#list + 1] = c
		end
	end
	table.sort(list, function(a, b)
		if (a.fav and true or false) ~= (b.fav and true or false) then
			return a.fav and true or false
		end
		return (a.at or 0) > (b.at or 0)
	end)
	return list
end

-- the window (Expand.lua)
function Channels.Toggle()
	if ns.expand then
		ns.expand.Toggle()
	end
end

-- kept between sessions: what a tab with its history on shows
local function KeepSaved(entry)
	if entry.with then
		local c = convs[entry.with]
		return c and not c.closed and Lasts(entry.with)
	end
	-- the expanded chat's own (Channels.Save asks for them once)
	for _, t in ipairs(Channels.saveTabs or {}) do
		if t.history ~= false and InTab(t, entry) then
			return true
		end
	end
	for _, t in ipairs(TabList()) do
		if t.history ~= false and InTab(t, entry) then
			return true
		end
	end
	return false
end

local listener
function Channels.Start()
	if Channels.on then
		return
	end
	Channels.on = true
	if not listener then
		listener = CreateFrame("Frame")
		listener:SetScript("OnEvent", function(_, event, ...)
			if event == "CHAT_MSG_CHANNEL" then
				OnChannelMessage(...)
			else
				OnMessage(event, ...)
			end
		end)
		-- the hooks stay; with the window off they do nothing
		local main = DEFAULT_CHAT_FRAME or ChatFrame1
		if main and main.AddMessage then
			hooksecurefunc(main, "AddMessage", OnPrint)
		end
		-- in the menu of the chat's button, Blizzard's or the cog
		if Menu and Menu.ModifyMenu then
			Menu.ModifyMenu("MENU_CHAT_SHORTCUTS", function(_, root)
				if Channels.on then
					root:CreateDivider()
					root:CreateButton(L.CHANNELS, Channels.Toggle)
				end
			end)
		end
	end
	listener:RegisterEvent("CHAT_MSG_CHANNEL")
	for event in pairs(GROUP_OF) do
		pcall(listener.RegisterEvent, listener, event)
	end
	if type(db.hidePrint) == "table" and next(db.hidePrint) then
		WrapChat()
	end
	if ns.expand then
		ns.expand.Start()
	end
end

-- the conversations, kept with the character (favs: before 28/12 only the
-- favourites were)
function Channels.Load(saved)
	local favs = SetGoSpeakCharDB and SetGoSpeakCharDB.favs
	if type(favs) == "table" then
		for with, c in pairs(favs) do
			if type(with) == "string" and type(c) == "table" then
				Conversation(with, c.name, c.class).fav = true
			end
		end
	end
	local kept = SetGoSpeakCharDB and SetGoSpeakCharDB.convs
	if type(kept) == "table" then
		local now = time()
		for with, c in pairs(kept) do
			if type(with) == "string" and type(c) == "table"
				and (c.fav or now - (tonumber(c.at) or 0) <= KEEP.whisper.age) then
				local conv = Conversation(with, c.name, c.class, with:find("^BN:") and 0 or nil)
				conv.fav, conv.at, conv.unread = c.fav, tonumber(c.at), tonumber(c.unread)
				conv.guid = type(c.guid) == "string" and c.guid or nil
			end
		end
	end
	Load(saved)
end
function Channels.Save()
	if SetGoSpeakCharDB then
		local kept = {}
		for with, c in pairs(convs) do
			if not c.closed and Lasts(with) then
				kept[with] = { name = TagName(with) or c.name, class = c.class, fav = c.fav, at = c.at, unread = c.unread, guid = c.guid }
			end
		end
		SetGoSpeakCharDB.convs = kept
		SetGoSpeakCharDB.favs = nil
	end
	if Channels.moreTabs then
		local ok, list = pcall(Channels.moreTabs)
		Channels.saveTabs = ok and list or nil
	end
	return Save(KeepSaved)
end

-- the key in Blizzard's Key Bindings, SetGo! section
function SetGo_SpeakChannels()
	if not SetGo.ModuleOn(KEY) then
		SetGo.Print(L.OFF_IN_SETGO)
		return
	end
	if not Channels.on then
		return -- the game is still loading
	end
	Channels.Toggle()
end

-- for the window (Expand.lua)
ns.board = {
	L = L,
	GAME = GAME,
	PLAYERS = PLAYERS,
	KindOf = GROUP_OF, -- [event] = kind
	On = function()
		return Channels.on
	end,
	Tabs = function()
		return Channels.on and TabList() or {}
	end,
	Entries = function()
		return everything
	end,
	InTab = InTab,
	Line = Line,
	Follows = Follows,
	TopFade = Skin.TopFade,
	-- the small chat's look on a frame of ours: its textures, colour and
	-- opacity. Fade(on, now, rest): on as with the mouse over the chat; rest:
	-- the opacity without it, nil as the chat's. With(region): fades along,
	-- shown only while on.
	-- big: the expanded chat, with its own margins
	Look = Look,
	BoxGap = function()
		return LAYOUT[Look()].expandBox
	end,
	Dress = function(frame, big)
		local d, along = {}, {}
		local skin = Skin.New(frame, "BACKGROUND", -8)
		skin:SetBorderColor(1, 1, 1)
		-- the soft one can be seen through: twice, for the text to be read
		-- over the game and the small chat
		local under = big and Skin.New(frame, "BACKGROUND", -8)
		local on, rest = false, nil
		function d.With(region)
			NewFade(region)
			along[#along + 1] = region
		end
		-- a button of ours as one of the chat's tabs: its name, its border and
		-- the flashing of a new message
		local tabs = {}
		local chatTab = ChatFrame1Tab
		local chatName = chatTab and chatTab:GetFontString()
		function d.Tab(b)
			NewFade(b)
			b:SetHeight(chatTab and chatTab:GetHeight() or 32)
			b.skin = Skin.New(b, "BACKGROUND", -8)
			b.skin:SetColor(0, 0, 0)
			b.skin:Place(b, nil, LAYOUT.bordered.tab)
			local y = -5
			if chatTab and chatName then
				local _, a = chatTab:GetCenter()
				local _, c = chatName:GetCenter()
				y = a and c and c - a or y
			end
			b.label = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			b.label:SetPoint("CENTER", 0, y)
			b.label:SetWordWrap(false)
			b.flash = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			b.flash:SetAllPoints(b.label)
			b.flash:SetWordWrap(false)
			b.flash:Hide()
			local pulse = b.flash:CreateAnimationGroup()
			pulse:SetLooping("BOUNCE")
			local fade = pulse:CreateAnimation("Alpha")
			fade:SetFromAlpha(0)
			fade:SetToAlpha(1)
			fade:SetDuration(0.8)
			function b.Name(text)
				b.label:SetText(text)
				b.flash:SetText(text)
			end
			function b.Unread(now)
				b.flash:SetShown(now)
				if now then
					pulse:Play()
				else
					pulse:Stop()
				end
			end
			tabs[#tabs + 1] = b
		end
		-- side by side over the frame, narrower when they don't fit
		function d.Row(row, room)
			local file, _, flags = GameFontNormalSmall:GetFont()
			file = FontFile() or file
			local sides, total = 20, 0
			if chatTab and chatName and chatName:GetStringWidth() > 0 then
				sides = math.max(12, chatTab:GetWidth() - chatName:GetStringWidth())
			end
			for _, b in ipairs(row) do
				local its = Skin.FileFor(b.label:GetText()) or file
				b.label:SetFont(its, Get("tabSize"), flags)
				b.flash:SetFont(its, Get("tabSize"), flags)
				b.label:SetWidth(0)
				b.wide = math.ceil(b.label:GetStringWidth()) + 1
				total = total + b.wide + sides + 1
			end
			local share = total > room and room / total or 1
			local at = LAYOUT[Look()].tabs or { x = 0, y = 0 }
			local border = Look() == "bordered" and "bordered" or nil
			for i, b in ipairs(row) do
				local w = math.max(sides + 8, (b.wide + sides) * share)
				b:SetWidth(w)
				b.label:SetWidth(math.min(b.wide, w - sides))
				b:ClearAllPoints()
				if i == 1 then
					b:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", at.x, at.y)
				else
					b:SetPoint("LEFT", row[i - 1], "RIGHT", 1, 0)
				end
				b.skin:Show(border)
				local c = b.selected and 1 or LAYOUT.dimBorder
				b.skin:SetBorderColor(c, c, c)
			end
			d.row, d.room = row, room
		end
		function d.Fade(now, atOnce, alpha)
			on, rest = now and true or false, alpha
			local a = rest or RestAlpha(ChatFrame1)
			-- the expanded chat keeps the one chosen for it
			if on and not big then
				a = math.max(a, HoverAlpha(ChatFrame1))
			end
			local time = atOnce and 0 or on and 0.25 or CHAT_FRAME_FADE_OUT_TIME or 2
			skin:FadeTo(a, time, on and 1 or nil)
			if under then
				under:FadeTo(math.max(0, 2 * a - 1), time)
			end
			for _, region in ipairs(along) do
				FadeTo(region, on and 1 or 0, time)
			end
			for _, b in ipairs(tabs) do
				-- a rest of 0: all of it goes, the tabs too
				FadeTo(b, on and 1 or rest == 0 and 0 or b.selected and Get("tabSelected") or Get("tabOther"), time)
			end
		end
		function d.Update()
			local look = Look()
			local around = big and "expand" or "body"
			skin:Place(frame, LAYOUT.soft[around], LAYOUT.bordered[around])
			skin:Show(look)
			if ChatFrame1Background then
				skin:SetColor(ChatFrame1Background:GetVertexColor())
			end
			if under then
				under:Place(frame, LAYOUT.soft[around])
				under:Show(look == "soft" and look or nil)
				if ChatFrame1Background then
					under:SetColor(ChatFrame1Background:GetVertexColor())
				end
			end
			if d.changed then
				d.changed()
			end
			if d.row then
				d.Row(d.row, d.room)
			end
			d.Fade(on, true, rest)
		end
		Channels.dressed[d] = true
		d.Update()
		return d
	end,
	Alert = Alert, -- { sound, flash }
	Terms = Terms,
	Matches = Matches,
	Plain = Plain,
	ChannelKey = ChannelKey,
	ChannelChoices = ChannelChoices,
	ClassHex = ClassHex,
	Ask = Ask,
	Convs = ConvList,
	Open = Conversation, -- with, name, class, bn
	BNKey = BNKey,
	Alphabets = Skin.Alphabets,
	FileFor = Skin.FileFor,
	Lasts = Lasts,
	Names = Names,
	Conv = function(with)
		return convs[with]
	end,
	HideMenu = HideMenu,
	-- where the window's own sizes are kept
	Store = function()
		db.expand = type(db.expand) == "table" and db.expand or {}
		return db.expand
	end,
	Watch = function(func)
		Channels.watch = func
	end,
	-- tabs of its own, whose messages are kept between sessions too
	MoreTabs = function(func)
		Channels.moreTabs = func
	end,
}

end -- the Board

--------------------------------------------------------------------------------
-- Buttons: the cog and its menu
--------------------------------------------------------------------------------

local COG = "common-dropdown-a-button-settings-%sshadowless"
local hidden = CreateFrame("Frame")
hidden:Hide()
local HIDE = { "ChatFrameChannelButton", "ChatFrameToggleVoiceDeafenButton", "ChatFrameToggleVoiceMuteButton",
	"QuickJoinToastButton", "TextToSpeechButtonFrame" }
local buttonsOn = false
local cog -- Blizzard's menu button, once it is ours

-- Speak!'s page in the modules' window, else SetGo!'s own page
function OpenSettings()
	if SetGo.OpenModules then
		SetGo.OpenModules(KEY)
	elseif SetGo.OpenOptions then
		SetGo.OpenOptions()
	end
end
ns.board.Settings = OpenSettings

local function LeatrixHidesButtons()
	return type(LeaPlusDB) == "table" and LeaPlusDB.NoChatButtons == "On"
end

-- Blizzard puts some of these back on its own parent when the chat goes
-- full screen (the world map) and back
local function HideButtons()
	for _, name in ipairs(HIDE) do
		local b = _G[name]
		if b and not (b.IsProtected and b:IsProtected()) then
			b:SetParent(hidden)
		end
	end
end

local function PlaceCog()
	if not cog then
		return
	end
	local B = LAYOUT.button
	cog:ClearAllPoints()
	cog:SetSize(B.size, B.size)
	local bar = ChatFrame1.ScrollBar
	if bar then
		cog:SetPoint("BOTTOM", bar, "TOP", B.x, B.y)
	else
		cog:SetPoint("TOPLEFT", ChatFrame1, "TOPRIGHT", B.x, B.y)
	end
end

local function SetupButtons()
	if buttonsOn or LeatrixHidesButtons() then
		return
	end
	local button = ChatFrameMenuButton
	if not (button and ChatFrame1 and HasAtlas(COG:format(""))) then
		return
	end
	buttonsOn = true
	cog = button
	cog:SetParent(ChatFrame1)
	-- top of the column: cog, then the scroll bar, then scroll to bottom
	local bar = ChatFrame1.ScrollBar
	if bar then
		local function Column(chatFrame)
			if chatFrame == ChatFrame1 then
				bar:SetPoint("TOPLEFT", ChatFrame1, "TOPRIGHT", 0, LAYOUT.scrollBarTop)
			end
		end
		Column(ChatFrame1)
		if FCF_UpdateScrollbarAnchors then
			hooksecurefunc("FCF_UpdateScrollbarAnchors", Column)
		end
	end
	PlaceCog()
	cog:SetNormalAtlas(COG:format(""))
	cog:SetPushedAtlas(COG:format("pressed-"))
	cog:SetHighlightAtlas(COG:format("hover-"), "BLEND")
	NewFade(cog)
	-- gone while the mouse is away from the chat
	cog:SetAlpha(Active(ChatFrame1) and 1 or 0)
	HideButtons()
	hooksecurefunc("FCF_SetFullScreenFrame", HideButtons)
	hooksecurefunc("FCF_ClearFullScreenFrame", HideButtons)

	if Menu and Menu.ModifyMenu then
		Menu.ModifyMenu("MENU_CHAT_SHORTCUTS", function(_, root)
			root:CreateDivider()
			root:CreateButton(L.MENU_CHANNELS, function()
				if ToggleChannelFrame then
					ToggleChannelFrame()
				end
			end)
			root:CreateButton(L.MENU_SOCIAL, function()
				if ToggleFriendsFrame then
					ToggleFriendsFrame()
				end
			end)
			if ToggleTextToSpeechFrame then
				root:CreateButton(L.MENU_TTS, function()
					ToggleTextToSpeechFrame()
				end)
			end
			root:CreateButton(L.MENU_SETTINGS, OpenSettings)
			local voice = C_VoiceChat
			if voice and voice.GetActiveChannelID and voice.GetActiveChannelID() then
				root:CreateCheckbox(L.MENU_MUTE, function()
					return voice.IsMuted()
				end, function()
					voice.ToggleMuted()
				end)
				root:CreateCheckbox(L.MENU_DEAFEN, function()
					return voice.IsDeafened()
				end, function()
					voice.ToggleDeafened()
				end)
			end
		end)
	end
end

--------------------------------------------------------------------------------
-- Tab positions: Blizzard anchors the docked tabs through the dock (once, when
-- the main window is set) and a loose window's tab on its own. Both are
-- anchored again here with the look's LAYOUT tabs added, right after Blizzard does it.
--------------------------------------------------------------------------------

local tabsMoved = false -- once moved, a look at 0 puts them back

local function TabOffset()
	local T = LAYOUT[Look()].tabs or { x = 0, y = 0 }
	if T.x ~= 0 or T.y ~= 0 then
		tabsMoved = true
	end
	return T.x, T.y, tabsMoved
end

local function PlaceDock(dock)
	local primary = dock and dock.primary
	local bg = primary and primary.Background
	local x, y, moved = TabOffset()
	if not (bg and moved) then
		return
	end
	dock:SetPoint("BOTTOMLEFT", bg, "TOPLEFT", x, y)
	dock:SetPoint("BOTTOMRIGHT", bg, "TOPRIGHT", x, y)
end

local function PlaceLooseTab(chatFrame, offset)
	local tab = chatFrame and _G[chatFrame:GetName() .. "Tab"]
	local bg = chatFrame and _G[chatFrame:GetName() .. "Background"]
	local x, y, moved = TabOffset()
	if not (tab and bg and moved) then
		return
	end
	tab:ClearAllPoints()
	tab:SetPoint("BOTTOMLEFT", bg, "TOPLEFT", (offset or 0) + 2 + x, y)
end

-- all the tabs where the current look wants them
local function PlaceTabs()
	PlaceDock(GENERAL_CHAT_DOCK)
	for _, name in ipairs(ChatNames()) do
		local frame = _G[name]
		if frame and not frame.isDocked then
			PlaceLooseTab(frame, 0)
		end
	end
end

local function SetupTabPositions()
	PlaceTabs()
	if FCFDock_SetPrimary then
		hooksecurefunc("FCFDock_SetPrimary", PlaceDock)
	end
	if FCF_SetTabPosition then
		hooksecurefunc("FCF_SetTabPosition", PlaceLooseTab)
	end
end

--------------------------------------------------------------------------------
-- Following Blizzard's chat
--------------------------------------------------------------------------------

local function SetupWindow(name)
	StyleBody(name)
	StyleEdit(name)
	local tab = _G[name .. "Tab"]
	if tab then
		Tabs.Get(tab)
		Tabs.Size(name)
	end
	ApplyFont(name)
end

-- the look changed: every skin shows the other textures
-- windows of ours dressed as the small chat (Dress, below)
Channels.dressed = {}
function Channels.DressAll()
	for d in pairs(Channels.dressed) do
		d.Update()
	end
end

local function ApplyLook()
	for frame in pairs(bodies) do
		PlaceBody(frame)
	end
	for box in pairs(edits) do
		PlaceEdit(box)
		UpdateEdit(box)
	end
	Tabs.UpdateAll()
	PlaceTabs()
	Channels.DressAll()
end

function Refresh(chatFrame, duration)
	FadeBody(chatFrame, duration)
	Tabs.Update(chatFrame, duration)
	if cog and chatFrame == ChatFrame1 then
		FadeTo(cog, Active(chatFrame) and 1 or 0, duration)
	end
end

local function Hover(chatFrame, on, duration)
	if not chatFrame or not chatFrame.GetName then
		return
	end
	hovered[chatFrame] = on or nil
	Refresh(chatFrame, duration)
end

local started = false
local function Start()
	if started then
		return
	end
	started = true
	Tabs.SetupFont()
	for _, name in ipairs(ChatNames()) do
		SetupWindow(name)
	end
	StyleCombatLog()
	Tabs.Glow()
	Tabs.UpdateAll()
	SetupButtons()
	SetupTabPositions()

	hooksecurefunc("FCF_FadeInChatFrame", function(chatFrame)
		Hover(chatFrame, true, CHAT_FRAME_FADE_TIME or 0.15)
	end)
	hooksecurefunc("FCF_FadeOutChatFrame", function(chatFrame)
		Hover(chatFrame, false, CHAT_FRAME_FADE_OUT_TIME or 2)
	end)
	-- Blizzard's Opacity
	hooksecurefunc("FCF_SetWindowAlpha", function(chatFrame)
		FadeBody(chatFrame, 0)
	end)
	hooksecurefunc("FCF_StartAlertFlash", function(chatFrame)
		Alert(chatFrame, true)
	end)
	hooksecurefunc("FCF_StopAlertFlash", function(chatFrame)
		Alert(chatFrame, false)
	end)
	if FCFDock_SelectWindow then
		hooksecurefunc("FCFDock_SelectWindow", Tabs.UpdateAll)
	end
	hooksecurefunc("FCF_SetChatWindowFontSize", function(_, chatFrame)
		chatFrame = chatFrame or (FCF_GetCurrentChatFrame and FCF_GetCurrentChatFrame())
		if chatFrame then
			ApplyFont(chatFrame:GetName())
		end
	end)
	hooksecurefunc("FCF_OpenTemporaryWindow", function()
		for _, name in ipairs(ChatNames()) do
			SetupWindow(name)
		end
		Tabs.Glow()
		Tabs.UpdateAll()
	end)
end

--------------------------------------------------------------------------------
-- Page in SetGo!
--------------------------------------------------------------------------------

local function Formatted(minValue, maxValue, steps, format)
	local formatters
	if MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then
		formatters = { [MinimalSliderWithSteppersMixin.Label.Right] = format }
	end
	return { minValue = minValue, maxValue = maxValue, steps = steps, formatters = formatters }
end

local function Percent(value)
	return ("%d%%"):format(math.floor((tonumber(value) or 0) * 100 + 0.5))
end

local function Whole(value)
	return ("%d"):format(math.floor((tonumber(value) or 0) + 0.5))
end

local function EachWindow(fn)
	return function()
		for _, name in ipairs(ChatNames()) do
			fn(name)
		end
		Channels.DressAll()
	end
end

local items
local function Items()
	if items then
		return items
	end
	local Pseudo = SetGo.Pseudo
	local function Setting(key, name, tip, apply)
		return Pseudo("SETGO_SPEAK_" .. key, name, tip, DEFAULTS[key], function()
			return Get(key)
		end, function(value)
			db[key] = value
			-- asleep (switched off in SetGo!): only the value is kept
			if apply and started then
				apply(value)
			end
		end)
	end
	local look = Setting("look", L.LOOK, L.LOOK_DESC, ApplyLook)
	local font = Setting("font", L.FONT, L.FONT_DESC, EachWindow(ApplyFont))
	-- changed on the page: a reload puts it on (a profile reloads by itself:
	-- .reload, read by SetGo!'s ApplyProfile)
	local chatSize = Setting("chatSize", L.CHAT_SIZE, L.CHAT_SIZE_DESC, function()
		if not SetGo.applyingModules then
			SetGo.ReloadLater(L.POPUP_RELOAD_SIZE)
		end
	end)
	chatSize.reload = true
	local bgAlpha = Setting("bgAlpha", L.BG_ALPHA, L.BG_ALPHA_DESC, function()
		for frame in pairs(bodies) do
			FadeBody(frame, 0)
		end
		Channels.DressAll()
	end)
	local function TabsChanged()
		Tabs.UpdateAll()
		Channels.DressAll()
	end
	local selected = Setting("tabSelected", L.TAB_SELECTED, L.TABS_NOTE, TabsChanged)
	local other = Setting("tabOther", L.TAB_OTHER, L.TABS_NOTE, TabsChanged)
	local tabSize = Setting("tabSize", L.TAB_SIZE, L.TAB_SIZE_DESC, function()
		Tabs.SetupFont()
		for _, name in ipairs(ChatNames()) do
			local tab = _G[name .. "Tab"]
			if tab and tab.SetNormalFontObject then
				-- the font object changed under the tab: set it again
				tab:SetNormalFontObject(GameFontNormalSmall)
			end
			Tabs.Size(name)
			if tab and _G[name] then
				Resize(tab, _G[name])
			end
			Tabs.Font(name)
		end
		Channels.DressAll()
	end)
	local function LookOptions()
		return { { value = "soft", label = L.LOOK_SOFT }, { value = "bordered", label = L.LOOK_BORDERED } }
	end
	local function FontOptions()
		local list = {}
		for _, f in ipairs(FONTS) do
			list[#list + 1] = { value = f.value, label = f.label }
		end
		list[#list + 1] = { value = "BLIZZARD", label = L.FONT_BLIZZARD }
		return list
	end
	-- Blizzard's chat sizes (its right click menu), each window's own first
	local function SizeOptions()
		local list = { { value = 0, label = L.CHAT_SIZE_EACH } }
		local sizes = type(CHAT_FONT_HEIGHTS) == "table" and CHAT_FONT_HEIGHTS or { 12, 14, 16, 18, 20, 22, 24 }
		local template = type(FONT_SIZE_TEMPLATE) == "string" and FONT_SIZE_TEMPLATE or "%d"
		for _, n in ipairs(sizes) do
			list[#list + 1] = { value = n, label = template:format(n) }
		end
		return list
	end
	local alpha = Formatted(0, 1, 20, Percent)
	items = {
		{ kind = "header", name = L.SEC_LOOK },
		{ kind = "dropdown", setting = look, settings = { look }, name = L.LOOK, tooltip = L.LOOK_DESC, options = LookOptions },
		{ kind = "dropdown", setting = font, settings = { font }, name = L.FONT, tooltip = L.FONT_DESC, options = FontOptions },
		{ kind = "header", name = L.SEC_ALPHA },
		{ kind = "note", name = L.ALPHA_NOTE },
		{ kind = "slider", setting = bgAlpha, settings = { bgAlpha }, name = L.BG_ALPHA, tooltip = L.BG_ALPHA_DESC, options = alpha },
		{ kind = "slider", setting = selected, settings = { selected }, name = L.TAB_SELECTED, tooltip = L.TABS_NOTE, options = alpha },
		{ kind = "slider", setting = other, settings = { other }, name = L.TAB_OTHER, tooltip = L.TABS_NOTE, options = alpha },
		{ kind = "header", name = L.SEC_SIZE },
		{ kind = "dropdown", setting = chatSize, settings = { chatSize }, name = L.CHAT_SIZE, tooltip = L.CHAT_SIZE_DESC, options = SizeOptions },
		{ kind = "slider", setting = tabSize, settings = { tabSize }, name = L.TAB_SIZE, tooltip = L.TAB_SIZE_DESC, options = Formatted(8, 18, 10, Whole) },
	}
	items[#items + 1] = { kind = "header", name = L.SEC_CHANNELS }
	items[#items + 1] = { kind = "note", name = L.CHANNELS_NOTE }
	items[#items + 1] = { kind = "keybind", action = "SETGO_SPEAK_CHANNELS", name = L.KEY, tooltip = L.KEY_DESC }
	return items
end

--------------------------------------------------------------------------------
-- Loading
--------------------------------------------------------------------------------

local function OldChatLoaded()
	return C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("SetGo_Chat")
end

-- the old module still here: take its settings once and stay off, so the two
-- never style the chat at the same time (it owns the SetGo! page meanwhile).
-- It loads before this one (the AddOns load in name order).
local oldChat = false

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_LOGOUT")
events:SetScript("OnEvent", function(_, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == ADDON then
			SetGoSpeakDB = type(SetGoSpeakDB) == "table" and SetGoSpeakDB or {}
			db = SetGoSpeakDB
			SetGoSpeakCharDB = type(SetGoSpeakCharDB) == "table" and SetGoSpeakCharDB or {}
			Channels.Load(SetGoSpeakCharDB.history)
			-- until 30/12 the expanded chat could be switched off
			db.channels = nil
			-- the Bordered look was first called Tooltip
			if db.look == "tooltip" then
				db.look = "bordered"
			end
			if not db.copied and type(SetGoChatDB) == "table" then
				for k, v in pairs(SetGoChatDB) do
					if db[k] == nil then
						db[k] = v
					end
				end
				db.copied = true
			end
			oldChat = OldChatLoaded() and true or false
			if not oldChat then
				SetGo.RegisterModule({ key = KEY, title = L.TITLE, items = Items })
			end
		elseif arg1 == "Blizzard_CombatLog" and started then
			StyleCombatLog()
		end
	elseif event == "PLAYER_LOGOUT" then
		-- only when it listened this session; otherwise what was kept stays
		if Channels.on and SetGoSpeakCharDB then
			SetGoSpeakCharDB.history = Channels.Save()
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		if oldChat then
			if not events.warned then
				events.warned = true
				print(L.OLD_CHAT)
			end
			return
		end
		-- switched off in SetGo!: only the settings page is here
		if not SetGo.ModuleOn(KEY) then
			return
		end
		Channels.Start()
		-- after Blizzard has set up the chat windows
		C_Timer.After(0, Start)
	end
end)
