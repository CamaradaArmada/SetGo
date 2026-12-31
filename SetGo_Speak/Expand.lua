local _, ns = ...

--------------------------------------------------------------------------------
-- The chat, expanded: a bigger window opened over Blizzard's chat, and the
-- window of the pinned tabs. Speak.lua starts both (ns.expand).
--   Opened by its key or the menu of the chat's settings button. Esc closes
--   it.
--   On the left: the chat's own tabs, fixed (only what they show here can
--   be changed); then the player's own (the Board's), with a plus for a new
--   one, and these can be pinned; under them the friends online, and the
--   whispers with everyone else, one conversation per person.
--   The tabs show what Speak! keeps (ns.board, Speak.lua), so each
--   has its own filters (right click on it) and history. The chat's start with what
--   that chat window shows; changed here, they are kept for the character
--   (SetGoSpeakCharDB.windows) and the small chat stays as it was. The Combat
--   Log is a copy, line by line, of Blizzard's: the lines the game keeps
--   secret can't be shown by an addon, and a grey line stands for them.
--   The typing box is Blizzard's (its keys, its commands): only its place,
--   its width and where it writes are changed, and put back on closing. It
--   opens with the window, ready to type. A click on the channel's name, in
--   the box, chooses where to write (in the small chat's box too); a tab
--   keeps what was chosen in it. Before that it writes in its own channel or
--   chat, else in the channel its name has, else in Say.
--   The small chat's tabs have theirs in their right click menu, the same
--   choice as here: the box changes to it when the tab is changed.
--   The cog, next to close, is the window's: background opacity, lock and
--   the way to Speak!'s settings.
-- SetGoSpeakDB.expand: { width, height, noSide, alpha, locked }
--------------------------------------------------------------------------------

local T = {
	COPY = "Copy",
	SMALL = "Small chat",
	SMALL_NOTE = "Channels: right click its tab, Settings",
	SAME = "Same as the small chat",
	NEW = "New tab",
	PIN = "Pin on the screen",
	UNPIN = "Unpin",
	PIN_DESC = "A tab in the pinned window, on screen with the chat closed too.",
	PIN_OPEN = "Open in the expanded chat",
	HIDDEN = "(lines the game hides from addons)",
	TABS = "Chat",
	MINE = "My tabs",
	UP = "Move up",
	DOWN = "Move down",
	PIN_WINDOW = "Pinned tabs",
	PIN_WHICH = "Pin or unpin",
	PIN_NONE = "Unpin all (closes it)",
	PIN_FADE = "Fade out",
	PIN_FADE_DESC = "With the mouse away, the background, the border and the tabs go away. Only the messages stay.",
	ALIGN = "Text alignment",
	ALIGN_LEFT = "Left",
	ALIGN_CENTER = "Centre",
	ALIGN_RIGHT = "Right",
	OPTIONS = "Options",
	WINDOW = "Expanded chat",
	DEFAULT = "Default",
	TAB_CHANNEL = "Default channel",
	WRITE_IN = "Choose channel",
	WRITE_IN_DESC = "Click to choose where to write.",
	WRITE_NONE = "No default",
	FRIENDS = "Friends",
	FRIENDS_NONE = "No friends online.",
	FAV_DESC = "First in the list. The messages have no time limit.",
	SIDE_HIDE = "Hide the list",
	SIDE_SHOW = "Show the list",
	COPY_DESC = "Choose messages and copy them as text.",
	AWAY = "Away",
	BUSY = "Busy",
	OFFLINE = "Offline",
	OFFLINE_FOR = "Offline for %s",
	IN_APP = "In the Battle.net app",
	NOTE = "Note: %s",
	PICK = "Click or drag over the messages. Shift: all up to there.",
}
if GetLocale() == "ptBR" then
	T.COPY = "Copiar"
	T.FRIENDS_NONE = "Nenhum amigo online."
	T.FAV_DESC = "Primeiro na lista. As mensagens não têm limite de tempo."
	T.SMALL = "Chat pequeno"
	T.SMALL_NOTE = "Canais: clique direito no separador, Definições"
	T.SAME = "Igual ao chat pequeno"
	T.NEW = "Novo separador"
	T.PIN = "Fixar no ecrã"
	T.UNPIN = "Soltar"
	T.PIN_DESC = "Um separador na janela fixada, que fica no ecrã mesmo com o chat fechado."
	T.PIN_OPEN = "Abrir no chat expandido"
	T.HIDDEN = "(linhas que o jogo esconde dos addons)"
	T.MINE = "Meus separadores"
	T.UP = "Mover para cima"
	T.DOWN = "Mover para baixo"
	T.PIN_WINDOW = "Separadores fixados"
	T.PIN_WHICH = "Fixar ou soltar"
	T.PIN_NONE = "Soltar todos (fecha-a)"
	T.PIN_FADE = "Desvanecer"
	T.PIN_FADE_DESC = "Com o rato fora, o fundo, a borda e os separadores desaparecem. Só ficam as mensagens."
	T.ALIGN = "Alinhamento do texto"
	T.ALIGN_LEFT = "À esquerda"
	T.ALIGN_CENTER = "Ao centro"
	T.ALIGN_RIGHT = "À direita"
	T.OPTIONS = "Opções"
	T.WINDOW = "Chat expandido"
	T.DEFAULT = "Predefinida"
	T.TAB_CHANNEL = "Canal por defeito"
	T.WRITE_IN = "Escolher canal"
	T.WRITE_IN_DESC = "Clica para escolheres onde escrever."
	T.WRITE_NONE = "Sem canal por defeito"
	T.FRIENDS = "Amigos"
	T.SIDE_HIDE = "Esconder a lista"
	T.SIDE_SHOW = "Mostrar a lista"
	T.COPY_DESC = "Escolhe mensagens e copia-as como texto."
	T.AWAY = "Ausente"
	T.BUSY = "Ocupado"
	T.OFFLINE_FOR = "Offline há %s"
	T.IN_APP = "Na app da Battle.net"
	T.NOTE = "Nota: %s"
	T.PICK = "Clica ou arrasta por cima das mensagens. Shift: todas até ali."
end

local MAX = 1000 -- lines
local PICK_MAX = 500 -- lines to choose from in Copy
local MIN_W, MIN_H = 520, 260
local SIDE_W, ROW_H = 200, 22
-- the column's text: titles 14, tabs and people 12
local TITLE_FONT = GameFontNormalMed2 or GameFontNormal
local ROW_FONT = GameFontHighlight
local NOTE_FONT = GameFontDisable

local board = ns.board
local L = board.L
local panel, view
local tabs = {} -- { key, name, tab = what it shows, window (its chat's name), log, index (the Board's) }
local current -- one of them, or { key, conv }: a conversation
local filters = {} -- [key] = words, this session
local terms = {}
local last = {} -- [key] = { type, channel }: where the tab last wrote
local was -- the typing box as it was before opening
local hiddenRun = false
local copying = false

local function Secret(value)
	return issecretvalue ~= nil and issecretvalue(value) or false
end

local function Save(key, value)
	board.Store()[key] = value
end

local function Saved(key)
	return board.Store()[key]
end

local function Tip(b, title, text)
	b:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:SetText(type(title) == "function" and title() or title)
		if text then
			GameTooltip:AddLine(text, 1, 1, 1, true)
		end
		GameTooltip:Show()
	end)
	b:HookScript("OnLeave", GameTooltip_Hide)
end

--------------------------------------------------------------------------------
-- The small chat: which kinds of message each of its windows shows. Changed
-- through the game's own calls only: Blizzard's lists are read, never
-- written, so its chat isn't marked by the addon.
--------------------------------------------------------------------------------

-- the message groups of Blizzard's a kind is made of
local function Groups(kind)
	local list = {}
	for group, events in pairs(ChatTypeGroup or {}) do
		for _, event in pairs(events) do
			if board.KindOf[event] == kind then
				list[group] = events
				break
			end
		end
	end
	return list
end

local function SmallGroups(f)
	local set = {}
	local list = GetChatWindowMessages and { GetChatWindowMessages(f:GetID()) } or {}
	if #list == 0 then
		list = f.messageTypeList or {}
	end
	for _, group in pairs(list) do
		if type(group) == "string" then
			set[group:upper()] = true
		end
	end
	return set
end

local function SmallHas(f, kind)
	local on = SmallGroups(f)
	for group in pairs(Groups(kind)) do
		if on[group] then
			return true
		end
	end
	return false
end

local function SmallSet(f, kind, on)
	for group, events in pairs(Groups(kind)) do
		if on then
			AddChatWindowMessages(f:GetID(), group)
		else
			RemoveChatWindowMessages(f:GetID(), group)
		end
		for _, event in pairs(events) do
			if on then
				f:RegisterEvent(event)
			else
				f:UnregisterEvent(event)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- The tabs there are
--------------------------------------------------------------------------------

local function Windows()
	SetGoSpeakCharDB = SetGoSpeakCharDB or {}
	SetGoSpeakCharDB.windows = type(SetGoSpeakCharDB.windows) == "table" and SetGoSpeakCharDB.windows or {}
	return SetGoSpeakCharDB.windows
end

-- what a chat window shows, as one of the Board's tabs
local function FromWindow(name)
	local f = _G[name]
	local t = { channels = {}, types = {} }
	local on = SmallGroups(f)
	for group, events in pairs(ChatTypeGroup or {}) do
		if on[group] then
			for _, event in pairs(events) do
				local kind = board.KindOf[event]
				if kind then
					t.types[kind] = true
				end
			end
		end
	end
	for _, channel in pairs(f.channelList or {}) do
		if type(channel) == "string" and not Secret(channel) then
			t.channels[board.ChannelKey(channel)] = true
		end
	end
	-- what addons and commands write goes to the main window
	t.types.PRINT = f == (DEFAULT_CHAT_FRAME or ChatFrame1) or nil
	return t
end

local function Tabs()
	local list, names = {}, {}
	for _, name in ipairs(CHAT_FRAMES or {}) do
		local f = _G[name]
		local title = f and f.name
		local pins = SetGoSpeakCharDB and SetGoSpeakCharDB.pins
		if f and not f.isTemporary and not (pins and pins[name]) and (f.isDocked or f:IsShown()) and type(title) == "string"
			and not Secret(title) and title ~= "" and not (IsVoiceTranscription and IsVoiceTranscription(f)) then
			local log = IsCombatLog and IsCombatLog(f) or name == "ChatFrame2"
			list[#list + 1] = { key = "F:" .. name, name = title, window = name, log = log and f or nil,
				tab = not log and (Windows()[name] or FromWindow(name)) or nil }
			names[title] = true
		end
	end
	for i, t in ipairs(board.Tabs()) do
		-- one General: the chat's
		if not (i == 1 and names[t.name]) then
			list[#list + 1] = { key = "B:" .. i, name = t.name, tab = t, index = i }
		end
	end
	return list
end

--------------------------------------------------------------------------------
-- Where a tab writes
--------------------------------------------------------------------------------

local ORDER = { "SAY", "PARTY", "RAID", "INSTANCE_CHAT", "GUILD", "OFFICER", "YELL", "EMOTE" }

-- the ones to choose from; the others by their commands (/e, /o, /w)
local CHOICES = { "SAY", "PARTY", "RAID", "INSTANCE_CHAT", "GUILD", "YELL" }

-- the first channel the player is in that wanted(key) takes
local function Channel(wanted)
	local channels = GetChannelList and { GetChannelList() } or {}
	for i = 1, #channels, 3 do
		local index, name, off = channels[i], channels[i + 1], channels[i + 2]
		if type(name) == "string" and not Secret(name) and not off and wanted(board.ChannelKey(name)) then
			return { type = "CHANNEL", channel = board.ChannelKey(name), index = index }
		end
	end
end

-- a chat the player can write in now
local function Usable(kind)
	if kind == "PARTY" then
		return IsInGroup(LE_PARTY_CATEGORY_HOME)
	elseif kind == "RAID" then
		return IsInRaid(LE_PARTY_CATEGORY_HOME)
	elseif kind == "INSTANCE_CHAT" then
		return IsInGroup(LE_PARTY_CATEGORY_INSTANCE)
	elseif kind == "GUILD" then
		return IsInGuild()
	elseif kind == "OFFICER" then
		return IsInGuild() and (not (C_GuildInfo and C_GuildInfo.CanSpeakInOfficerChat) or C_GuildInfo.CanSpeakInOfficerChat())
	end
	return true
end

-- what was chosen in a tab: "C:<channel>" or a chat's kind. The player's
-- tabs keep it (tab.dest), the chat's own with the character.
local function ChosenText(t)
	if t.window then
		local kept = SetGoSpeakCharDB and SetGoSpeakCharDB.writeIn
		return kept and kept[t.window]
	end
	return t.tab and t.tab.dest
end

local function Chosen(t)
	local text = ChosenText(t)
	if type(text) ~= "string" then
		return
	end
	local name = text:match("^C:(.+)")
	if name then
		return Channel(function(key)
			return key == name
		end)
	end
	for _, kind in ipairs(ORDER) do
		if kind == text and Usable(kind) then
			return { type = kind }
		end
	end
end

local function Choose(t, dest)
	local text = dest.type == "CHANNEL" and "C:" .. dest.channel or dest.type
	if t.window then
		if SetGoSpeakCharDB then
			SetGoSpeakCharDB.writeIn = SetGoSpeakCharDB.writeIn or {}
			SetGoSpeakCharDB.writeIn[t.window] = text
		end
	elseif t.tab then
		t.tab.dest = text
	end
end

-- the tab's own channel or chat; Say when it has none
local function Default(t)
	local chosen = Chosen(t)
	if chosen then
		return chosen
	end
	local chat, channel
	if t.tab then
		for _, kind in ipairs(ORDER) do
			if not chat and t.tab.types[kind] and Usable(kind) then
				chat = { type = kind }
			end
		end
		-- every channel is no channel of its own
		channel = t.tab.channels and Channel(function(key)
			return t.tab.channels[key]
		end)
		-- with every channel, the one in its name ("LFG/Trade")
		if t.index and not t.tab.channels then
			local name = (t.tab.name or ""):lower()
			channel = Channel(function(key)
				return name:find(key:lower(), 1, true) ~= nil
			end)
		end
	end
	-- the chat's own tabs: Say first; the player's: their channel
	if t.window then
		return chat or channel or { type = "SAY" }
	end
	return channel or chat or { type = "SAY" }
end

local function Box()
	local choose = ChatFrameUtil and ChatFrameUtil.ChooseBoxForSend or ChatEdit_ChooseBoxForSend
	return choose and choose() or ChatFrame1EditBox
end

local function Header(box)
	if not box:IsShown() then
		return
	end
	if box.UpdateHeader then
		box:UpdateHeader()
	elseif ChatEdit_UpdateHeader then
		ChatEdit_UpdateHeader(box)
	end
end

local function WriteTo(dest, box)
	box = box or Box()
	if not (dest and box) then
		return
	end
	local now = dest.type == "CHANNEL" and Channel(function(key)
		return key == dest.channel
	end)
	-- a channel or a group left since
	if dest.type == "CHANNEL" and not now or not Usable(dest.type) then
		dest, now = { type = "SAY" }, nil
	end
	if now then
		box:SetAttribute("channelTarget", now.index)
	elseif dest.tell then
		box:SetAttribute("tellTarget", dest.tell)
	end
	box:SetAttribute("chatType", dest.type)
	box:SetAttribute("stickyType", dest.type)
	Header(box)
end

-- ready to type: the box opens as with Enter. A moment later, so that the
-- key that asked for it isn't typed in it.
local function Type(box)
	C_Timer.After(0, function()
		local activate = ChatFrameUtil and ChatFrameUtil.ActivateChat or ChatEdit_ActivateChat
		if not box and was and panel:IsShown() and not copying then
			box = was.box
		end
		if activate and box then
			activate(box)
		end
	end)
end

--------------------------------------------------------------------------------
-- The small chat's tabs: a place to write of their own. Set when the player
-- goes to the tab, not each time the box opens, so /p there lasts. A tab
-- with none gets back what the box had before.
--------------------------------------------------------------------------------

local boxBefore = {} -- [box] = { type, channel }, while a tab's own is in it
local smallTab -- the last tab it was done for

-- again: also when it is the same tab (a click on it, or a new choice)
local function WriteInTab(f, again)
	if not (f and board.On()) or f.isTemporary or panel and panel:IsShown() or f == smallTab and not again then
		return
	end
	smallTab = f
	-- in the classic style every window writes in the main one's box
	local box = GetCVar("chatStyle") == "classic" and (DEFAULT_CHAT_FRAME or ChatFrame1).editBox or f.editBox
	-- a message half written stays where it was going
	if not box or box:GetText() ~= "" then
		return
	end
	local dest = Chosen({ window = f:GetName() })
	local before = boxBefore[box]
	if dest then
		if not before then
			local kind = box:GetAttribute("stickyType")
			if type(kind) ~= "string" or kind:find("WHISPER") then
				kind = "SAY"
			end
			boxBefore[box] = { type = kind, channel = box:GetAttribute("channelTarget") }
		end
		WriteTo(dest, box)
	elseif before then
		boxBefore[box] = nil
		box:SetAttribute("channelTarget", before.channel)
		box:SetAttribute("chatType", before.type)
		box:SetAttribute("stickyType", before.type)
		Header(box)
	end
end

local function DockedTab()
	return FCFDock_GetSelectedWindow and GENERAL_CHAT_DOCK and FCFDock_GetSelectedWindow(GENERAL_CHAT_DOCK)
end

-- Into a group or out of one, with a tab whose own channel is the group's:
-- the box goes to it at once, or back to what it had. Only then, so what is
-- chosen by hand in between stays.
local GROUPS = { PARTY = true, RAID = true, INSTANCE_CHAT = true }
local groupsNow -- the ones the player was in, last time
local smallLate = false -- the small chat's turn, once the window closes

local function GroupChanged()
	if not board.On() then
		return
	end
	local now = ""
	for _, kind in ipairs({ "PARTY", "RAID", "INSTANCE_CHAT" }) do
		now = now .. (Usable(kind) and "1" or "0")
	end
	if now == groupsNow then
		return
	end
	local box = Box()
	if box and box:GetText() ~= "" then
		-- a message half written stays where it was going
		C_Timer.After(2, GroupChanged)
		return
	end
	groupsNow = now
	for _, t in ipairs(tabs) do
		if GROUPS[ChosenText(t) or ""] then
			last[t.key] = nil
		end
	end
	if panel and panel:IsShown() then
		smallLate = true
		if current and not current.conv and GROUPS[ChosenText(current) or ""] then
			WriteTo(Default(current))
		end
	elseif smallTab and GROUPS[ChosenText({ window = smallTab:GetName() }) or ""] then
		WriteInTab(smallTab, true)
	end
end

-- in the tab's own menu
local function TabWriteMenu(owner, root)
	local f = board.On() and owner and owner.GetID and _G["ChatFrame" .. owner:GetID()]
	if not f or f.isTemporary then
		return
	end
	local name = f:GetName()
	root:CreateDivider()
	local menu = root:CreateButton(T.TAB_CHANNEL)
	local function Place(label, info, text)
		if info and info.r then
			label = ("|cff%02x%02x%02x%s|r"):format(info.r * 255, info.g * 255, info.b * 255, label)
		end
		menu:CreateRadio(label, function()
			local kept = SetGoSpeakCharDB and SetGoSpeakCharDB.writeIn
			return (kept and kept[name]) == text
		end, function()
			if SetGoSpeakCharDB then
				SetGoSpeakCharDB.writeIn = SetGoSpeakCharDB.writeIn or {}
				SetGoSpeakCharDB.writeIn[name] = text
			end
			last["F:" .. name] = nil
			if f == smallTab or f == DockedTab() then
				WriteInTab(f, true)
			end
			return MenuResponse and MenuResponse.CloseAll
		end)
	end
	Place(T.WRITE_NONE)
	menu:CreateDivider()
	for _, kind in ipairs(CHOICES) do
		Place(L["KIND_" .. kind], ChatTypeInfo[kind], kind)
	end
	local channels = GetChannelList and { GetChannelList() } or {}
	if #channels > 0 then
		menu:CreateDivider()
	end
	for i = 1, #channels, 3 do
		local index, title, off = channels[i], channels[i + 1], channels[i + 2]
		if type(title) == "string" and not Secret(title) and not off then
			local key = board.ChannelKey(title)
			Place(index .. ". " .. key, ChatTypeInfo["CHANNEL" .. index], "C:" .. key)
		end
	end
end

local left = 0 -- when the cursor last left a box
local namer -- the button over the channel's name (Namer, below)

-- the tab open in the window, when the box is there
local function OpenTab()
	return was and panel and panel:IsShown() and current or nil
end

-- the places to write, from the channel's name in the box
local function WriteMenu(_, root)
	local box = namer.box
	root:CreateTitle(T.WRITE_IN)
	local function Place(name, info, dest, index, off)
		if not off and info and info.r then
			name = ("|cff%02x%02x%02x%s|r"):format(info.r * 255, info.g * 255, info.b * 255, name)
		end
		local line = root:CreateRadio(name, function()
			return box:GetAttribute("chatType") == dest.type
				and (not index or GetChannelName(box:GetAttribute("channelTarget") or 0) == index)
		end, function()
			local tab = OpenTab()
			if tab and not tab.conv then
				last[tab.key] = dest
				Choose(tab, dest)
			end
			WriteTo(dest, box)
			Type(box)
			return MenuResponse and MenuResponse.CloseAll
		end)
		if off then
			line:SetEnabled(false)
		end
	end
	-- all of them, always: grey the ones the player isn't in
	for _, kind in ipairs(CHOICES) do
		Place(L["KIND_" .. kind], ChatTypeInfo[kind], { type = kind }, nil, not Usable(kind))
	end
	local channels = GetChannelList and { GetChannelList() } or {}
	if #channels > 0 then
		root:CreateDivider()
	end
	for i = 1, #channels, 3 do
		local index, name, off = channels[i], channels[i + 1], channels[i + 2]
		if type(name) == "string" and not Secret(name) and not off then
			local key = board.ChannelKey(name)
			Place(index .. ". " .. key, ChatTypeInfo["CHANNEL" .. index], { type = "CHANNEL", channel = key }, index)
		end
	end
end

-- the channel's name in Blizzard's box, made a button: in the window and in
-- the small chat. It is a frame of ours over the name, not in the box: an
-- empty box closes as soon as something else is clicked, and a button in it
-- would go before the click ends. In a conversation there is nothing to
-- choose.
local function Named(box)
	local tab = OpenTab()
	return board.On() and box.header and box.header:IsVisible() and not (tab and tab.conv)
end

local function Namer(box)
	if not Named(box) then
		return
	end
	if not namer then
		namer = CreateFrame("Button", nil, UIParent)
		-- over the box (it goes to DIALOG while written in), under the menus
		namer:SetFrameStrata("FULLSCREEN")
		namer:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
		namer:SetScript("OnClick", function(self)
			GameTooltip_Hide()
			-- the click closed it if it was empty
			Type(self.box)
			-- a menu closes when the frame it was opened from is hidden
			self.menu = MenuUtil.CreateContextMenu(UIParent, WriteMenu)
		end)
		-- goes with the name, once a click on it is over
		namer:SetScript("OnUpdate", function(self)
			if not Named(self.box) and not IsMouseButtonDown() then
				self:Hide()
			end
		end)
		Tip(namer, T.WRITE_IN, T.WRITE_IN_DESC)
	end
	namer.box = box
	namer:SetScale(box:GetEffectiveScale() / UIParent:GetEffectiveScale())
	namer:ClearAllPoints()
	namer:SetPoint("TOPLEFT", box.header, "TOPLEFT", -4, 6)
	namer:SetPoint("BOTTOMRIGHT", box.header, "BOTTOMRIGHT", 2, -6)
	namer:Show()
end

-- the cursor left a box: with a click on the channel's name, on its menu or
-- on a tab, the box stays. Blizzard has just closed it, so it is shown again
-- before the screen is drawn, and the cursor is back a moment later.
local function Left(box)
	left = GetTime()
	if box:IsShown() or not IsMouseButtonDown() then
		return
	end
	local menu = namer and namer.menu
	local ours = namer and namer.box == box and (namer:IsShown() and namer:IsMouseOver()
		or menu and menu.IsShown and menu:IsShown() and menu:IsMouseOver())
	local column = OpenTab() and was.box == box and panel.side:IsShown() and panel.side:IsMouseOver()
	if not (ours or column) then
		return
	end
	box:Show()
	if box.SetFocusRegionsShown then
		box:SetFocusRegionsShown(true)
	end
	Type(box)
end

-- the tab left: where the player was writing in it (/p, /1...). Whispers
-- aren't a tab's.
local function Remember()
	local box = Box()
	local kind = box and box:GetAttribute("stickyType")
	if not current or current.conv or type(kind) ~= "string" or kind:find("WHISPER") then
		return
	end
	if kind == "CHANNEL" then
		local index = GetChannelName(box:GetAttribute("channelTarget") or 0)
		local found
		local channels = GetChannelList and { GetChannelList() } or {}
		for i = 1, #channels, 3 do
			if channels[i] == index then
				found = channels[i + 1]
			end
		end
		if type(found) == "string" then
			last[current.key] = { type = kind, channel = board.ChannelKey(found) }
		end
	else
		last[current.key] = { type = kind }
	end
end

--------------------------------------------------------------------------------
-- Pins: tabs and conversations in a window of ours, on screen with the chat
-- closed: one window, a tab on top for each. It looks and reads as the small
-- chat does (Speak!'s look, its font, size, spacing and fading). A right
-- click on a tab has its options; the cog, with the mouse over it, the
-- window's.
--   SetGoSpeakCharDB.pinned = { { id = the tab's or with = the person,
--   sound, flash } }
--   SetGoSpeakCharDB.pinWindow = { x, y, w, h, locked, alpha, justify, open = the id or the
--   person of the tab shown }
--------------------------------------------------------------------------------

local PIN_LINES = 100 -- what is put in it at first
local pinBox -- the window
local pinOpen -- the pin shown in it
local OpenAt -- below: a pin's tab in the expanded chat

local function Pins()
	SetGoSpeakCharDB = SetGoSpeakCharDB or {}
	SetGoSpeakCharDB.pinned = type(SetGoSpeakCharDB.pinned) == "table" and SetGoSpeakCharDB.pinned or {}
	return SetGoSpeakCharDB.pinned
end

local function PinWin()
	SetGoSpeakCharDB = SetGoSpeakCharDB or {}
	local win = SetGoSpeakCharDB.pinWindow
	if type(win) ~= "table" then
		win = {}
		SetGoSpeakCharDB.pinWindow = win
	end
	return win
end

-- the pin of a tab ({ tab, index }) or a conversation ({ conv }), its place
local function PinOf(t)
	for i, pin in ipairs(Pins()) do
		if t.conv and pin.with == t.conv or t.index and pin.id and pin.id == t.tab.id then
			return pin, i
		end
	end
end

-- the Board's tab of a pin
local function PinTab(pin)
	for _, t in ipairs(pin.id and board.Tabs() or {}) do
		if t.id == pin.id then
			return t
		end
	end
end

-- the words of its filter (pin.filter: the tab's in the expanded chat)
local pinTerms = {}
local function PinTerms(pin)
	local words = pin.filter or ""
	pinTerms[words] = pinTerms[words] or board.Terms(words)
	return pinTerms[words]
end

local function PinShows(pin, entry)
	if pin.with then
		if entry.with ~= pin.with then
			return false
		end
	else
		local tab = PinTab(pin)
		if not (tab and board.InTab(tab, entry)) then
			return false
		end
	end
	return board.Matches(entry, PinTerms(pin))
end

local function PinTitle(pin)
	local c = pin.with and board.Conv(pin.with)
	local tab = PinTab(pin)
	return c and (c.short or c.name) or tab and tab.name or "?"
end

-- can it be pinned at all: the chat's own tabs are on screen already, and
-- Battle.net's people only have a name for the session
local function CanPin(t)
	if t.conv then
		local c = board.Conv(t.conv)
		return c ~= nil and not c.bn
	end
	return t.index ~= nil
end

-- the small chat's text: its font, size, spacing and fading
local function PinText(text)
	local chat = ChatFrame1
	local file, size, flags = chat:GetFont()
	if file and size then
		text:SetFont(file, size, flags)
	end
	text:SetShadowColor(chat:GetShadowColor())
	text:SetShadowOffset(chat:GetShadowOffset())
	for _, key in ipairs({ "Spacing", "IndentedWordWrap", "Fading", "TimeVisible", "FadeDuration" }) do
		local get, set = chat["Get" .. key], text["Set" .. key]
		if get and set then
			local value = get(chat)
			if value ~= nil then
				set(text, value)
			end
		end
	end
	local side = PinWin().justify or "LEFT"
	text:SetJustifyH(side)
	if side ~= "LEFT" then
		text:SetIndentedWordWrap(false)
	end
	board.Alphabets(text)
	board.TopFade(text)
end

-- The messages apart, as in the expanded chat: a gap and a thin line where
-- someone else speaks. Blizzard's frame stacks its lines from the bottom
-- (visibleLines), each on the one below; after it has filled them, the gaps
-- go in. The line goes when the message over it fades.
local PIN_GAP = 10
local function Separate(text)
	local lines = text.visibleLines
	if not (lines and text.FontStringContainer) then
		return
	end
	text.marks = text.marks or {}
	for i, line in ipairs(lines) do
		local above = lines[i + 1]
		local info = line.messageInfo
		local head = info and info.extraData and info.extraData[1] and true or false
		if above then
			above:SetPoint("BOTTOMLEFT", line, "TOPLEFT", 0, line:GetSpacing() + (head and PIN_GAP or 0))
		end
		local mark = text.marks[i]
		if not mark then
			mark = text.FontStringContainer:CreateTexture(nil, "ARTWORK")
			mark:SetHeight(1)
			mark:SetColorTexture(1, 1, 1, 0.12)
			text.marks[i] = mark
		end
		mark.over = head and above and above.messageInfo and above or nil
		mark:SetShown(mark.over ~= nil)
		if mark.over then
			local y = math.floor((line:GetSpacing() + PIN_GAP) / 2)
			mark:ClearAllPoints()
			mark:SetPoint("BOTTOMLEFT", line, "TOPLEFT", 0, y)
			mark:SetPoint("BOTTOMRIGHT", line, "TOPRIGHT", 0, y)
		end
	end
	for i = #lines + 1, #text.marks do
		text.marks[i].over = nil
		text.marks[i]:Hide()
	end
end

local function FadeMarks(text)
	for _, mark in ipairs(text.marks or {}) do
		if mark.over then
			mark:SetAlpha(mark.over:IsShown() and mark.over:GetAlpha() or 0)
		end
	end
end

-- a message in the pinned window; the one before it says if it is a new one
local function PinWrite(entry)
	local joined = board.Follows(pinBox.before, entry)
	pinBox.before = entry
	pinBox.text:AddMessage(board.Line(entry, pinOpen and PinTerms(pinOpen)), nil, nil, nil, not joined)
end

local function PinSave()
	local win, f = PinWin(), pinBox
	win.x, win.y, win.w, win.h = f:GetLeft(), f:GetTop(), f:GetWidth(), f:GetHeight()
end

-- the shown one is read
local function PinRead()
	local c = pinOpen and pinOpen.with and board.Conv(pinOpen.with)
	if c and c.unread then
		c.unread = nil
		if panel and panel:IsShown() then
			panel.Side()
		end
	end
end

local PinOptions, ClosePin, PinPick, WindowMenu

local function PinFrame()
	if pinBox then
		return pinBox
	end
	local f = CreateFrame("Frame", nil, UIParent)
	pinBox = f
	f:Hide()
	f:SetFrameStrata("LOW")
	f:SetClampedToScreen(true)
	f:SetClampRectInsets(0, 0, 30, 0) -- the tabs, on top
	f:SetMovable(true)
	f:SetResizable(true)
	f:SetResizeBounds(180, 80)
	f:EnableMouse(true)
	f.tabs = {}
	f.dress = board.Dress(f)
	function f.Fade(on, now)
		-- as the small chat, or nothing but the messages
		f.dress.Fade(on, now, PinWin().fade and 0 or nil)
	end

	local text = CreateFrame("ScrollingMessageFrame", nil, f)
	f.text = text
	text:SetPoint("TOPLEFT", 3, -4)
	text:SetPoint("BOTTOMRIGHT", -3, 6)
	text:SetFontObject(ChatFontNormal)
	text:SetJustifyH("LEFT")
	text:SetMaxLines(300)
	if text.AddOnDisplayRefreshedCallback then
		text:AddOnDisplayRefreshedCallback(Separate)
		text:HookScript("OnUpdate", FadeMarks)
	end
	-- Speak!'s settings changed
	function f.dress.changed()
		PinText(text)
	end
	text:EnableMouse(true)
	text:SetHyperlinksEnabled(true)
	text:SetScript("OnHyperlinkClick", function(_, link, linkText, button)
		SetItemRef(link, linkText, button)
	end)
	text:EnableMouseWheel(true)
	text:SetScript("OnMouseWheel", function(self, delta)
		if delta > 0 then
			self:ScrollUp()
		else
			self:ScrollDown()
		end
	end)

	local grip = CreateFrame("Button", nil, f)
	f.grip = grip
	grip:SetSize(16, 16)
	grip:SetPoint("BOTTOMRIGHT", -2, 2)
	grip:SetFrameLevel(text:GetFrameLevel() + 5)
	grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
	grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	f.dress.With(grip)

	local cog = CreateFrame("Button", nil, f)
	cog:SetSize(20, 20)
	cog:SetPoint("TOPRIGHT", -3, -3)
	cog:SetFrameLevel(text:GetFrameLevel() + 6)
	local COG = "common-dropdown-a-button-settings-%sshadowless"
	if SetGo.Art and SetGo.Art.AtlasExists and SetGo.Art.AtlasExists(COG:format("")) then
		cog:SetNormalAtlas(COG:format(""))
		cog:SetPushedAtlas(COG:format("pressed-"))
		cog:SetHighlightAtlas(COG:format("hover-"), "BLEND")
	else
		cog:SetNormalTexture("Interface\\Icons\\inv_misc_gear_01")
	end
	f.dress.With(cog)
	cog:SetScript("OnClick", function(self)
		f.menu = MenuUtil.CreateContextMenu(self, WindowMenu)
	end)
	Tip(cog, T.OPTIONS)

	local function Stop()
		if f.moving then
			f.moving = nil
			f:StopMovingOrSizing()
			f:SetUserPlaced(false)
			PinSave()
			f.Layout()
		end
	end
	grip:SetScript("OnMouseDown", function()
		f.moving = true
		f:StartSizing("BOTTOMRIGHT")
	end)
	grip:SetScript("OnMouseUp", Stop)
	-- the tabs are over it
	local function Over()
		return f.moving or f.menu and f.menu.IsShown and f.menu:IsShown() or f:IsMouseOver(30, 0, 0, 0)
	end
	local function Enter()
		if f.over then
			return
		end
		f.over = true
		PinText(text)
		f.Fade(true)
		-- what faded comes back
		if text.ResetAllFadeTimes then
			text:ResetAllFadeTimes()
		end
		PinRead()
		f:SetScript("OnUpdate", function(self)
			if not Over() then
				self:SetScript("OnUpdate", nil)
				f.over = nil
				f.Fade(false)
			end
		end)
	end
	-- tab: with the window locked, dragging it up or down makes the window
	-- taller or shorter, its bottom still
	local function Drags(part, tab)
		part:RegisterForDrag("LeftButton")
		part:SetScript("OnDragStart", function()
			if not PinWin().locked then
				f.moving = true
				f:StartMoving()
			elseif tab then
				f.moving = true
				f:StartSizing("TOP")
			end
		end)
		part:SetScript("OnDragStop", Stop)
		part:HookScript("OnEnter", Enter)
	end
	Drags(f)
	Drags(text)
	grip:HookScript("OnEnter", Enter)
	cog:HookScript("OnEnter", Enter)
	f:SetScript("OnHide", function(self)
		Stop()
		self:SetScript("OnUpdate", nil)
		self.over = nil
		self.Fade(false, true)
	end)

	-- a tab for each pin, in order
	function f.Layout()
		local row = {}
		for i, pin in ipairs(Pins()) do
			local b = f.tabs[i]
			if not b then
				b = CreateFrame("Button", nil, f)
				f.tabs[i] = b
				b:SetFrameLevel(text:GetFrameLevel() + 5)
				f.dress.Tab(b)
				b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
				b:SetScript("OnClick", function(self, button)
					local its = self.pin
					if button == "LeftButton" then
						PinPick(its)
						return
					end
					f.menu = MenuUtil.CreateContextMenu(self, function(_, root)
						root:CreateTitle(PinTitle(its))
						root:CreateButton(T.PIN_OPEN, function()
							OpenAt(its)
						end)
						root:CreateButton(T.UNPIN, function()
							ClosePin(its)
						end)
						root:CreateDivider()
						PinOptions(root, its)
					end)
				end)
				Drags(b, true)
			end
			if b.pin ~= pin then
				b.pin = pin
				b.Unread(false)
			end
			b.Name(PinTitle(pin))
			b.selected = pin == pinOpen
			row[i] = b
		end
		for i, b in ipairs(f.tabs) do
			b:SetShown(row[i] ~= nil)
			if not row[i] then
				b.pin = nil
				b.Unread(false)
			end
		end
		f.dress.Row(row, f:GetWidth())
		f.Fade(f.over, true)
	end
	return f
end

-- shows one: its messages, and its tab as the one in front
function PinPick(pin)
	local f = pinBox
	pinOpen = pin
	PinWin().open = pin.id or pin.with
	local all, list = board.Entries(), {}
	for i = #all, 1, -1 do
		if #list >= PIN_LINES then
			break
		end
		if PinShows(pin, all[i]) then
			list[#list + 1] = all[i]
		end
	end
	f.text:Clear()
	f.before = nil
	for i = #list, 1, -1 do
		PinWrite(list[i])
	end
	for _, b in ipairs(f.tabs) do
		if b.pin == pin then
			b.Unread(false)
		end
	end
	PinRead()
	f.Layout()
end

-- the window as the pins are now, on the one it was on
local function PinShow(wanted)
	local pins, win = Pins(), PinWin()
	if #pins == 0 then
		pinOpen = nil
		if pinBox then
			pinBox:Hide()
			pinBox.Layout()
		end
		return
	end
	local f = PinFrame()
	if not (win.x and win.y) then
		win.x, win.y = UIParent:GetWidth() / 2 - 170, UIParent:GetHeight() * 0.65
	end
	f:ClearAllPoints()
	f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", win.x, win.y)
	f:SetSize(win.w or 340, win.h or 160)
	f.grip:SetShown(not win.locked)
	PinText(f.text)
	f.dress.Update()
	local open
	for _, pin in ipairs(pins) do
		if pin == wanted or not open and win.open ~= nil and (pin.id or pin.with) == win.open then
			open = pin
		end
	end
	-- not over the expanded chat: it comes when that one closes
	f:SetShown(not (panel and panel:IsShown()))
	PinPick(open or pins[1])
end

local function Pin(t)
	if not CanPin(t) or PinOf(t) then
		return
	end
	local pin = { with = t.conv }
	if t.index then
		t.tab.id = t.tab.id or ("T" .. time() .. "-" .. math.random(1, 99999))
		pin.id = t.tab.id
	end
	local words = filters[t.conv and "P:" .. t.conv or "B:" .. t.index]
	pin.filter = words ~= "" and words or nil
	local pins = Pins()
	pins[#pins + 1] = pin
	PinShow(pin)
end

function ClosePin(pin)
	for i, p in ipairs(Pins()) do
		if p == pin then
			table.remove(Pins(), i)
			break
		end
	end
	PinShow()
	if panel and panel:IsShown() then
		panel.Side()
	end
end

local function Unpin(t)
	local pin = PinOf(t)
	if pin then
		ClosePin(pin)
	end
end

-- a tab changed what it shows, or its name: its pin too
local function PinAgain(t)
	local pin = PinOf(t)
	if not (pin and pinBox) then
		return
	end
	if pin == pinOpen then
		PinPick(pin)
	else
		pinBox.Layout()
	end
end

-- at the login. Those whose tab or conversation is gone are dropped.
local function ShowPins()
	local pins, win = Pins(), PinWin()
	for i = #pins, 1, -1 do
		local pin = pins[i]
		if not (pin.with and board.Conv(pin.with) or PinTab(pin)) then
			table.remove(pins, i)
		elseif pin.x then
			-- each had its own window, for a moment
			win.x, win.y, win.w, win.h = pin.x, pin.y, pin.w, pin.h
			pin.x, pin.y, pin.w, pin.h, pin.locked, pin.alpha, pin.fade = nil, nil, nil, nil, nil, nil, nil
		end
	end
	PinShow()
end

-- before 29/12 a pin was one of Blizzard's chat windows: closed, once, out of
-- combat (true when there is nothing left to do)
local function OldPins()
	local old = SetGoSpeakCharDB and SetGoSpeakCharDB.pins
	if type(old) ~= "table" or not next(old) then
		return true
	end
	if InCombatLockdown() then
		return false
	end
	for name, pin in pairs(old) do
		local f = _G[name]
		local title = f and GetChatWindowInfo and GetChatWindowInfo(f:GetID())
		if f and (f.isDocked or f:IsShown()) and not Secret(title) and title == pin.name and FCF_Close then
			FCF_Close(f)
		end
		local pins = Pins()
		pins[#pins + 1] = { id = pin.id, with = pin.with, sound = pin.sound, flash = pin.flash }
	end
	SetGoSpeakCharDB.pins = nil
	return true
end

-- a new message: into the window, or its tab flashes
local function PinHeard(entry)
	if not pinBox then
		return
	end
	for i, pin in ipairs(Pins()) do
		if PinShows(pin, entry) then
			local mine = entry.kind == "WHISPER_INFORM"
			if pin == pinOpen then
				PinWrite(entry)
			elseif pinBox.tabs[i] and not mine then
				pinBox.tabs[i].Unread(true)
			end
			if not mine then
				board.Alert(pin)
			end
		end
	end
end

-- a pin's options, in its own menu and in the tab's
function PinOptions(root, pin)
	local function Again()
		return MenuResponse and MenuResponse.Refresh
	end
	local sound = root:CreateButton(L.PIN_SOUND)
	for _, choice in ipairs({ { label = L.PIN_SOUND_NONE }, { key = "whisper", label = L.PIN_SOUND_WHISPER },
		{ key = "raid", label = L.PIN_SOUND_RAID }, { key = "ready", label = L.PIN_SOUND_READY } }) do
		sound:CreateRadio(choice.label, function()
			return pin.sound == choice.key
		end, function()
			pin.sound = choice.key
			return Again()
		end)
	end
	root:CreateCheckbox(L.PIN_FLASH, function()
		return pin.flash and true or false
	end, function()
		pin.flash = (not pin.flash) or nil
		return Again()
	end)
end

-- the pinned window's cog: which tabs are in it, its fade, its lock
function WindowMenu(_, root)
	local function Again()
		return MenuResponse and MenuResponse.Refresh
	end
	root:CreateTitle(T.PIN_WINDOW)
	local which = root:CreateButton(T.PIN_WHICH)
	local function Box(name, t)
		which:CreateCheckbox(name, function()
			return PinOf(t) ~= nil
		end, function()
			if PinOf(t) then
				Unpin(t)
			else
				Pin(t)
			end
			if panel and panel:IsShown() then
				panel.Side()
			end
			return Again()
		end)
	end
	for i, tab in ipairs(board.Tabs()) do
		Box(tab.name ~= "" and tab.name or "?", { tab = tab, index = i })
	end
	which:CreateDivider()
	for _, c in ipairs(board.Convs()) do
		if not c.bn and (c.at or c.fav) then
			Box(c.short or c.name or "?", { conv = c.with })
		end
	end
	local fade = root:CreateCheckbox(T.PIN_FADE, function()
		return PinWin().fade and true or false
	end, function()
		local win = PinWin()
		win.fade = (not win.fade) or nil
		if pinBox then
			pinBox.Fade(pinBox.over, true)
		end
		return Again()
	end)
	if fade and fade.SetTooltip then
		fade:SetTooltip(function(tooltip)
			GameTooltip_SetTitle(tooltip, T.PIN_FADE)
			GameTooltip_AddNormalLine(tooltip, T.PIN_FADE_DESC)
		end)
	end
	local align = root:CreateButton(T.ALIGN)
	for _, side in ipairs({ "LEFT", "CENTER", "RIGHT" }) do
		align:CreateRadio(T["ALIGN_" .. side], function()
			return (PinWin().justify or "LEFT") == side
		end, function()
			PinWin().justify = side ~= "LEFT" and side or nil
			if pinBox then
				PinText(pinBox.text)
			end
			return Again()
		end)
	end
	root:CreateCheckbox(L.PIN_LOCK, function()
		return PinWin().locked and true or false
	end, function()
		local win = PinWin()
		win.locked = (not win.locked) or nil
		if pinBox then
			pinBox.grip:SetShown(not win.locked)
		end
		return Again()
	end)
	root:CreateDivider()
	root:CreateButton(T.PIN_NONE, function()
		wipe(Pins())
		PinShow()
		if panel and panel:IsShown() then
			panel.Side()
		end
	end)
end

-- the pin's lines in a menu
local function PinMenu(root, t)
	if not CanPin(t) then
		return
	end
	local pin = PinOf(t)
	root:CreateButton(pin and T.UNPIN or T.PIN, function()
		if pin then
			Unpin(t)
		else
			Pin(t)
		end
		panel.Side()
	end)
	if pin then
		PinOptions(root:CreateButton(L.MENU_PIN), pin)
	end
end

--------------------------------------------------------------------------------
-- The messages
--------------------------------------------------------------------------------

local function Shows(entry)
	if current.conv then
		return entry.with == current.conv
	end
	return current.tab ~= nil and board.InTab(current.tab, entry)
end

-- The messages as rows (the Combat Log aside: view): a little apart, a thin
-- line where someone else speaks, and what one person says in a row together,
-- under one name. A conversation's are in bubbles instead (Bubble).
local HEAD, NEXT, BELOW, INDENT = 10, 2, 3, 14 -- above a first one, above the ones after it, below
local shown = nil -- the list's data provider

-- a text in the chat's font, or in the one its letters need
local function Write(fs, text)
	local file, size, flags = view:GetFont()
	file = board.FileFor(text) or file
	if fs.file ~= file then
		fs.file = file
		fs:SetFont(file, size, flags or "")
	end
	fs:SetText(text)
end

-- A conversation's, in bubbles: theirs on the left, the player's on the
-- right, in the colour whispers have. The time goes after the text when both
-- fit in one line, else under it. The name is over the first one of each turn
-- (item.named).
local Bubble, BubbleHeight
do
	local PADX, PADY, GAP = 9, 7, 8 -- inside: the sides, over and under; before the time
	local WIDEST = 0.75 -- of the room there is
	local TIME_H, NAME_H = 12, 15

	local function Mine(entry)
		return entry.kind:find("_INFORM$") ~= nil
	end

	local function Text(entry, words)
		return board.Line(entry, words, entry.kind:find("WHISPER") ~= nil, true)
	end

	-- whose it is, in the colour of their class
	local function Who(entry)
		local name, class
		if Mine(entry) then
			name, class = UnitName("player"), select(2, UnitClass("player"))
		else
			local c = board.Conv(entry.with)
			name, class = c and c.short or entry.author, c and c.class
		end
		local hex = board.ClassHex(class)
		return hex and ("|cff" .. hex .. name .. "|r") or name
	end

	-- the day too, when it isn't today
	local function Time(entry)
		return date(date("%x", entry.t) == date("%x") and "%H:%M" or "%d %b %H:%M", entry.t)
	end

	-- the item's sizes: textW, textH, wide, tall; under: the time's own line
	function BubbleHeight(item)
		local room = math.max(100, panel.msgs:GetWidth() - 6)
		if item.width == room then
			return item.height
		end
		local measure, most = panel.measure, math.floor(room * WIDEST) - PADX * 2
		if not panel.measureTime then
			panel.measureTime = panel:CreateFontString(nil, "BACKGROUND", "GameFontDisableSmall")
			panel.measureTime:SetAlpha(0)
			panel.measureTime:SetPoint("TOPLEFT", UIParent, "BOTTOMRIGHT", 100, -100)
		end
		panel.measureTime:SetText(Time(item.entry))
		local timeW = math.ceil(panel.measureTime:GetStringWidth()) + 2
		measure:SetWidth(0)
		Write(measure, Text(item.entry))
		local width = measure:GetStringWidth()
		width = Secret(width) and most or math.ceil(width) + 2
		item.under = width + GAP + timeW > most
		item.textW = math.min(width, most)
		measure:SetWidth(item.textW)
		item.textH = math.ceil(measure:GetStringHeight())
		item.wide = PADX * 2 + (item.under and math.max(item.textW, timeW) or item.textW + GAP + timeW)
		item.tall = PADY * 2 + item.textH + (item.under and TIME_H or 0)
		item.width = room
		item.height = item.tall + (item.first and 2 or item.head and HEAD or NEXT) + 1
			+ (item.named and NAME_H or 0)
		return item.height
	end

	local function Make(row)
		local b = CreateFrame("Frame", nil, row, "BackdropTemplate")
		b:SetBackdrop({
			bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			tile = true, tileSize = 16, edgeSize = 12,
			insets = { left = 3, right = 3, top = 3, bottom = 3 },
		})
		b.text = b:CreateFontString(nil, "OVERLAY")
		b.text:SetFont(view:GetFont())
		b.text:SetJustifyH("LEFT")
		if b.text.SetNonSpaceWrap then
			b.text:SetNonSpaceWrap(true)
		end
		b.text:SetPoint("TOPLEFT", PADX, -PADY)
		b.time = b:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		b.time:SetPoint("BOTTOMRIGHT", -PADX, PADY - 1)
		b.name = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		b.name:SetWordWrap(false)
		b:SetHyperlinksEnabled(true)
		b:SetScript("OnHyperlinkClick", function(_, link, text, button)
			SetItemRef(link, text, button)
		end)
		row.bubble = b
		return b
	end

	-- the row's bubble; item nil: none
	function Bubble(row, item)
		local b = row.bubble or item and Make(row)
		if not item then
			if b then
				b:Hide()
			end
			return
		end
		BubbleHeight(item)
		local entry, mine = item.entry, Mine(item.entry)
		b:ClearAllPoints()
		b:SetPoint(mine and "BOTTOMRIGHT" or "BOTTOMLEFT", mine and -4 or 0, 1)
		b:SetSize(item.wide, item.tall)
		if mine then
			local r, g, bl = entry.r or 1, entry.g or 1, entry.b or 1
			b:SetBackdropColor(r * 0.28, g * 0.28, bl * 0.28, 0.9)
			b:SetBackdropBorderColor(r * 0.6, g * 0.6, bl * 0.6, 0.8)
		else
			b:SetBackdropColor(0.16, 0.16, 0.18, 0.9)
			b:SetBackdropBorderColor(0.45, 0.45, 0.48, 0.8)
		end
		b.text:SetWidth(item.textW)
		Write(b.text, Text(entry, terms))
		b.time:SetText(Time(entry))
		b.name:SetShown(item.named)
		if item.named then
			local side = mine and "RIGHT" or "LEFT"
			b.name:ClearAllPoints()
			b.name:SetPoint("BOTTOM" .. side, b, "TOP" .. side, mine and -5 or 5, 2)
			b.name:SetText(Who(entry))
		end
		b:Show()
	end
end

local function MessageWidth(item)
	return math.max(100, panel.msgs:GetWidth() - 6 - (item.bare and INDENT or 0))
end

local function InitMessage(row, item)
	if not row.text then
		row.line = row:CreateTexture(nil, "ARTWORK")
		row.line:SetPoint("TOPLEFT", 0, -math.floor(HEAD / 2) + 1)
		row.line:SetPoint("TOPRIGHT", 0, -math.floor(HEAD / 2) + 1)
		row.line:SetHeight(1)
		row.line:SetColorTexture(1, 1, 1, 0.12)
		row.text = row:CreateFontString(nil, "OVERLAY")
		row.text:SetFont(view:GetFont())
		row.text:SetJustifyH("LEFT")
		if row.text.SetNonSpaceWrap then
			row.text:SetNonSpaceWrap(true)
		end
		row:SetHyperlinksEnabled(true)
		row:SetScript("OnHyperlinkClick", function(_, link, text, button)
			SetItemRef(link, text, button)
		end)
	end
	Bubble(row, item.bubble and item or nil)
	row.text:SetShown(not item.bubble)
	row.line:SetShown(item.head and not item.first and not item.bubble)
	if item.bubble then
		return
	end
	row.text:ClearAllPoints()
	row.text:SetPoint("TOPLEFT", item.bare and INDENT or 0, -(item.head and HEAD or NEXT))
	row.text:SetWidth(MessageWidth(item))
	Write(row.text, board.Line(item.entry, terms, item.bare))
end

local function MessageHeight(_, item)
	if item.bubble then
		return BubbleHeight(item)
	end
	local width = MessageWidth(item)
	if item.width ~= width then
		panel.measure:SetWidth(width)
		Write(panel.measure, board.Line(item.entry, nil, item.bare))
		item.width = width
		item.height = math.ceil(panel.measure:GetStringHeight()) + (item.head and HEAD or NEXT) + BELOW
	end
	return item.height
end

local function Item(before, entry)
	local joined, bare = board.Follows(before, entry)
	return { entry = entry, head = not joined, bare = bare, first = before == nil,
		bubble = current ~= nil and current.conv ~= nil,
		named = before == nil or (before.kind:find("_INFORM$") ~= nil) ~= (entry.kind:find("_INFORM$") ~= nil) }
end

-- few messages start at the bottom, as in the chat: the list is as tall as
-- they are, up to the room there is (panel.room)
local function Settle()
	local room, total = panel.room:GetHeight(), 1
	for i = shown and shown:GetSize() or 0, 1, -1 do
		total = total + MessageHeight(i, shown:Find(i))
		if total >= room then
			break
		end
	end
	local msgs = panel.msgs
	msgs:SetHeight(math.max(1, math.min(room, total)))
	-- the soft edge is the window's top, where messages go out: none while
	-- they all fit
	local fade = total >= room and 28 or 0
	if msgs.fade ~= fade and msgs.SetEdgeFadeLength and msgs.SetAlphaGradient and CreateVector2D then
		msgs.fade = fade
		msgs:SetEdgeFadeLength(fade)
		if fade == 0 then
			msgs:SetAlphaGradient(0, CreateVector2D(0, 0))
			msgs:SetAlphaGradient(1, CreateVector2D(0, 0))
		end
	end
end

local function ToEnd()
	panel.msgs:ScrollToEnd(ScrollBoxConstants and ScrollBoxConstants.NoScrollInterpolation)
end

-- a new one: the list follows it only when it was at its end
local function AddMessage(entry)
	local n = shown:GetSize()
	local before = n > 0 and shown:Find(n) or nil
	local box = panel.msgs
	local follow = not box.IsAtEnd or box:IsAtEnd()
	shown:Insert(Item(before and before.entry, entry))
	if n + 1 > MAX then
		shown:RemoveIndex(1)
		-- the new first one says who it is
		local item = shown:Find(1)
		if item then
			item.head, item.bare, item.first, item.named, item.width = true, false, true, true, nil
		end
	end
	Settle()
	if follow then
		ToEnd()
	end
end

-- the Combat Log's frame or the rows
local function ShowView()
	local log = current ~= nil and current.log ~= nil
	view:SetShown(not copying and log)
	panel.msgs:SetShown(not copying and not log)
	panel.msgBar:SetShown(not copying and not log)
end

local function ShowEmpty()
	local text = L.EMPTY
	local t = current.tab
	if t and t.channels and not next(t.channels) and not next(t.types) then
		text = L.EMPTY_PICK
	end
	panel.empty:SetText(text)
	local none = view:GetNumMessages() == 0
	if not current.log then
		none = not shown or shown:GetSize() == 0
	end
	panel.empty:SetShown(none and not copying)
end

-- a line of the Combat Log
local function AddLog(text, r, g, b)
	if Secret(text) then
		if not hiddenRun then
			hiddenRun = true
			view:AddMessage(T.HIDDEN, 0.5, 0.5, 0.5)
		end
		return
	end
	if type(text) ~= "string" or not board.Matches({ text = text }, terms) then
		return
	end
	hiddenRun = false
	if Secret(r) or Secret(g) or Secret(b) then
		r, g, b = 1, 1, 1
	end
	view:AddMessage(text, r or 1, g or 1, b or 1)
end

local hooked = {}
local function Follow(f)
	if hooked[f] then
		return
	end
	hooked[f] = true
	hooksecurefunc(f, "AddMessage", function(_, text, r, g, b)
		if panel:IsShown() and current and current.log == f then
			AddLog(text, r, g, b)
		end
	end)
end

-- the messages of the tab or conversation shown, the latest MAX
local function Entries(max)
	local all, list = board.Entries(), {}
	for i = #all, 1, -1 do
		local entry = all[i]
		if #list >= max then
			break
		end
		if Shows(entry) and board.Matches(entry, terms) then
			list[#list + 1] = entry
		end
	end
	local out = {}
	for i = #list, 1, -1 do
		out[#out + 1] = list[i]
	end
	return out
end

local function Fill()
	terms = board.Terms(filters[current.key])
	view:Clear()
	hiddenRun = false
	if current.log then
		local f = current.log
		Follow(f)
		local n = f:GetNumMessages()
		for i = math.max(1, n - MAX + 1), n do
			AddLog(f:GetMessageInfo(i))
		end
	else
		local list, before = {}, nil
		for _, entry in ipairs(Entries(MAX)) do
			list[#list + 1] = Item(before, entry)
			before = entry
		end
		shown = CreateDataProvider(list)
		Settle()
		panel.msgs:SetDataProvider(shown)
		ToEnd()
	end
	view:ScrollToBottom()
	ShowView()
	ShowEmpty()
end

--------------------------------------------------------------------------------
-- Copy: choose messages, then their text, selected for Ctrl+C. Leaving it
-- clears what was chosen.
--------------------------------------------------------------------------------

local picks = {} -- { text, r, g, b, on, i }
local drag, lastPick

local function Picked()
	local n = 0
	for _, p in ipairs(picks) do
		n = n + (p.on and 1 or 0)
	end
	return n
end

local function ShowPicks()
	panel.list:ForEachFrame(function(row)
		if row.pick then
			row.check:SetChecked(row.pick.on and true or false)
			row.mark:SetShown(row.pick.on and true or false)
		end
	end)
	local n = Picked()
	panel.copyText:SetText(L.COPY_N:format(n))
	panel.copyText:SetEnabled(n > 0)
end

local function PickRange(a, b, on)
	for i = math.min(a, b), math.max(a, b) do
		picks[i].on = on or nil
	end
end

local function InitRow(row, pick)
	if not row.text then
		row.mark = row:CreateTexture(nil, "BACKGROUND")
		row.mark:SetAllPoints()
		row.mark:SetColorTexture(1, 0.82, 0, 0.15)
		local hover = row:CreateTexture(nil, "HIGHLIGHT")
		hover:SetAllPoints()
		hover:SetColorTexture(1, 1, 1, 0.06)
		row.check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
		row.check:SetSize(20, 20)
		row.check:SetPoint("TOPLEFT", 2, 0)
		row.check:EnableMouse(false)
		row.text = row:CreateFontString(nil, "ARTWORK")
		row.text:SetFont(view:GetFont())
		if row.text.SetNonSpaceWrap then
			row.text:SetNonSpaceWrap(true)
		end
		row.text:SetPoint("TOPLEFT", 26, -3)
		row.text:SetJustifyH("LEFT")
		row:SetScript("OnMouseDown", function(self, button)
			if button ~= "LeftButton" then
				return
			end
			local p = self.pick
			local on = not p.on
			PickRange(IsShiftKeyDown() and lastPick or p.i, p.i, on)
			drag, lastPick = { from = p.i, on = on }, p.i
			ShowPicks()
		end)
		row:SetScript("OnMouseUp", function()
			drag = nil
		end)
		row:SetScript("OnEnter", function(self)
			if drag and IsMouseButtonDown("LeftButton") then
				PickRange(drag.from, self.pick.i, drag.on)
				lastPick = self.pick.i
				ShowPicks()
			end
		end)
	end
	row.pick = pick
	row.text:SetWidth(math.max(100, panel.list:GetWidth() - 32))
	Write(row.text, pick.text)
	row.text:SetTextColor(pick.r or 1, pick.g or 1, pick.b or 1)
	row.check:SetChecked(pick.on and true or false)
	row.mark:SetShown(pick.on and true or false)
end

-- step: nil (reading), "pick" or "text"
local function Copy(step)
	copying = step ~= nil
	ShowView()
	panel.search:SetShown(not copying)
	panel.title:SetShown(not copying)
	panel.who:SetShown(not copying)
	panel.PinLook()
	panel.copy:SetShown(not copying)
	panel.cog:SetShown(not copying)
	panel.list:SetShown(step == "pick")
	panel.bar:SetShown(step == "pick")
	panel.all:SetShown(step == "pick")
	panel.none:SetShown(step == "pick")
	panel.copyText:SetShown(step == "pick")
	panel.back:SetShown(copying)
	panel.hint:SetShown(copying)
	panel.hint:SetText(step == "text" and L.COPY_HINT or T.PICK)
	panel.scroll:SetShown(step == "text")
	if step == "pick" then
		wipe(picks)
		lastPick, drag = nil, nil
		if current.log then
			for i = math.max(1, view:GetNumMessages() - PICK_MAX + 1), view:GetNumMessages() do
				local text, r, g, b = view:GetMessageInfo(i)
				picks[#picks + 1] = { text = text, r = r, g = g, b = b, i = #picks + 1 }
			end
		else
			for _, entry in ipairs(Entries(PICK_MAX)) do
				picks[#picks + 1] = { text = board.Line(entry), i = #picks + 1 }
			end
		end
		panel.list:SetDataProvider(CreateDataProvider(picks))
		panel.list:ScrollToEnd(ScrollBoxConstants and ScrollBoxConstants.NoScrollInterpolation)
		ShowPicks()
	elseif step == "text" then
		local lines = {}
		for _, p in ipairs(picks) do
			if p.on then
				lines[#lines + 1] = board.Plain(p.text)
			end
		end
		panel.plain = table.concat(lines, "\n")
		panel.box:SetWidth(panel.scroll:GetWidth())
		Write(panel.box, panel.plain)
		panel.box:SetFocus()
		panel.box:HighlightText()
		panel.scroll:SetVerticalScroll(0)
	else
		wipe(picks)
		lastPick, drag = nil, nil
		panel.box:ClearFocus()
	end
	ShowEmpty()
end

--------------------------------------------------------------------------------
-- The column on the left: the tabs, then the whispers (favourites first),
-- then the friends there is no conversation with yet
--------------------------------------------------------------------------------

local Select, TabMenu, NewTab -- below

local function MakeTabs()
	tabs = Tabs()
	-- the one open, as it is now
	for _, t in ipairs(tabs) do
		if current and t.key == current.key then
			current = t
		end
	end
end

local STAR = "auctionhouse-icon-favorite"
local ONLINE = "Interface\\FriendsFrame\\StatusIcon-Online"
local sideFirst = 1

-- "Name-Surname" and "Name Surname" are the same person
local function Norm(name)
	return (name:gsub("%-", " "):lower())
end

local classes -- [the class's name here] = its key
local function ClassKey(name)
	if not classes then
		classes = {}
		for _, list in ipairs({ LOCALIZED_CLASS_NAMES_MALE or {}, LOCALIZED_CLASS_NAMES_FEMALE or {} }) do
			for key, shown in pairs(list) do
				classes[shown] = key
			end
		end
	end
	return name and classes[name]
end

-- the friends, the game's and Battle.net's: the ones in WoW, then the ones
-- online somewhere else, then the rest, each in the game's order.
-- { with, name, class, bn, online } (online: "app" for one in no game,
-- only in Battle.net's app)
local APPS = { [BNET_CLIENT_APP or "App"] = true, [BNET_CLIENT_CLNT or "CLNT"] = true, BSAp = true } -- BSAp: the phone's
local function Friends()
	local inWow, elsewhere, off, seen = {}, {}, {}, {}
	local function Add(list, friend)
		if not seen[friend.with] then
			seen[friend.with] = true
			friend.online = list ~= off and (friend.app and "app" or true)
			list[#list + 1] = friend
		end
	end
	if BNGetNumFriends and C_BattleNet and C_BattleNet.GetFriendAccountInfo then
		for i = 1, BNGetNumFriends() or 0 do
			local info = C_BattleNet.GetFriendAccountInfo(i)
			if info and not Secret(info.accountName) and info.accountName and info.bnetAccountID then
				local game = info.gameAccountInfo
				local on = game and not Secret(game.isOnline) and game.isOnline
				local wow = on and game.clientProgram == (BNET_CLIENT_WOW or "WoW")
				Add(wow and inWow or on and elsewhere or off, { with = board.BNKey(info.bnetAccountID, info.battleTag), name = info.accountName,
					bn = info.bnetAccountID, app = on and APPS[game.clientProgram or ""], class = wow and ClassKey(game.className) or nil })
			end
		end
	end
	if C_FriendList and C_FriendList.GetNumFriends and C_FriendList.GetFriendInfoByIndex then
		local known = {}
		for _, c in ipairs(board.Convs()) do
			if c.name and not c.bn then
				known[Norm(c.name)] = c.with
			end
		end
		for i = 1, C_FriendList.GetNumFriends() or 0 do
			local info = C_FriendList.GetFriendInfoByIndex(i)
			if info and type(info.name) == "string" and not Secret(info.name) and info.name ~= "" then
				-- as the game writes it in a whisper: with a space
				local name = info.name:gsub("%-", " ")
				Add(info.connected and inWow or off, { with = known[Norm(name)] or name, name = name, class = ClassKey(info.className) })
			end
		end
	end
	local list = {}
	for _, some in ipairs({ inWow, elsewhere, off }) do
		for _, friend in ipairs(some) do
			list[#list + 1] = friend
		end
	end
	return list
end

--------------------------------------------------------------------------------
-- Who a conversation is with: what the game tells of a friend (its own or
-- Battle.net's), of someone in the group or the guild, and of a stranger
-- (class and race, once they have written). Nothing is asked of the server
-- but the lists of friends and of the guild.
--------------------------------------------------------------------------------

local Who, WhoLine, WhoTip, AskWho
do
	-- nil for what is secret, empty or missing
	local function V(value)
		if value == nil or Secret(value) or value == "" or value == 0 then
			return nil
		end
		return value
	end

	-- games with a code that says little
	local GAMES = { Pro = "Overwatch", WTCG = "Hearthstone", OSI = "Diablo II", D3 = "Diablo III", Fen = "Diablo IV",
		ANBS = "Diablo Immortal", Hero = "Heroes of the Storm", S1 = "StarCraft", S2 = "StarCraft II",
		W3 = "Warcraft III", WoW = "World of Warcraft" }

	-- a Battle.net friend's game account, into w
	local function Game(w, game)
		if not game then
			return
		end
		local program = V(game.clientProgram)
		w.online = V(game.isOnline) and true or false
		if not w.online then
			return
		end
		if program == (BNET_CLIENT_WOW or "WoW") then
			w.char = V(game.characterName)
			w.level, w.race, w.class = V(game.characterLevel), V(game.raceName), V(game.className)
			w.key = V(game.classFilename) or ClassKey(w.class)
			w.zone = V(game.areaName) or V(game.richPresence)
			w.faction = V(game.factionName)
			-- another WoW: which one
			local project = V(game.wowProjectID)
			if project and WOW_PROJECT_ID and project ~= WOW_PROJECT_ID then
				w.game, w.zone = GAMES.WoW, V(game.richPresence) or w.zone
			end
		elseif program and not APPS[program] then
			w.game, w.zone = GAMES[program], V(game.richPresence)
		else
			w.app = true
		end
		w.afk, w.dnd = V(game.isGameAFK) and true, V(game.isGameBusy) and true
	end

	-- class and race, from the character's id
	local function ById(w, guid)
		if guid and GetPlayerInfoByGUID then
			local class, key, race = GetPlayerInfoByGUID(guid)
			w.class, w.key, w.race = w.class or V(class), w.key or V(key), w.race or V(race)
		end
	end

	local function Friend(w, name)
		if not (C_FriendList and C_FriendList.GetNumFriends and C_FriendList.GetFriendInfoByIndex) then
			return
		end
		for i = 1, C_FriendList.GetNumFriends() or 0 do
			local info = C_FriendList.GetFriendInfoByIndex(i)
			local known = info and V(info.name)
			if known and Norm(known) == name then
				w.online = V(info.connected) and true or false
				w.note = V(info.notes)
				w.level, w.class = V(info.level), V(info.className)
				if w.online then
					w.zone, w.afk, w.dnd = V(info.area), V(info.afk) and true, V(info.dnd) and true
				end
				ById(w, V(info.guid))
				return true
			end
		end
	end

	local function Grouped(w, name)
		if not (IsInGroup and IsInGroup() and GetRaidRosterInfo) then
			return
		end
		for i = 1, GetNumGroupMembers() or 0 do
			local who, _, _, level, class, key, zone, online = GetRaidRosterInfo(i)
			who = V(who)
			if who and Norm(who) == name then
				w.level, w.class, w.key, w.zone = V(level), V(class), V(key), V(zone)
				if not Secret(online) then
					w.online = online and true or false
				end
				return true
			end
		end
	end

	local function InGuild(w, name, guid)
		if not (IsInGuild and IsInGuild() and GetGuildRosterInfo and GetNumGuildMembers) then
			return
		end
		for i = 1, (GetNumGuildMembers()) or 0 do
			local who, _, _, level, class, zone, note, _, online, status, key, _, _, _, _, _, id = GetGuildRosterInfo(i)
			who, id = V(who), V(id)
			if who and (guid and id == guid or Norm(who) == name) then
				w.level, w.class, w.key, w.note = V(level), V(class), V(key), V(note)
				w.online = V(online) and true or false
				if w.online then
					w.zone = V(zone)
					status = V(status)
					w.afk, w.dnd = status == 1, status == 2
				end
				return true
			end
		end
	end

	-- with: the conversation's; name and bn, for a friend with none open
	function Who(with, name, bn)
		local c = board.Conv(with)
		local w = {}
		name, bn = c and c.name or name, c and c.bn or bn
		if bn then
			local info = C_BattleNet and C_BattleNet.GetAccountInfoByID and C_BattleNet.GetAccountInfoByID(bn)
			if info then
				Game(w, info.gameAccountInfo)
				w.note = V(info.note)
				w.afk, w.dnd = w.afk or V(info.isAFK) and true, w.dnd or V(info.isDND) and true
				if w.online == false then
					w.last = V(info.lastOnlineTime)
				end
			end
			return w
		end
		if type(name) ~= "string" or Secret(name) then
			return w
		end
		local guid = c and c.guid
		local norm = Norm(name)
		if not (Friend(w, norm) or Grouped(w, norm) or InGuild(w, norm, guid)) and guid
			and C_BattleNet and C_BattleNet.GetGameAccountInfoByGUID then
			-- a Battle.net friend, written to by the character's name
			Game(w, C_BattleNet.GetGameAccountInfoByGUID(guid))
			w.char = nil
		end
		ById(w, guid)
		w.key = w.key or ClassKey(w.class) or c and c.class
		w.class = w.class or w.key and LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[w.key]
		return w
	end

	local function Away(w)
		return w.online ~= false and (w.dnd and T.BUSY or w.afk and T.AWAY) or nil
	end

	local function Offline(w)
		local ago = w.last and time() - w.last
		if ago and ago > 0 and SecondsToTime then
			return T.OFFLINE_FOR:format(SecondsToTime(math.max(ago, 60), true, true, 1))
		end
		return T.OFFLINE
	end

	-- "60 Paladin", or without a level "Human Paladin"
	local function Kind(w, full)
		local parts = {}
		parts[#parts + 1] = w.level and tostring(w.level)
		if w.race and (full or not w.level) then
			parts[#parts + 1] = w.race
		end
		if w.class then
			local hex = full and board.ClassHex(w.key)
			parts[#parts + 1] = hex and ("|cff" .. hex .. w.class .. "|r") or w.class
		end
		return #parts > 0 and table.concat(parts, " ") or nil
	end

	-- next to the name, over the text
	function WhoLine(with)
		local w = Who(with)
		local parts = {}
		local function Put(text)
			if text then
				parts[#parts + 1] = text
			end
		end
		Put(w.char)
		Put(Kind(w))
		if w.online == false then
			Put(Offline(w))
		else
			Put(w.game)
			Put(w.zone)
			Put(w.app and T.IN_APP)
			Put(Away(w))
		end
		return table.concat(parts, "  ·  ")
	end

	-- all of it, with the mouse over the name in the column
	function WhoTip(b, with, name, bn)
		local w = Who(with, name, bn)
		local c = board.Conv(with)
		local title = c and c.short or name
		if not title then
			return
		end
		local lines = {}
		local function Put(text, grey)
			if text then
				lines[#lines + 1] = { text, grey }
			end
		end
		Put(w.char)
		Put(Kind(w, true))
		Put(w.faction)
		if w.online == false then
			Put(Offline(w), true)
		else
			Put(w.game)
			Put(w.zone)
			Put(w.app and T.IN_APP, true)
			Put(Away(w), true)
		end
		Put(w.note and T.NOTE:format(w.note), true)
		if #lines == 0 then
			return
		end
		GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
		GameTooltip:SetText(title)
		for _, line in ipairs(lines) do
			local shade = line[2] and 0.6 or 1
			GameTooltip:AddLine(line[1], shade, shade, shade, true)
		end
		GameTooltip:Show()
	end

	-- the lists, asked again: the answers come by event
	local asked = 0
	function AskWho()
		if GetTime() - asked < 10 then
			return
		end
		asked = GetTime()
		if C_FriendList and C_FriendList.ShowFriends then
			pcall(C_FriendList.ShowFriends)
		end
		if IsInGuild and IsInGuild() and C_GuildInfo and C_GuildInfo.GuildRoster then
			pcall(C_GuildInfo.GuildRoster)
		end
	end
end

local function ConvMenu(with)
	return function(_, root)
		local c = board.Conv(with)
		if not c then
			return
		end
		root:CreateTitle(c.short or "?")
		root:CreateButton(c.fav and L.CONV_UNFAV or L.CONV_FAV, function()
			c.fav = (not c.fav) or nil
			panel.Side()
		end)
		PinMenu(root, { conv = with })
		root:CreateButton(L.CONV_CLOSE, function()
			Unpin({ conv = with })
			c.closed, c.fav, c.unread = true, nil, nil
			if current and current.conv == with then
				Select(tabs[1])
			else
				panel.Side()
			end
		end)
	end
end

local function Coloured(name, class)
	local hex = board.ClassHex(class)
	return hex and ("|cff" .. hex .. name .. "|r") or name
end

-- the column's rows, in order
local function SideRows()
	local rows = { { title = T.TABS } }
	local function Add(own)
		for _, t in ipairs(tabs) do
			if (t.index ~= nil) == own then
				rows[#rows + 1] = { tab = t, text = t.name ~= "" and t.name or "?", selected = current and current.key == t.key }
			end
		end
	end
	Add(false)
	rows[#rows + 1] = { title = T.MINE, line = true, plus = true }
	Add(true)
	-- the friends online, favourites first, with or without a conversation
	local unread, shown, isFriend = 0, {}, {}
	local friends = Friends()
	rows[#rows + 1] = { title = T.FRIENDS, line = true }
	for _, fav in ipairs({ true, false }) do
		for _, f in ipairs(friends) do
			isFriend[f.with] = true
			local c = board.Conv(f.with)
			c = c and not c.closed and c or nil
			if f.online and (c and c.fav and true or false) == fav then
				shown[f.with] = true
				unread = unread + (c and tonumber(c.unread) or 0)
				rows[#rows + 1] = { with = f.with, friend = f, online = f.online, count = c and c.unread,
					text = Coloured(f.name, f.class or c and c.class), selected = current and current.conv == f.with }
			end
		end
	end
	if not next(shown) then
		rows[#rows + 1] = { note = T.FRIENDS_NONE }
	end
	-- the other conversations, favourites first. A friend offline is here
	-- once something was said.
	rows[#rows + 1] = { title = L.SIDE_WHISPERS, line = true }
	local any = false
	for _, c in ipairs(board.Convs()) do
		if not shown[c.with] and (c.at or c.fav and not isFriend[c.with]) then
			any = true
			unread = unread + (tonumber(c.unread) or 0)
			rows[#rows + 1] = { with = c.with, text = Coloured(c.short or "?", c.class), count = c.unread,
				selected = current and current.conv == c.with }
		end
	end
	if not any then
		rows[#rows + 1] = { note = L.NO_WHISPERS }
	end
	return rows, unread
end

-- a pin to click: gold while what() is pinned, grey while not
local PIN = "friends-icon-pinned"
local function MakePin(parent, size, what)
	local p = CreateFrame("Button", nil, parent)
	p:SetSize(size, size)
	local art = p:CreateTexture(nil, "ARTWORK")
	art:SetAllPoints()
	local has = SetGo.Art and SetGo.Art.AtlasExists and SetGo.Art.AtlasExists(PIN)
	if has then
		art:SetAtlas(PIN)
		p:SetHighlightAtlas(PIN, "ADD")
	else
		p:SetHighlightTexture("Interface\\Buttons\\LockButton-Border", "ADD")
	end
	function p.Look(on)
		if not has then
			art:SetTexture("Interface\\Buttons\\LockButton-" .. (on and "Locked" or "Unlocked") .. "-Up")
		end
		art:SetDesaturated(not on)
		art:SetAlpha(on and 1 or 0.5)
	end
	p:SetScript("OnClick", function()
		local t = what()
		if not t then
			return
		end
		if PinOf(t) then
			Unpin(t)
		else
			Pin(t)
		end
		panel.Side()
	end)
	Tip(p, function()
		local t = what()
		return t and PinOf(t) and T.UNPIN or T.PIN
	end, T.PIN_DESC)
	return p
end

-- a person's star: gold for a favourite, grey for the others
local function MakeStar(b)
	local s = CreateFrame("Button", nil, b)
	s:SetSize(14, 14)
	local art = s:CreateTexture(nil, "ARTWORK")
	art:SetAllPoints()
	if SetGo.Art and SetGo.Art.AtlasExists and SetGo.Art.AtlasExists(STAR) then
		art:SetAtlas(STAR)
		s:SetHighlightAtlas(STAR, "ADD")
	else
		art:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
	end
	local function Fav()
		local c = b.row and b.row.with and board.Conv(b.row.with)
		return c and not c.closed and c.fav and true or false
	end
	function s.Look()
		local on = Fav()
		art:SetDesaturated(not on)
		s:SetAlpha(on and 1 or b:IsMouseOver() and 0.5 or 0)
	end
	s:SetScript("OnClick", function()
		local r = b.row
		if not (r and r.with) then
			return
		end
		local on = not Fav()
		if r.friend then
			board.Open(r.with, r.friend.name, r.friend.class, r.friend.bn)
		end
		local c = board.Conv(r.with)
		if c then
			c.fav = on or nil
		end
		GameTooltip_Hide() -- another row is under the mouse now
		panel.Side()
	end)
	Tip(s, function()
		return Fav() and L.CONV_UNFAV or L.CONV_FAV
	end, T.FAV_DESC)
	return s
end

-- what a row pins: a tab of the player's (a person is pinned from its menu,
-- or over the text)
local function RowPin(r)
	local t = r and r.tab
	return t and CanPin(t) and t or nil
end

-- a tab's pin shows always; a person's star, for a favourite or under the mouse
local function RowPinLook(b)
	local t = RowPin(b.row)
	b.pin:SetShown(t ~= nil)
	if t then
		b.pin.Look(PinOf(t) ~= nil)
	end
	b.star:SetShown(b.row.with ~= nil)
	b.star.Look()
end

local function MakeRow(side, i)
	local b = CreateFrame("Button", nil, side)
	b:SetHeight(ROW_H)
	b:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
	b:SetPoint("RIGHT", -4, 0)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b.sel = b:CreateTexture(nil, "BACKGROUND")
	b.sel:SetAllPoints()
	b.sel:SetColorTexture(1, 0.82, 0, 0.18)
	b.hover = b:CreateTexture(nil, "HIGHLIGHT")
	b.hover:SetAllPoints()
	b.hover:SetColorTexture(1, 1, 1, 0.08)
	b.line = b:CreateTexture(nil, "ARTWORK")
	b.line:SetPoint("TOPLEFT", 4, -1)
	b.line:SetPoint("TOPRIGHT", -4, -1)
	b.line:SetHeight(1)
	b.line:SetColorTexture(1, 1, 1, 0.2)
	b.count = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	b.count:SetPoint("RIGHT", -24, 0) -- the pin is after it
	b.dot = b:CreateTexture(nil, "OVERLAY")
	b.dot:SetSize(14, 14)
	b.dot:SetPoint("RIGHT", b.count, "LEFT", -1, 0)
	b.dot:SetTexture(ONLINE)
	b.name = b:CreateFontString(nil, "OVERLAY")
	b.name:SetFontObject(ROW_FONT)
	b.name:SetJustifyH("LEFT")
	b.name:SetWordWrap(false)
	b.pin = MakePin(b, 14, function()
		return RowPin(b.row)
	end)
	b.pin:SetPoint("RIGHT", -5, 0)
	b.star = MakeStar(b)
	b.star:SetPoint("RIGHT", -5, 0)
	b.star:HookScript("OnLeave", function()
		RowPinLook(b)
	end)
	b:SetScript("OnClick", function(self, button)
		local r = self.row
		if r.tab then
			if button == "RightButton" then
				if r.tab.tab then
					MenuUtil.CreateContextMenu(self, TabMenu(r.tab))
				end
			else
				Select(r.tab)
			end
		elseif r.with then
			if r.friend then
				board.Open(r.with, r.friend.name, r.friend.class, r.friend.bn)
			end
			if button == "RightButton" then
				MenuUtil.CreateContextMenu(self, ConvMenu(r.with))
				return
			end
			Select({ key = "P:" .. r.with, conv = r.with })
		end
	end)
	-- a person: who they are and where
	b:SetScript("OnEnter", function(self)
		RowPinLook(self)
		local r = self.row
		if r.with then
			WhoTip(self, r.with, r.friend and r.friend.name, r.friend and r.friend.bn)
		end
	end)
	b:SetScript("OnLeave", function(self)
		GameTooltip_Hide()
		RowPinLook(self)
	end)
	side.rows[i] = b
	return b
end

local function Side()
	local side = panel.side
	local open = not Saved("noSide")
	side:SetShown(open)
	local list, unread = SideRows()
	panel.sideToggle.text:SetText(open and "<" or unread > 0 and ("> |cffffd100" .. unread .. "|r") or ">")
	-- the title, the filter and the text start where the column ends
	local x = open and SIDE_W + 12 or 12
	panel.titleX = math.max(x, 46)
	panel.title:SetPoint("TOPLEFT", panel.titleX, -12)
	panel.Title()
	panel.hint:SetPoint("TOPLEFT", math.max(x, 46), -13)
	panel.search:SetPoint("TOPLEFT", x + 6, -34)
	view:SetPoint("TOPLEFT", x, -60)
	panel.room:SetPoint("TOPLEFT", x, -60)
	panel.list:SetPoint("TOPLEFT", x, -36)
	panel.scroll:SetPoint("TOPLEFT", x, -36)
	side.plus:Hide()
	panel.PinLook()
	if not open then
		return
	end
	local rows = math.max(1, math.floor(side:GetHeight() / ROW_H))
	side.fit = rows
	sideFirst = math.max(1, math.min(sideFirst, #list - rows + 1))
	for i = 1, math.max(rows, #side.rows) do
		local r = i <= rows and list[sideFirst + i - 1] or nil
		local b = side.rows[i] or r and MakeRow(side, i)
		if b then
			b:SetShown(r ~= nil)
		end
		if r then
			b.row = r
			local plain = r.title or r.note
			b:EnableMouse(not plain)
			b.name:ClearAllPoints()
			b.name:SetPoint("LEFT", plain and 6 or 10, r.title and -2 or 0)
			if plain then
				b.name:SetPoint("RIGHT", r.plus and -22 or -4, 0)
			elseif r.online then
				b.name:SetPoint("RIGHT", b.dot, "LEFT", -2, 0)
			else
				b.name:SetPoint("RIGHT", b.count, "LEFT", -3, 0)
			end
			b.name:SetFontObject(r.title and TITLE_FONT or r.note and NOTE_FONT or ROW_FONT)
			b.name:SetText(plain or r.text)
			b.count:SetText(r.count and tostring(r.count) or "")
			b.dot:SetShown(r.online and true or false)
			b.dot:SetAlpha(r.online == "app" and 0.45 or 1)
			b.sel:SetShown(r.selected and true or false)
			RowPinLook(b)
			b.line:SetShown(r.line and i > 1 or false)
			if r.plus then
				side.plus:ClearAllPoints()
				side.plus:SetPoint("RIGHT", b, "RIGHT", -4, -2)
				side.plus:Show()
			end
		end
	end
end

--------------------------------------------------------------------------------
-- What a tab shows: a right click on the tab
--------------------------------------------------------------------------------

local function Again()
	return MenuResponse and MenuResponse.Refresh
end

-- t's own list to change: a chat's tab stops following its window
local function Own(t)
	if t.window then
		Windows()[t.window] = t.tab
	end
	return t.tab
end

local function Changed(t)
	if t.index then
		PinAgain(t)
	end
	if current and current.key == t.key then
		Fill()
	end
	return Again()
end

local function Rebuild()
	MakeTabs()
	local found
	for _, t in ipairs(tabs) do
		if current and t.key == current.key then
			found = true
		end
	end
	if current and not current.conv and not found then
		current = nil
		Select(tabs[1])
		return
	end
	panel.Title()
	Side()
end

function NewTab()
	board.Ask(L.NAME_PROMPT, L.TAB_NEW:format(#board.Tabs() + 1), function(text)
		local list = board.Tabs()
		list[#list + 1] = { name = text ~= "" and text or L.TAB_NEW:format(#list + 1), channels = {}, types = {}, zoneFree = true }
		MakeTabs()
		Select(tabs[#tabs])
	end)
end

-- the tabs' places changed: what was kept by place goes
local function Moved()
	for _, kept in ipairs({ filters, last }) do
		for key in pairs(kept) do
			if key:find("^B:") then
				kept[key] = nil
			end
		end
	end
end

function TabMenu(t)
	return function(_, root)
		root:CreateTitle(t.name)
		local chans = root:CreateButton(L.MENU_CHANNELS)
		chans:CreateCheckbox(L.ALL_CHANNELS, function()
			return t.tab.channels == nil
		end, function()
			local tab = Own(t)
			tab.channels = tab.channels == nil and {} or nil
			return Changed(t)
		end)
		chans:CreateDivider()
		for _, name in ipairs(board.ChannelChoices()) do
			chans:CreateCheckbox(name, function()
				return t.tab.channels == nil or t.tab.channels[name] and true or false
			end, function()
				local tab = Own(t)
				if tab.channels == nil then
					-- from "all": every one but this
					tab.channels = {}
					for _, other in ipairs(board.ChannelChoices()) do
						tab.channels[other] = other ~= name or nil
					end
				else
					tab.channels[name] = (not tab.channels[name]) or nil
				end
				return Changed(t)
			end)
		end
		local function Kinds(parent, list)
			for _, g in ipairs(list) do
				parent:CreateCheckbox(L["KIND_" .. g.key], function()
					return t.tab.types[g.key] and true or false
				end, function()
					local tab = Own(t)
					tab.types[g.key] = (not tab.types[g.key]) or nil
					return Changed(t)
				end)
			end
		end
		Kinds(root:CreateButton(L.MENU_GAME), board.GAME)
		Kinds(root:CreateButton(L.MENU_PLAYERS), board.PLAYERS)
		root:CreateCheckbox(L.TAB_HISTORY, function()
			return t.tab.history ~= false
		end, function()
			local tab = Own(t)
			tab.history = tab.history == false and nil or false
			return Again()
		end)
		PinMenu(root, t)
		board.HideMenu(root:CreateButton(L.MENU_HIDE))
		root:CreateDivider()
		if t.window then
			local f = _G[t.window]
			if AddChatWindowMessages and RemoveChatWindowMessages then
				local small = root:CreateButton(T.SMALL)
				for _, list in ipairs({ board.PLAYERS, board.GAME }) do
					for _, g in ipairs(list) do
						if next(Groups(g.key)) then
							small:CreateCheckbox(L["KIND_" .. g.key], function()
								return SmallHas(f, g.key)
							end, function()
								-- what shows here stays as it is
								Own(t)
								SmallSet(f, g.key, not SmallHas(f, g.key))
								return Again()
							end)
						end
					end
					small:CreateDivider()
				end
				small:CreateTitle(T.SMALL_NOTE)
			end
			if Windows()[t.window] then
				root:CreateButton(T.SAME, function()
					Windows()[t.window] = nil
					Rebuild()
					Fill()
				end)
			end
		else
			root:CreateButton(L.TAB_RENAME, function()
				board.Ask(L.NAME_PROMPT, t.name, function(text)
					if text ~= "" then
						t.tab.name = text
						PinAgain(t)
						Rebuild()
					end
				end)
			end)
			-- the first one stays first
			for _, step in ipairs({ -1, 1 }) do
				local to = t.index + step
				if t.index > 1 and to > 1 and board.Tabs()[to] then
					root:CreateButton(step < 0 and T.UP or T.DOWN, function()
						local list = board.Tabs()
						if list[t.index] ~= t.tab or not list[to] then
							return
						end
						list[t.index], list[to] = list[to], list[t.index]
						Moved()
						-- the open one is still the open one
						local open = current and current.index
						if open == t.index then
							current.key = "B:" .. to
						elseif open == to then
							current.key = "B:" .. t.index
						end
						Rebuild()
					end)
				end
			end
			if t.index > 1 then
				root:CreateButton(L.TAB_DELETE, function()
					local list = board.Tabs()
					if list[t.index] ~= t.tab then
						return
					end
					Unpin(t)
					table.remove(list, t.index)
					Moved()
					local open = current and current.index
					if open and open >= t.index then
						current = nil
						MakeTabs()
						Select(tabs[1])
					else
						Rebuild()
					end
				end)
			end
		end
	end
end

--------------------------------------------------------------------------------
-- The window
--------------------------------------------------------------------------------

-- the tab or the person shown, over the text; after the name, who they are
local function Title()
	local c = current and current.conv and board.Conv(current.conv)
	panel.title:SetText(c and Coloured(c.short or "?", c.class) or current and current.name or "")
	-- as wide as the name, up to the buttons on the right; the rest is who's
	local room = panel:GetWidth() - (panel.titleX or SIDE_W + 12) - 2 * panel.cog:GetWidth() - 52
	panel.title:SetWidth(0)
	local wide = panel.title:GetStringWidth()
	if Secret(wide) or wide > room then
		wide = room
	end
	wide = math.max(1, math.ceil(wide) + 1)
	panel.title:SetWidth(wide)
	local left = room - wide - 8
	panel.who:SetText(c and left > 30 and WhoLine(current.conv) or "")
	panel.who:SetWidth(math.max(1, left))
end

-- the tab to open next time, kept with the character (not a
-- conversation that isn't kept)
local function Reopen()
	if SetGoSpeakCharDB and current and current.key ~= "" and (not current.conv or board.Lasts(current.conv)) then
		SetGoSpeakCharDB.lastTab = { key = current.key, conv = current.conv }
	end
end

function Select(t)
	Remember()
	current = t
	if copying then
		Copy()
	end
	panel.Title()
	panel.PinLook()
	-- a pinned one's filter is kept with its pin
	local pin = PinOf(t)
	if pin and not filters[t.key] then
		filters[t.key] = pin.filter
	end
	panel.search:SetText(filters[t.key] or "")
	if t.conv then
		local c = board.Conv(t.conv)
		if c then
			c.unread = nil
			AskWho()
			WriteTo({ type = c.bn and "BN_WHISPER" or "WHISPER", tell = c.name })
		end
	else
		WriteTo(last[t.key] or Default(t))
	end
	-- being written in, it stays: the click on the tab took the cursor out
	-- of it (and closed it, if empty) a moment ago
	if was and (was.box:HasFocus() or GetTime() - left < 1) then
		Type()
		Namer(was.box)
	end
	Reopen()
	Side()
	Fill()
end

-- on the chat's corner nearest the screen's: it grows away from there
local function Place()
	local chat = ChatFrame1
	local x, y = chat:GetCenter()
	local scale = chat:GetEffectiveScale() / UIParent:GetEffectiveScale()
	local ux, uy = UIParent:GetCenter()
	local left = not x or x * scale <= ux
	local bottom = not y or y * scale <= uy
	local corner = (bottom and "BOTTOM" or "TOP") .. (left and "LEFT" or "RIGHT")
	panel:ClearAllPoints()
	panel:SetPoint(corner, chat, corner, left and -6 or 6, bottom and -4 or 4)
	local far = (bottom and "TOP" or "BOTTOM") .. (left and "RIGHT" or "LEFT")
	panel.far = far
	local grip = panel.grip
	grip:ClearAllPoints()
	grip:SetPoint(far, panel, far, left and -2 or 2, bottom and -2 or 2)
	-- the art is for the bottom right corner
	for _, tex in ipairs({ grip:GetNormalTexture(), grip:GetHighlightTexture(), grip:GetPushedTexture() }) do
		tex:SetTexCoord(left and 0 or 1, left and 1 or 0, bottom and 1 or 0, bottom and 0 or 1)
	end
end

-- Blizzard's box, under the window, as wide as it
local function PlaceBox()
	local box = was.box
	box:ClearAllPoints()
	box:SetPoint("TOPLEFT", panel, "BOTTOMLEFT", 0, -2 - board.BoxGap())
	box:SetPoint("TOPRIGHT", panel, "BOTTOMRIGHT", 0, -2 - board.BoxGap())
end

local function TakeBox()
	local box = Box()
	was = { box = box, points = {}, type = box:GetAttribute("stickyType"), channel = box:GetAttribute("channelTarget"),
		tell = box:GetAttribute("tellTarget") }
	for i = 1, box:GetNumPoints() do
		was.points[i] = { box:GetPoint(i) }
	end
	PlaceBox()
end

local function GiveBox()
	if not was then
		return
	end
	local box = was.box
	box:ClearAllPoints()
	for _, p in ipairs(was.points) do
		box:SetPoint(unpack(p))
	end
	box:SetAttribute("channelTarget", was.channel)
	box:SetAttribute("tellTarget", was.tell)
	if was.type then
		box:SetAttribute("stickyType", was.type)
		box:SetAttribute("chatType", was.type)
	end
	Header(box)
	was = nil
end

-- a new message
local function Heard(entry)
	PinHeard(entry)
	if not (panel and panel:IsShown() and current) then
		return
	end
	if entry.with then
		if entry.with == current.conv then
			board.Conv(entry.with).unread = nil
		end
		Side()
	end
	if Shows(entry) and board.Matches(entry, terms) then
		AddMessage(entry)
		panel.empty:SetShown(false)
	end
end

local COG = "common-dropdown-a-button-settings-%sshadowless"

-- The line between the column and the messages, not in the column (that
-- cuts what goes past its edge). Bordered: the bank's divider, turned to
-- stand up. Soft: the line of the end of a mission, turned too; without it,
-- white going out towards its ends.
local function Divider(side)
	local d = CreateFrame("Frame", nil, panel)
	d:SetPoint("TOP", side, "TOPRIGHT", 3, 0)
	d:SetPoint("BOTTOM", side, "BOTTOMRIGHT", 3, 0)
	d:SetWidth(2)
	-- a lying line of Blizzard's, standing up, its left end up; nil when the
	-- game doesn't have it
	local function Standing(name, scale, most)
		local info = SetGo.Art and SetGo.Art.AtlasExists and SetGo.Art.AtlasExists(name) and C_Texture.GetAtlasInfo(name)
		local file = info and (info.file or info.filename)
		if not (file and info.height and info.leftTexCoord) then
			return
		end
		local l, r, t, b = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
		local tex = d:CreateTexture(nil, "ARTWORK")
		tex:SetPoint("TOP")
		tex:SetPoint("BOTTOM")
		tex:SetTexture(file)
		tex:SetTexCoord(l, b, r, b, l, t, r, t)
		-- no wider than the room here
		tex:SetWidth(math.min(most, info.height * scale))
		return tex
	end
	-- the bank draws it at this scale
	local bank = Standing("bank-divider", 0.48, 14)
	if not bank then
		bank = d:CreateTexture(nil, "ARTWORK")
		bank:SetPoint("TOP")
		bank:SetPoint("BOTTOM")
		bank:SetColorTexture(1, 1, 1, 0.2)
		bank:SetWidth(1)
	end
	local line = Standing("Adventure-MissionEnd-Line", 1, 14)
	local soft = {}
	if line then
		soft[1] = line
	end
	for i, up in ipairs(line and {} or { true, false }) do
		local half = d:CreateTexture(nil, "ARTWORK")
		half:SetWidth(2)
		half:SetPoint(up and "TOP" or "BOTTOM")
		half:SetPoint(up and "BOTTOM" or "TOP", d, "CENTER")
		half:SetColorTexture(1, 1, 1, 1)
		local clear, white = CreateColor(1, 1, 1, 0), CreateColor(1, 1, 1, 0.35)
		-- from the bottom to the top
		half:SetGradient("VERTICAL", up and white or clear, up and clear or white)
		soft[i] = half
	end
	function d.Look(bordered)
		bank:SetShown(bordered)
		for _, half in ipairs(soft) do
			half:SetShown(not bordered)
		end
	end
	side:HookScript("OnShow", function()
		d:Show()
	end)
	side:HookScript("OnHide", function()
		d:SetShown(side:IsShown())
	end)
	return d
end

-- While the window is open the small chat is out of sight: its windows,
-- their tabs, the buttons next to them and the pinned window. Blizzard's are
-- only made invisible and let go of the mouse, never hidden: the typing box
-- is inside one of them.
local BESIDE = { "GeneralDockManager", "SetGoSpeakTabNames", "QuickJoinToastButton", "ChatFrameMenuButton",
	"ChatFrameChannelButton", "ChatFrameToggleVoiceDeafenButton", "ChatFrameToggleVoiceMuteButton",
	"TextToSpeechButtonFrame" }
local boxAlpha = {} -- [typing box] = ignored its parent's alpha before
local cogHidden = false -- the small chat's settings button, by us

local function Quiet(on)
	if not (SetGo.Ghost and SetGo.NoMouse) then
		return
	end
	for _, name in ipairs(CHAT_FRAMES or { "ChatFrame1" }) do
		local box = _G[name .. "EditBox"]
		if box and box.SetIgnoreParentAlpha then
			if on and boxAlpha[box] == nil then
				boxAlpha[box] = box:IsIgnoringParentAlpha() and true or false
				box:SetIgnoreParentAlpha(true)
			elseif not on and boxAlpha[box] ~= nil then
				box:SetIgnoreParentAlpha(boxAlpha[box])
				boxAlpha[box] = nil
			end
		end
		for _, frame in ipairs({ _G[name] or false, _G[name .. "Tab"] or false }) do
			if frame then
				SetGo.Ghost(frame, on)
				SetGo.NoMouse(frame, on)
			end
		end
	end
	for _, name in ipairs(BESIDE) do
		SetGo.Ghost(_G[name], on)
		SetGo.NoMouse(_G[name], on)
	end
	-- it is on the chat's edge, where the window may not cover it
	local cog = ChatFrameMenuButton
	if cog and on and cog:IsShown() then
		cogHidden = true
		cog:Hide()
	elseif cog and not on and cogHidden then
		cogHidden = false
		cog:Show()
	end
	if pinBox then
		pinBox:SetShown(not on and #Pins() > 0)
	end
end

local function Build()
	panel = CreateFrame("Frame", "SetGoChatExpand", UIParent)
	panel:Hide()
	panel:SetFrameStrata("HIGH")
	panel:SetToplevel(true)
	panel:EnableMouse(true)
	panel:SetClampedToScreen(true)
	panel:SetResizable(true)
	panel:SetResizeBounds(MIN_W, MIN_H)
	panel:SetSize(math.max(MIN_W, Saved("width") or math.max(560, ChatFrame1:GetWidth() + 12)), math.max(MIN_H, Saved("height") or 420))
	tinsert(UISpecialFrames, "SetGoChatExpand")

	-- Speak!'s look, the small chat's. Its opacity is not the small chat's:
	-- this one is to be read.
	panel.dress = board.Dress(panel, true)
	local function Opacity()
		panel.dress.Fade(true, true, Saved("alpha") or 0.92)
	end
	Opacity()
	local flats = {}
	local divider -- between the column and the messages
	local function Has(atlas)
		return SetGo.Art and SetGo.Art.AtlasExists and SetGo.Art.AtlasExists(atlas) or false
	end
	-- a field, once at its frame level. Bordered: the bronze box of
	-- Blizzard's search fields. Soft: a light fill in a thin line with round
	-- corners.
	local function Flat(region)
		local box = CreateFrame("Frame", nil, region, BackdropTemplateMixin and "BackdropTemplate" or nil)
		box:SetAllPoints()
		box:SetFrameLevel(math.max(0, region:GetFrameLevel() - 1))
		if box.SetBackdrop then
			box:SetBackdrop({
				bgFile = "Interface\\Buttons\\WHITE8X8",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
				edgeSize = 10,
				insets = { left = 2, right = 2, top = 2, bottom = 2 },
			})
		end
		local bronze
		if Has("common-search-border-left") and Has("common-search-border-middle") and Has("common-search-border-right") then
			bronze = {}
			for i, side in ipairs({ "left", "right", "middle" }) do
				bronze[i] = region:CreateTexture(nil, "BACKGROUND")
				bronze[i]:SetAtlas("common-search-border-" .. side)
			end
			bronze[1]:SetPoint("TOPLEFT")
			bronze[1]:SetPoint("BOTTOMLEFT")
			bronze[1]:SetWidth(8)
			bronze[2]:SetPoint("TOPRIGHT")
			bronze[2]:SetPoint("BOTTOMRIGHT")
			bronze[2]:SetWidth(8)
			bronze[3]:SetPoint("TOPLEFT", bronze[1], "TOPRIGHT")
			bronze[3]:SetPoint("BOTTOMRIGHT", bronze[2], "BOTTOMLEFT")
		end
		flats[#flats + 1] = function(bordered)
			for _, tex in ipairs(bronze or {}) do
				tex:SetShown(bordered)
			end
			box:SetShown(not (bordered and bronze))
			if box.SetBackdrop then
				box:SetBackdropColor(1, 1, 1, 0.07)
				if bordered then
					box:SetBackdropBorderColor(0.72, 0.53, 0.3, 1)
				else
					box:SetBackdropBorderColor(1, 1, 1, 0.45)
				end
			end
		end
	end
	-- the look changed in Speak!'s settings, or the window opens
	function panel.dress.changed()
		local bordered = board.Look() == "bordered"
		for _, flat in ipairs(flats) do
			flat(bordered)
		end
		divider.Look(bordered)
		if was and panel:IsShown() then
			PlaceBox()
		end
	end
	local level = panel:GetFrameLevel() + 5

	local function Small(text, width, onClick)
		local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
		b:SetSize(width, 22)
		b:SetNormalFontObject(GameFontNormalSmall)
		b:SetHighlightFontObject(GameFontHighlightSmall)
		b:SetDisabledFontObject(GameFontDisableSmall)
		b:SetText(text)
		b:SetFrameLevel(level)
		b:SetScript("OnClick", onClick)
		return b
	end
	-- the top row: the column's arrow, the title and close; under it, as wide
	-- as the text, the filter, Copy and the cog
	local toggle = CreateFrame("Button", nil, panel)
	panel.sideToggle = toggle
	toggle:SetSize(34, 20)
	toggle:SetPoint("TOPLEFT", 6, -9)
	toggle:SetFrameLevel(level)
	toggle.text = toggle:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	toggle.text:SetPoint("CENTER")
	toggle:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	toggle:SetScript("OnClick", function()
		Save("noSide", not Saved("noSide") or nil)
		Side()
		if copying then
			Copy()
		end
		-- the text's width changed
		Fill()
	end)
	Tip(toggle, function()
		return Saved("noSide") and T.SIDE_SHOW or T.SIDE_HIDE
	end)

	local search = CreateFrame("EditBox", nil, panel, "SearchBoxTemplate")
	panel.search = search
	search:SetHeight(20)
	search:SetPoint("TOPLEFT", SIDE_W + 18, -34)
	search:SetFrameLevel(level)
	search:SetAutoFocus(false)
	-- its own art out, the look's in
	for _, key in ipairs({ "Left", "Middle", "Right" }) do
		if search[key] then
			search[key]:SetAlpha(0)
		end
	end
	Flat(search)
	-- clear of the border
	if search.searchIcon then
		search.searchIcon:ClearAllPoints()
		search.searchIcon:SetPoint("LEFT", 5, -1)
	end
	search:SetTextInsets(20, 20, 0, 0)
	if search.Instructions then
		search.Instructions:SetPoint("TOPLEFT", 20, 0)
		search.Instructions:SetText(L.FILTER)
	end
	local waiting = false
	search:HookScript("OnTextChanged", function(self)
		local text = self:GetText() or ""
		if not current or (filters[current.key] or "") == text then
			return
		end
		filters[current.key] = text
		-- its pin's too
		local typed, pin = current, PinOf(current)
		if pin then
			pin.filter = text ~= "" and text or nil
			C_Timer.After(0.2, function()
				if (pin.filter or "") == text then
					PinAgain(typed)
				end
			end)
		end
		-- once the typing rests
		if not waiting then
			waiting = true
			C_Timer.After(0.2, function()
				waiting = false
				if panel:IsShown() and current then
					Fill()
				end
			end)
		end
	end)

	local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -16, -7)
	close:SetFrameLevel(level)
	close:SetScript("OnClick", function()
		panel:Hide()
	end)
	local cog = CreateFrame("Button", nil, panel)
	panel.cog = cog
	cog:SetSize(close:GetSize())
	cog:SetPoint("RIGHT", close, "LEFT", -4, 0)
	cog:SetFrameLevel(level)
	if Has(COG:format("")) then
		cog:SetNormalAtlas(COG:format(""))
		cog:SetPushedAtlas(COG:format("pressed-"))
		cog:SetHighlightAtlas(COG:format("hover-"), "BLEND")
	else
		cog:SetNormalTexture("Interface\\Icons\\inv_misc_gear_01")
	end
	cog:SetScript("OnClick", function(self)
		MenuUtil.CreateContextMenu(self, function(_, root)
			root:CreateTitle(T.WINDOW)
			local opacity = root:CreateButton(L.PIN_OPACITY)
			for _, a in ipairs({ -1, 0, 0.25, 0.5, 0.75, 1 }) do
				opacity:CreateRadio(a < 0 and T.DEFAULT or ("%d%%"):format(a * 100), function()
					return (Saved("alpha") or -1) == a
				end, function()
					Save("alpha", a >= 0 and a or nil)
					Opacity()
					return MenuResponse and MenuResponse.Refresh
				end)
			end
			root:CreateCheckbox(L.PIN_LOCK, function()
				return Saved("locked") and true or false
			end, function()
				Save("locked", (not Saved("locked")) or nil)
				panel.grip:SetShown(not Saved("locked"))
				return MenuResponse and MenuResponse.Refresh
			end)
			root:CreateDivider()
			root:CreateButton(L.MENU_SETTINGS, function()
				board.Settings()
				-- over this one, when they meet
				if SetGoEditMenu and SetGoEditMenu:IsShown() then
					SetGoEditMenu:Raise()
				end
			end)
		end)
	end)
	Tip(cog, T.OPTIONS)
	panel.copy = Small(T.COPY, 60, function()
		Copy("pick")
	end)
	panel.copy:SetPoint("TOPRIGHT", -12, -33)
	search:SetPoint("RIGHT", panel.copy, "LEFT", -6, 0)
	Tip(panel.copy, T.COPY, T.COPY_DESC)
	panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	panel.title:SetPoint("TOPLEFT", SIDE_W + 12, -12)
	-- the open one's pin, while the column (with its pins) is hidden
	local pinned = MakePin(panel, 18, function()
		return current
	end)
	pinned:SetPoint("RIGHT", cog, "LEFT", -4, 0)
	pinned:SetFrameLevel(level)
	function panel.PinLook()
		local can = Saved("noSide") and not copying and current ~= nil and current.key ~= "" and CanPin(current)
		pinned:SetShown(can and true or false)
		if can then
			pinned.Look(PinOf(current) ~= nil)
		end
	end
	panel.title:SetJustifyH("LEFT")
	panel.title:SetWordWrap(false)
	panel.who = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	panel.who:SetPoint("LEFT", panel.title, "RIGHT", 8, 0)
	panel.who:SetJustifyH("LEFT")
	panel.who:SetWordWrap(false)
	panel.Title = Title

	-- Copy's own row, in the same place
	panel.back = Small(L.BACK, 66, function()
		Copy()
	end)
	panel.back:SetPoint("RIGHT", close, "LEFT", -4, 0)
	panel.copyText = Small("", 90, function()
		Copy("text")
	end)
	panel.copyText:SetPoint("RIGHT", panel.back, "LEFT", -2, 0)
	panel.none = Small(L.SELECT_NONE, 62, function()
		if #picks > 0 then
			PickRange(1, #picks, false)
		end
		ShowPicks()
	end)
	panel.none:SetPoint("RIGHT", panel.copyText, "LEFT", -2, 0)
	panel.all = Small(L.SELECT_ALL, 52, function()
		if #picks > 0 then
			PickRange(1, #picks, true)
		end
		ShowPicks()
	end)
	panel.all:SetPoint("RIGHT", panel.none, "LEFT", -2, 0)
	panel.hint = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	panel.hint:SetPoint("TOPLEFT", SIDE_W + 12, -13)
	panel.hint:SetPoint("RIGHT", panel.all, "LEFT", -4, 0)
	panel.hint:SetJustifyH("LEFT")
	panel.hint:SetWordWrap(false)

	-- the column
	local side = CreateFrame("Frame", nil, panel)
	panel.side = side
	panel.Side = Side
	side.rows = {}
	side:SetWidth(SIDE_W - 6)
	side:SetPoint("TOPLEFT", 6, -34)
	side:SetPoint("BOTTOM", panel, "BOTTOM", 0, 8)
	side.plus = CreateFrame("Button", nil, side)
	side.plus:SetSize(16, 16)
	side.plus:SetFrameLevel(level + 5)
	side.plus:SetNormalTexture("Interface\\Buttons\\UI-PlusButton-Up")
	side.plus:SetPushedTexture("Interface\\Buttons\\UI-PlusButton-Down")
	side.plus:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight", "ADD")
	side.plus:SetScript("OnClick", function()
		NewTab()
	end)
	Tip(side.plus, T.NEW)
	divider = Divider(side)
	-- while the window is resized: as many rows as fit, nothing past its edge
	side:SetClipsChildren(true)
	side:SetScript("OnSizeChanged", function(_, _, height)
		if side.fit and side:IsVisible() and math.max(1, math.floor(height / ROW_H)) ~= side.fit then
			Side()
		end
	end)
	side:EnableMouseWheel(true)
	side:SetScript("OnMouseWheel", function(_, delta)
		sideFirst = sideFirst - delta
		Side()
	end)

	-- the messages
	view = CreateFrame("ScrollingMessageFrame", nil, panel)
	view:SetPoint("TOPLEFT", SIDE_W + 12, -60)
	view:SetPoint("BOTTOMRIGHT", -12, 10)
	local file, height, flags = ChatFrame1:GetFont()
	if not file then
		file, height, flags = ChatFontNormal:GetFont()
	end
	view:SetFont(file, height, flags or "")
	board.TopFade(view)
	view:SetJustifyH("LEFT")
	view:SetFading(false)
	view:SetMaxLines(MAX)
	view:SetIndentedWordWrap(true)
	board.Alphabets(view)
	view:EnableMouseWheel(true)
	view:SetScript("OnMouseWheel", function(self, delta)
		if IsShiftKeyDown() then
			if delta > 0 then self:ScrollToTop() else self:ScrollToBottom() end
		else
			for _ = 1, 3 do
				if delta > 0 then self:ScrollUp() else self:ScrollDown() end
			end
		end
	end)
	view:SetHyperlinksEnabled(true)
	view:SetScript("OnHyperlinkClick", function(self, link, text, button)
		SetItemRef(link, text, button, self)
	end)
	panel.empty = panel:CreateFontString(nil, "OVERLAY", "GameFontDisable")
	panel.empty:SetPoint("LEFT", view, "LEFT", 20, 0)
	panel.empty:SetPoint("RIGHT", view, "RIGHT", -20, 0)

	-- Copy: the list to choose from
	local list = CreateFrame("Frame", nil, panel, "WowScrollBoxList")
	panel.list = list
	list:SetPoint("TOPLEFT", SIDE_W + 12, -36)
	list:SetPoint("BOTTOMRIGHT", -26, 10)
	local bar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
	panel.bar = bar
	bar:SetPoint("TOPLEFT", list, "TOPRIGHT", 5, 0)
	bar:SetPoint("BOTTOMLEFT", list, "BOTTOMRIGHT", 5, 0)
	local measure = panel:CreateFontString(nil, "BACKGROUND")
	panel.measure = measure
	if measure.SetNonSpaceWrap then
		measure:SetNonSpaceWrap(true)
	end
	measure:SetFont(view:GetFont())
	measure:SetJustifyH("LEFT")
	measure:SetAlpha(0)
	measure:SetPoint("TOPLEFT", UIParent, "BOTTOMRIGHT", 100, -100)
	local lines = CreateScrollBoxListLinearView()
	lines:SetElementExtentCalculator(function(_, pick)
		local width = math.max(100, list:GetWidth() - 32)
		if pick.width ~= width then
			measure:SetWidth(width)
			Write(measure, pick.text)
			pick.width, pick.height = width, math.max(22, math.ceil(measure:GetStringHeight()) + 6)
		end
		return pick.height
	end)
	lines:SetElementInitializer("Button", InitRow)
	ScrollUtil.InitScrollBoxListWithScrollBar(list, bar, lines)

	-- the messages, as rows
	local msgs = CreateFrame("Frame", nil, panel, "WowScrollBoxList")
	panel.msgs = msgs
	local room = CreateFrame("Frame", nil, panel)
	panel.room = room
	room:SetPoint("TOPLEFT", SIDE_W + 12, -60)
	room:SetPoint("BOTTOMRIGHT", -26, 10)
	msgs:SetPoint("BOTTOMLEFT", room)
	msgs:SetPoint("BOTTOMRIGHT", room)
	msgs:SetHeight(1)
	local msgBar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
	panel.msgBar = msgBar
	msgBar:SetPoint("TOPLEFT", room, "TOPRIGHT", 5, 0)
	msgBar:SetPoint("BOTTOMLEFT", room, "BOTTOMRIGHT", 5, 0)
	local rows = CreateScrollBoxListLinearView()
	rows:SetElementExtentCalculator(MessageHeight)
	rows:SetElementInitializer("Button", InitMessage)
	ScrollUtil.InitScrollBoxListWithScrollBar(msgs, msgBar, rows)
	-- while the window is resized
	room:SetScript("OnSizeChanged", function()
		if panel:IsShown() then
			Settle()
		end
	end)

	-- and the text
	local scroll = CreateFrame("ScrollFrame", nil, panel)
	panel.scroll = scroll
	scroll:SetPoint("TOPLEFT", SIDE_W + 12, -36)
	scroll:SetPoint("BOTTOMRIGHT", -12, 10)
	scroll:EnableMouseWheel(true)
	scroll:SetScript("OnMouseWheel", function(self, delta)
		self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScroll() - delta * 40, self:GetVerticalScrollRange())))
	end)
	local box = CreateFrame("EditBox", nil, scroll)
	panel.box = box
	box:SetMultiLine(true)
	box:SetAutoFocus(false)
	box:SetFont(view:GetFont())
	box:SetWidth(300)
	scroll:SetScrollChild(box)
	box:SetScript("OnTextChanged", function(self, user)
		if user then
			self:SetText(panel.plain or "")
			self:HighlightText()
		end
	end)
	box:SetScript("OnEscapePressed", function()
		Copy()
	end)

	local grip = CreateFrame("Button", nil, panel)
	panel.grip = grip
	grip:SetShown(not Saved("locked"))
	grip:SetSize(16, 16)
	grip:SetFrameLevel(level + 5)
	grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
	grip:SetScript("OnMouseDown", function()
		panel:StartSizing(panel.far)
	end)
	grip:SetScript("OnMouseUp", function()
		panel:StopMovingOrSizing()
		panel:SetUserPlaced(false)
		Save("width", panel:GetWidth())
		Save("height", panel:GetHeight())
		Place()
		Side()
		if copying then
			Copy()
		end
		Fill()
	end)

	panel.dress.Update()
	panel:SetScript("OnShow", function()
		Quiet(true)
	end)
	-- a whisper's own window, opened meanwhile
	if FCF_OpenTemporaryWindow then
		hooksecurefunc("FCF_OpenTemporaryWindow", function()
			if panel:IsShown() then
				Quiet(true)
			end
		end)
	end
	-- one of the game's windows on the left, or over the whole screen, opens:
	-- this one closes. Not for loot, it comes by itself. The bags and the
	-- windows in the middle are none of these.
	local AREAS = { left = true, doublewide = true, centerOrLeft = true, full = true }
	local function OnLeft(frame)
		local name = frame.GetName and frame:GetName()
		local info = name and UIPanelWindows and UIPanelWindows[name]
		local area = frame.GetAttribute and frame:GetAttribute("UIPanelLayout-area") or info and info.area
		return frame == WorldMapFrame or area and AREAS[area] or false
	end
	if ShowUIPanel then
		hooksecurefunc("ShowUIPanel", function(frame)
			if panel:IsShown() and frame and frame ~= LootFrame and frame.IsShown and frame:IsShown() and OnLeft(frame) then
				panel:Hide()
			end
		end)
	end
	panel:SetScript("OnHide", function()
		Quiet(false)
		Remember()
		Reopen()
		-- the box closes with it, unless something is written in it
		local typing = was and was.box
		if typing and typing:HasFocus() and typing:GetText() == "" then
			typing:ClearFocus()
		end
		GiveBox()
		if smallLate then
			smallLate = false
			if smallTab and GROUPS[ChosenText({ window = smallTab:GetName() }) or ""] then
				WriteInTab(smallTab, true)
			end
		end
		search:ClearFocus()
		if copying then
			Copy()
		end
	end)
	Copy()
	panel:HookScript("OnSizeChanged", function()
		panel.Title()
	end)
	-- friends coming and going, and where they are
	local asked = false
	panel:SetScript("OnEvent", function()
		if asked or not panel:IsShown() then
			return
		end
		asked = true
		C_Timer.After(0.5, function()
			asked = false
			if panel:IsShown() and current then
				if board.Names() and current.conv then
					Select(current) -- their name and address may be new
				else
					Side()
				end
			end
		end)
	end)
	for _, event in ipairs({ "FRIENDLIST_UPDATE", "BN_FRIEND_INFO_CHANGED", "BN_FRIEND_ACCOUNT_ONLINE",
		"BN_FRIEND_ACCOUNT_OFFLINE", "BN_CONNECTED", "BN_DISCONNECTED", "GUILD_ROSTER_UPDATE", "GROUP_ROSTER_UPDATE" }) do
		pcall(panel.RegisterEvent, panel, event)
	end
end

local function Toggle()
	if not board.On() then
		return
	end
	if not panel then
		current = { key = "" }
		Build()
		current = nil
	end
	if panel:IsShown() then
		panel:Hide()
		return
	end
	board.Names()
	-- the last one open, this session or the one before
	local before = current or SetGoSpeakCharDB and SetGoSpeakCharDB.lastTab
	current = nil
	MakeTabs()
	if #tabs == 0 then
		return
	end
	Place()
	TakeBox()
	panel:Show()
	AskWho()
	-- where it was, else the first tab
	local open = tabs[1]
	for _, t in ipairs(tabs) do
		if before and t.key == before.key then
			open = t
		end
	end
	if before and before.conv then
		local c = board.Conv(before.conv)
		open = c and not c.closed and before or open
	end
	Select(open)
	Type()
end

function OpenAt(pin)
	if not (panel and panel:IsShown()) then
		Toggle()
	end
	if not (pin and panel and panel:IsShown()) then
		return
	end
	if pin.with then
		Select({ key = "P:" .. pin.with, conv = pin.with })
		return
	end
	for _, t in ipairs(tabs) do
		if t.index and t.tab.id == pin.id then
			Select(t)
			return
		end
	end
end

-- the pins, once the chat windows and the history are in
local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(self, event)
	self:UnregisterEvent(event)
	if board.On() then
		OldPins()
		ShowPins()
	end
end)

local started = false

-- Speak.lua: the expanded chat switched on (at the login, or in Speak!'s
-- settings) and off
ns.expand = { Toggle = Toggle }

function ns.expand.Start()
	C_Timer.After(2, function()
		if not board.On() then
			return
		end
		if not OldPins() then
			events:RegisterEvent("PLAYER_REGEN_ENABLED")
		end
		ShowPins()
	end)
	if started then
		return
	end
	started = true
	board.Watch(Heard)
	-- a moment later: the name is shown after the cursor is in
	for _, name in ipairs(CHAT_FRAMES or { "ChatFrame1" }) do
		local box = _G[name .. "EditBox"]
		if box then
			box:HookScript("OnEditFocusLost", Left)
			box:HookScript("OnEditFocusGained", function(self)
				C_Timer.After(0, function()
					Namer(self)
				end)
			end)
		end
	end
	-- the small chat's tabs, each with its place to write
	if Menu and Menu.ModifyMenu then
		Menu.ModifyMenu("MENU_FCF_TAB", TabWriteMenu)
	end
	if FCFDock_SelectWindow then
		hooksecurefunc("FCFDock_SelectWindow", function(dock, f)
			if dock == GENERAL_CHAT_DOCK then
				WriteInTab(f)
			end
		end)
	end
	for _, name in ipairs(CHAT_FRAMES or {}) do
		local tab = _G[name .. "Tab"]
		if tab then
			tab:HookScript("OnClick", function(_, button)
				if button == "LeftButton" then
					WriteInTab(_G[name], true)
				end
			end)
		end
	end
	local group = CreateFrame("Frame")
	group:RegisterEvent("GROUP_ROSTER_UPDATE")
	group:SetScript("OnEvent", function()
		C_Timer.After(0.5, GroupChanged)
	end)
	-- the one open at the login; the channels are joined a while after it
	for _, wait in ipairs({ 3, 10 }) do
		C_Timer.After(wait, function()
			local f = DockedTab()
			if f and not next(boxBefore) then
				WriteInTab(f, true)
			end
		end)
	end
	-- the chat's tabs keep their history between sessions too
	board.MoreTabs(function()
		local list = {}
		for _, t in ipairs(Tabs()) do
			if t.window and t.tab then
				list[#list + 1] = t.tab
			end
		end
		return list
	end)
end
