local ADDON, ns = ...
local D = ns.D
SetGoBlessNS = ns -- for SetGo_Dev

local L = {
	TITLE = "BlessYou!",
	SEC_WHAT = "What to remind",
	SELF = "Your own buffs",
	SELF_DESC = "Buffs you keep on yourself, and your group buffs while you're missing them.",
	GROUP = "Your group",
	GROUP_DESC = "Your buffs on your party or raid. The group version (Gift of the Wild, Prayer of Fortitude and the like) is used when 3 or more in one party need it and you have the reagent; a greater blessing when 2 or more of one class need the same blessing and you have a Symbol of Kings.",
	RETURN = "Buff back",
	RETURN_DESC = "Someone outside your group who gives you a buff of 5 minutes or more is offered one of yours for the next 10 minutes.",
	SEC_BUFFS = "Reminders",
	REMIND_DESC = "Reminded when less than this is left.",
	MINUTES = "%d min",
	BUFF_DESC = "When the button reminds you of it: never, only while you're in a group, or always. The macro casts it either way.",
	MODE_NEVER = "Never",
	MODE_GROUP = "In a group",
	MODE_ALWAYS = "Always",
	BUFFS = "Buffs",
	BUFFS_DESC = "All your class's buffs: %s.",
	STONE = "Weapon stones and oils",
	FLASK = "Flasks",
	MAIN_HAND = "Main hand",
	OFF_HAND = "Off hand",
	BLESSINGS = "Blessings",
	AURA = "Aura",
	AURA_DESC = "The aura put up when none is on.",
	TRACKING = "Tracking",
	TRACKING_DESC = "Reminds you while no tracking skill (Find Minerals, Find Herbs and the like) is on, with the last one you used. The macro only casts it when it is reminded here.",
	TANK_DESC = "%s: only while your role in the group is tank, in the macro too.",
	SEC_BLESS = "Blessing priority: %s",
	BLESS_DESC = "Left to right: the first goes first. When it's already on someone (from another paladin) or you don't know it yet, the second goes, then the third. Blank: nothing.",
	MELEE = "Melee",
	CASTER = "Casters",
	HYBRID = "Hybrids",
	EDIT_BUTTON = "BlessYou!",
	EDIT_MINI = "BlessYou! Minimized Reminders",
	MACRO_DRAG = "Drag to an action bar: a macro that casts the next buff you're missing, even one the button isn't reminding you of (not stones, oils or flasks). It picks when you press it. With the mouse over a player, it casts the buff that player is missing.",
	MACRO_FULL = "No free slot for an account macro. Delete one in /macro and try again.",
	SEC_CLASSES = "Classes to buff",
	CLASS_TIP = "Click: buff this class or not",
	SCOPE = "Show reminders for",
	SCOPE_DESC = "Whose missing buffs the button offers you. The macro buffs anyone.",
	SCOPE_SELF = "Just me",
	SCOPE_GROUP = "Me and my group",
	SCOPE_ALL = "Everyone I can buff",
	CLASS_BUFF = "Buff",
	MANAGER_DESC = "Opens BlessYou!'s settings in SetGo!.",
	GRID_SKIP = "No buff",
	GRID_PRIO = "Blessing priority",
	GRID_PRIO_TIP = "Click: pick the blessing for this place. Left to right: the first goes first; when it's already on someone (from another paladin) or you don't know it yet, the next one goes.",
	EMPTY = "Nothing",
	SETTINGS = "Settings",
	MENU_DEFAULT = "Default",
	MENU_SKIP = "Don't buff",
	SEC_THANKS = "Thanks",
	THANKS = "Say /thanks",
	THANKS_DESC = "Does /thank at whoever gives you a buff of 5 minutes or more: once every 5 minutes per person, only out of combat, and not for buffs you already had when you logged in, reloaded or changed zone.",
	THANKS_OFF = "Never",
	THANKS_OUT = "Outside your group",
	THANKS_ALL = "Everyone",
	ON_YOU = "On you",
	ON = "On %s",
	ON_PARTY = "On %s's party",
	ON_CLASS = "On every %s",
	BACK = "A buff back for %s",
	NOTE_ACTIVE = "%s already active",
	ERR_NOTHING = "BlessYou!: nothing to buff or refresh.",
	ERR_DEAD = "BlessYou!: the target is dead.",
	ERR_RANGE = "Out of range.",
	MINI_TITLE = "BlessYou! Minimized Reminders",
	MINI_HINT = "Click: show the first one again.",
	NOTE_UNKNOWN = "%s not learned yet",
	TIP_CLICKS = "Left click: cast   Right click: dismiss",
	OFF_IN_SETGO = "BlessYou! is switched off. Switch it on in SetGo!'s Modules window or in the game's Options, AddOns, SetGo!.",
	DEBUG_ON = "BlessYou! debug on: who buffs you, and why the button goes away, show here.",
	DEBUG_OFF = "BlessYou! debug off.",
	DEBUG_BUFFED = "%s buffed you with %s (%s, %d min, unit %s)",
	DEBUG_HIDE = "Button hidden (%s): it showed %s, %s",
	DEBUG_THANK = "Thanks: %s",
	THANK_EMOTE = "thanks %s.",
}
if GetLocale() == "ptBR" then
	L.SEC_WHAT = "O que lembrar"
	L.SELF = "Os teus buffs"
	L.SELF_DESC = "Os buffs que manténs em ti, e os teus buffs de grupo enquanto te faltam."
	L.GROUP = "O teu grupo"
	L.GROUP_DESC = "Os teus buffs na party ou na raid. A versão de grupo (Gift of the Wild, Prayer of Fortitude e afins) é usada quando 3 ou mais da mesma party precisam e tens o reagente; uma greater blessing quando 2 ou mais da mesma classe precisam da mesma blessing e tens um Symbol of Kings."
	L.RETURN = "Buff de volta"
	L.RETURN_DESC = "Quem estiver fora do teu grupo e te der um buff de 5 minutos ou mais recebe a oferta de um dos teus durante os 10 minutos seguintes."
	L.SEC_BUFFS = "Lembretes"
	L.REMIND_DESC = "Lembrado quando falta menos do que isto."
	L.BUFF_DESC = "Quando o botão o lembra: nunca, só quando estás num grupo, ou sempre. A macro lança-o na mesma."
	L.MODE_NEVER = "Nunca"
	L.MODE_GROUP = "Em grupo"
	L.MODE_ALWAYS = "Sempre"
	L.BUFFS_DESC = "Todos os buffs da tua classe: %s."
	L.STONE = "Pedras e óleos de arma"
	L.FLASK = "Flasks"
	L.MAIN_HAND = "Mão principal"
	L.OFF_HAND = "Mão secundária"
	L.BLESSINGS = "Blessings"
	L.AURA = "Aura"
	L.AURA_DESC = "A aura que é posta quando não há nenhuma ligada."
	L.TRACKING = "Tracking"
	L.TRACKING_DESC = "Lembra-te quando não tens nenhuma habilidade de tracking ligada (Find Minerals, Find Herbs e afins), com a última que usaste. A macro só a lança quando é lembrada aqui."
	L.TANK_DESC = "%s: só quando a tua função no grupo é tank, também na macro."
	L.SEC_BLESS = "Prioridade das blessings: %s"
	L.BLESS_DESC = "Da esquerda para a direita: a primeira vai primeiro. Se já estiver na pessoa (de outro paladin) ou ainda não a souberes, vai a segunda, e depois a terceira. Em branco: nada."
	L.MELEE = "Melee"
	L.CASTER = "Casters"
	L.HYBRID = "Híbridos"
	L.EDIT_MINI = "BlessYou! Lembretes Minimizados"
	L.MACRO_DRAG = "Arrasta para uma barra: uma macro que lança o próximo buff em falta, mesmo um que o botão não esteja a lembrar (sem pedras, óleos nem flasks). Escolhe quando a carregas. Com o rato em cima de um jogador, lança o buff que falta a esse jogador."
	L.MACRO_FULL = "Não há espaço para mais macros de conta. Apaga uma em /macro e tenta outra vez."
	L.SEC_CLASSES = "Classes a quem dar buffs"
	L.CLASS_TIP = "Clique: dar ou não buffs a esta classe"
	L.SCOPE = "Mostrar lembretes para"
	L.SCOPE_DESC = "De quem são os buffs em falta que o botão te oferece. A macro dá buffs a qualquer um."
	L.SCOPE_SELF = "Só para mim"
	L.SCOPE_GROUP = "Para mim e o meu grupo"
	L.SCOPE_ALL = "Todos os que posso buffar"
	L.CLASS_BUFF = "Dar buff"
	L.MANAGER_DESC = "Abre as definições do BlessYou! no SetGo!."
	L.GRID_SKIP = "Sem buff"
	L.GRID_PRIO = "Prioridade das blessings"
	L.GRID_PRIO_TIP = "Clique: escolhe a blessing deste lugar. Da esquerda para a direita: a primeira vai primeiro; se já estiver na pessoa (de outro paladin) ou ainda não a souberes, vai a seguinte."
	L.EMPTY = "Nada"
	L.SETTINGS = "Definições"
	L.MENU_DEFAULT = "Por defeito"
	L.MENU_SKIP = "Não dar buffs"
	L.SEC_THANKS = "Agradecer"
	L.THANKS = "Dizer /thanks"
	L.THANKS_DESC = "Faz /thank a quem te der um buff de 5 minutos ou mais: uma vez a cada 5 minutos por pessoa, só fora de combate, e não pelos buffs que já tinhas ao entrar, fazer reload ou mudar de zona."
	L.THANKS_OFF = "Nunca"
	L.THANKS_OUT = "Fora do teu grupo"
	L.THANKS_ALL = "Toda a gente"
	L.ON_YOU = "Em ti"
	L.ON = "Em %s"
	L.ON_PARTY = "Na party de %s"
	L.ON_CLASS = "Em todos: %s"
	L.BACK = "De volta para %s"
	L.NOTE_ACTIVE = "%s já está activa"
	L.ERR_NOTHING = "BlessYou!: nada para lançar nem refrescar."
	L.ERR_DEAD = "BlessYou!: o alvo está morto."
	L.ERR_RANGE = "Fora de alcance."
	L.MINI_TITLE = "BlessYou! Lembretes Minimizados"
	L.MINI_HINT = "Clique: volta a mostrar o primeiro."
	L.NOTE_UNKNOWN = "%s ainda não aprendida"
	L.TIP_CLICKS = "Clique esquerdo: lançar   Clique direito: dispensar"
	L.OFF_IN_SETGO = "O BlessYou! está desligado. Liga-o na janela Módulos do SetGo! ou nas Opções do jogo, AddOns, SetGo!."
	L.DEBUG_ON = "Debug do BlessYou! ligado: quem te dá buffs, e porque é que o botão desaparece, aparecem aqui."
	L.DEBUG_OFF = "Debug do BlessYou! desligado."
	L.DEBUG_BUFFED = "%s deu-te %s (%s, %d min, unidade %s)"
	L.DEBUG_HIDE = "Botão escondido (%s): mostrava %s, %s"
	L.DEBUG_THANK = "Agradecer: %s"
	L.THANK_EMOTE = "agradece a %s."
end

local db -- SetGoBlessDB (account)

--------------------------------------------------------------------------------
-- BlessYou!: one secure button with the next buff to cast. Out of combat
-- it looks at you, your group and whoever buffed you lately, and sets the
-- button to cast the first thing missing; in combat it hides (its
-- attributes can't change then).
-- Right click dismisses what it shows, per buff and per person. The list
-- lives in memory only, so a reload clears it; entering an instance clears
-- it too, and so does that buff being seen fresh on that person (it comes
-- back when it wears off). A cast refused because something stronger is
-- already there (camp benefits) dismisses it by itself.
-- Who buffed you comes from the combat log when Forever lets addons read
-- it, else from the aura's caster (only known while a unit token points at
-- them: target, mouseover, nameplate, group). Someone outside the group is
-- buffed back with a macro (/targetexact), since there is no unit for them.
--------------------------------------------------------------------------------

local KEY = "bless"
local function CoreKnows()
	for _, m in ipairs(SetGo.KNOWN_MODULES or {}) do
		if m.key == KEY then
			return true
		end
	end
	return false
end
-- until SetGo! lists the module, it's on
local ON = SetGo.ModuleOn(KEY) or not CoreKnows()

local SECRET = type(issecretvalue) == "function" and issecretvalue or nil
local SECRET_TABLE = type(issecrettable) == "function" and issecrettable or nil
local CAN_ACCESS = type(canaccesstable) == "function" and canaccesstable or nil
local function Clean(v)
	if v == nil or (SECRET and SECRET(v)) then
		return nil
	end
	if type(v) == "table" and ((SECRET_TABLE and SECRET_TABLE(v)) or (CAN_ACCESS and not CAN_ACCESS(v))) then
		return nil
	end
	return v
end

-- known spells and bag counts only change when you learn, level or move
-- items, so they're kept until then (SPELLS_CHANGED, BAG_UPDATE_DELAYED)
local knownCache, itemCache = {}, {}

local function Known(id)
	local k = knownCache[id]
	if k ~= nil then
		return k
	end
	k = false
	if C_SpellBook and C_SpellBook.IsSpellKnown then
		local ok, known = pcall(C_SpellBook.IsSpellKnown, id)
		k = ok and known and true or false
	end
	if not k and IsPlayerSpell then
		k = IsPlayerSpell(id) and true or false
	end
	knownCache[id] = k
	return k
end

local function ItemCount(id)
	if not id then
		return 1
	end
	local n = itemCache[id]
	if n then
		return n
	end
	local f = (C_Item and C_Item.GetItemCount) or GetItemCount
	n = tonumber(f and f(id)) or 0
	itemCache[id] = n
	return n
end

-- the next moment something is worth a look again (a buff reaching its
-- reminder, someone coming back in range); worked out by each look
local wake = 0
local function Soon(t)
	if t < wake then
		wake = t
	end
end

local function SpellName(id)
	if C_Spell and C_Spell.GetSpellName then
		return C_Spell.GetSpellName(id)
	end
	return GetSpellInfo and (GetSpellInfo(id))
end

local function SpellIcon(id)
	if C_Spell and C_Spell.GetSpellTexture then
		return C_Spell.GetSpellTexture(id)
	end
	return 134400
end

-- "Blessing of Kings" as "BoK": each word's first letter, small words
-- (of, the; de, da, dos...) in lower case. UTF-8 safe.
local SMALL_WORDS = { of = true, the = true, de = true, da = true, ["do"] = true, das = true, dos = true, e = true }
local function Short(name)
	if type(name) ~= "string" then
		return name
	end
	local out = {}
	for word in name:gmatch("%S+") do
		local first = word:match("^[\1-\127\192-\255][\128-\191]*")
		if first then
			out[#out + 1] = SMALL_WORDS[word:lower()] and first:lower() or first:upper()
		end
	end
	return #out > 0 and table.concat(out) or name
end

-- "Name(Rank 3)", for macros
local function SpellWithRank(id)
	local name = SpellName(id)
	local sub = C_Spell and C_Spell.GetSpellSubtext and C_Spell.GetSpellSubtext(id)
	if name and type(sub) == "string" and sub ~= "" then
		return name .. "(" .. sub .. ")"
	end
	return name
end

-- the best known rank for a target of this level (no level: the best)
local function BestRank(list, level)
	if not list then
		return nil
	end
	level = tonumber(level) or 0
	for i = #list, 1, -1 do
		local r = list[i]
		if Known(r[1]) and (level <= 0 or r[2] - 10 <= level) then
			return r
		end
	end
end

--------------------------------------------------------------------------------
-- Auras
--------------------------------------------------------------------------------

-- [spellId] = { exp, dur, mine }. When the game hides them (secret, as in
-- some instances and right around combat) the list is marked secret:
-- nothing is suggested for that unit, and it's read again in a moment
local function Auras(unit)
	local out = {}
	if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then
		return out
	end
	for i = 1, 80 do
		local ok, a = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, "HELPFUL")
		if not ok or (a ~= nil and Clean(a) == nil) then
			out.__secret = true
			return out
		end
		if not a then
			break
		end
		local id = Clean(a.spellId)
		if id then
			local src = Clean(a.sourceUnit)
			out[id] = {
				exp = tonumber(Clean(a.expirationTime)) or 0,
				dur = tonumber(Clean(a.duration)) or 0,
				mine = src and Clean(UnitIsUnit(src, "player")) and true or false,
			}
		end
	end
	return out
end

-- each group member's buffs, read once and kept until UNIT_AURA says they
-- changed (by guid, so the roster can reshuffle)
local auraCache = {}
local function CachedAuras(unit, guid)
	if not guid then
		return Auras(unit)
	end
	local a = auraCache[guid]
	if not a then
		a = Auras(unit)
		if a.__secret then
			-- not kept: read again soon
			Soon(GetTime() + 5)
		else
			auraCache[guid] = a
		end
	end
	return a
end

-- the longest of these ids on the unit: seconds left (huge: no end), aura
local function Has(auras, ids)
	local best, bestAura
	local now = GetTime()
	for id in pairs(ids) do
		local a = auras[id]
		if a then
			local left = a.exp > 0 and (a.exp - now) or math.huge
			if not best or left > best then
				best, bestAura = left, a
			end
		end
	end
	return best, bestAura
end

-- The page has one row for all the class's buffs (key BUFFS); only these
-- have a row of their own
local OWN_ROW = { STONE = true, FLASK = true, TRACKING = true }

-- when to remind, in seconds left: the page's slider, else 10% of the buff.
-- The slider is shared by long and short buffs: never more than half of one
local function Remind(key, duration)
	local own = OWN_ROW[key]
	local m = key and db.remind and tonumber(db.remind[own and key or "BUFFS"])
	if m then
		duration = tonumber(duration) or 0
		return (own or duration <= 0) and m * 60 or math.min(m * 60, duration * 0.5)
	end
	return D.Threshold(duration)
end

-- missing, or about to run out
local function Needs(auras, ids, key)
	if auras.__secret then
		return false
	end
	local left, a = Has(auras, ids)
	if not left then
		return true
	end
	local remind = Remind(key, a.dur)
	if left < remind then
		return true
	end
	if left ~= math.huge then
		Soon(GetTime() + left - remind)
	end
	return false
end

--------------------------------------------------------------------------------
-- Who's around
--------------------------------------------------------------------------------

local function Roster()
	local list = {}
	local seen = {}
	local function Add(unit, sub)
		if not UnitExists(unit) then
			return
		end
		local guid = Clean(UnitGUID(unit))
		if not guid or seen[guid] then
			return
		end
		seen[guid] = true
		local _, class = UnitClass(unit)
		list[#list + 1] = {
			unit = unit, guid = guid, name = Clean(UnitName(unit)), class = Clean(class),
			level = tonumber(Clean(UnitLevel(unit))) or 0, sub = sub or 1,
			isPlayer = UnitIsUnit(unit, "player") and true or false,
		}
	end
	Add("player", 1)
	if IsInRaid() then
		for i = 1, GetNumGroupMembers() do
			local _, _, sub = GetRaidRosterInfo(i)
			local unit = "raid" .. i
			if UnitIsUnit(unit, "player") then
				list[1].sub = sub or 1
			else
				Add(unit, sub)
			end
		end
	elseif IsInGroup() then
		for i = 1, 4 do
			Add("party" .. i, 1)
		end
	end
	return list
end

local function InGroup(guid)
	if IsGUIDInGroup then
		local ok, r = pcall(IsGUIDInGroup, guid)
		if ok then
			return Clean(r) and true or false
		end
	end
	for _, m in ipairs(Roster()) do
		if m.guid == guid then
			return true
		end
	end
	return false
end

local function Reachable(unit, spellId)
	if not UnitIsConnected(unit) or UnitIsDeadOrGhost(unit) or not UnitCanAssist("player", unit) then
		return false
	end
	if not UnitIsVisible(unit) then
		Soon(GetTime() + 5)
		return false
	end
	if UnitIsUnit(unit, "player") then
		return true
	end
	if C_Spell and C_Spell.IsSpellInRange then
		local r = Clean(C_Spell.IsSpellInRange(spellId, unit))
		if r == false or r == 0 then
			-- range has no event: look again in a moment
			Soon(GetTime() + 2)
			return false
		end
	end
	return true
end

--------------------------------------------------------------------------------
-- What to cast
--------------------------------------------------------------------------------

local dismissed = {} -- ["guid:BUFF"] = true, memory only
local strangers = {} -- [guid] = { t, name, full, class }, who buffed you from outside the group
local thanked = {} -- [guid] = time

local function DKey(guid, key)
	return guid .. ":" .. key
end

local function MyBuffs()
	local _, class = UnitClass("player")
	return D.BUFFS[class] or {}
end

-- "NEVER", "GROUP" or "ALWAYS" as kept (the old on/off ticks carry over)
local function SavedMode(key)
	local m = db.mode and db.mode[key]
	if m == nil and db.buffs and db.buffs[key] ~= nil then
		m = db.buffs[key] and "ALWAYS" or "NEVER"
	end
	return m
end

-- the class's buffs: one choice for all. Not made yet: what each had, when
-- it was the same for all of them
local function BuffsMode()
	local m = db.mode and db.mode.BUFFS
	if m then
		return m
	end
	for _, buff in ipairs(MyBuffs()) do
		if not buff.off then
			local one = SavedMode(buff.key) or "ALWAYS"
			if m and one ~= m then
				return "ALWAYS"
			end
			m = one
		end
	end
	return m or "ALWAYS"
end

local function Mode(buff)
	if OWN_ROW[buff.key] then
		return SavedMode(buff.key) or buff.default or (buff.off and "NEVER" or "ALWAYS")
	end
	local m = BuffsMode()
	-- a situational one (Shadow Protection): the macro's only, unless it had
	-- been switched on
	if buff.off and m ~= "NEVER" then
		return SavedMode(buff.key) or "NEVER"
	end
	return m
end

-- a tank's buff (Righteous Fury): only with that role in the group. The game
-- doesn't know which talents are a tank's, the player says it with the role
local function Fits(buff)
	if not buff.tank then
		return true
	end
	return UnitGroupRolesAssigned ~= nil and Clean(UnitGroupRolesAssigned("player")) == "TANK"
end

local function BuffOn(buff)
	if not Fits(buff) then
		return false
	end
	local m = Mode(buff)
	return m == "ALWAYS" or (m == "GROUP" and IsInGroup())
end

-- The macro's own pass (Candidates(true)): every buff of yours, whatever
-- its reminder mode (that only says when the button shows it), and nothing
-- dismissed (dismissing is done on the button, for the button). The time
-- left and "Show reminders for" still count.
local macroPass = false
local function On(buff)
	return (macroPass and Fits(buff)) or BuffOn(buff)
end
local function Dismissed(k)
	return not macroPass and dismissed[k]
end

local overrides = {} -- [guid] = blessing key or "SKIP", for this party only

-- the kind of class's three choices, "NONE" for an empty one
-- a class's three choices, "NONE" for an empty one. Set per class in the
-- menu's defaults; until then its kind of class's (melee, caster, hybrid)
local function ClassChoices(class)
	local saved = db.classPrio and db.classPrio[class]
	local group = D.BLESS_GROUP[class] or "HYBRID"
	local old = db.blessPrio and db.blessPrio[group]
	local default = D.BLESS_DEFAULT[group]
	local list = {}
	for i = 1, 3 do
		list[i] = saved and saved[i] or old and old[i] or default[i]
	end
	return list
end

-- the blessings for this player, first to last
local function BlessingOrder(class, guid)
	local list, seen = {}, {}
	local function Add(k)
		if k and D.BLESSINGS[k] and not seen[k] then
			seen[k] = true
			list[#list + 1] = k
		end
	end
	Add(guid and overrides[guid])
	for _, k in ipairs(ClassChoices(class)) do
		Add(k)
	end
	return list
end

-- the blessing this unit should get from you, or nil (yours is on and
-- fresh, or every one is taken)
local function BlessingFor(auras, class, level, guid)
	if auras and auras.__secret then
		return nil
	end
	local now = GetTime()
	for key, b in pairs(D.BLESSINGS) do
		for id in pairs(D.AllIds(b)) do
			local a = auras and auras[id]
			if a and a.mine then
				local left = a.exp > 0 and (a.exp - now) or math.huge
				local remind = Remind("BLESSING", a.dur)
				if left < remind then
					return key
				end
				if left ~= math.huge then
					Soon(now + left - remind)
				end
				return nil
			end
		end
	end
	-- the first one free; when it isn't the first choice, why
	local order = BlessingOrder(class, guid)
	for i, key in ipairs(order) do
		local b = D.BLESSINGS[key]
		if b and BestRank(b.ranks, level) and not (auras and Has(auras, D.AllIds(b))) then
			local note
			if i > 1 then
				local first = D.BLESSINGS[order[1]]
				local name = Short(SpellName(first.ranks[1][1])) or order[1]
				if auras and Has(auras, D.AllIds(first)) then
					note = L.NOTE_ACTIVE:format(name)
				elseif not BestRank(first.ranks, level) then
					note = L.NOTE_UNKNOWN:format(name)
				end
			end
			return key, note
		end
	end
end

local function Allowed(m)
	-- "Show reminders for" is the button's: the macro buffs anyone
	if not m.isPlayer and db.scope == "SELF" and not macroPass then
		return false
	end
	if overrides[m.guid] == "SKIP" or (m.class and db.classSkip and db.classSkip[m.class]) then
		return false
	end
	if m.isPlayer then
		return db.self ~= false
	end
	return db.group ~= false
end

-- order: 1 you, 2 your group, 3 a buff back
local function Push(out, order, c)
	c.order = order
	c.n = #out + 1
	out[#out + 1] = c
end

-- one cast for many (group version, greater blessing) or one each
local function Cast(out, list, single, multi, min, key, note)
	if multi and #list >= min and ItemCount(multi[3]) > 0 then
		local keys, order = {}, 2
		for _, m in ipairs(list) do
			keys[#keys + 1] = DKey(m.guid, key)
			if m.isPlayer then
				order = 1
			end
		end
		for _, m in ipairs(list) do
			if Reachable(m.unit, multi[1]) then
				Push(out, order, { unit = m.unit, name = m.name, spell = multi[1], keys = keys, multi = true, isPlayer = m.isPlayer,
					greater = key == "BLESSING", class = m.class, note = note })
				return
			end
		end
	end
	for _, m in ipairs(list) do
		local r = BestRank(single, m.level)
		if r and Reachable(m.unit, r[1]) then
			Push(out, m.isPlayer and 1 or 2, { unit = m.unit, name = m.name, spell = r[1], keys = { DKey(m.guid, key) }, isPlayer = m.isPlayer, note = note })
		end
	end
end

local function GroupBuff(out, roster, buff)
	local ids = D.AllIds(buff)
	local need = {}
	for _, m in ipairs(roster) do
		local k = DKey(m.guid, buff.key)
		if m.auras.__secret then
			-- hidden for now: left alone
			k = nil
		elseif not Needs(m.auras, ids, buff.key) then
			dismissed[k] = nil
		elseif not Dismissed(k) and Allowed(m) and not (buff.skip and m.class and buff.skip[m.class]) then
			need[m.sub] = need[m.sub] or {}
			table.insert(need[m.sub], m)
		end
	end
	local group = BestRank(buff.group)
	for _, list in pairs(need) do
		Cast(out, list, buff.ranks, group, D.GROUP_MIN, buff.key)
	end
end

local function Blessings(out, roster)
	local byClass = {}
	for _, m in ipairs(roster) do
		local k = DKey(m.guid, "BLESSING")
		if m.class and Allowed(m) and not m.auras.__secret then
			local key, note = BlessingFor(m.auras, m.class, m.level, m.guid)
			if not key then
				dismissed[k] = nil
			elseif not Dismissed(k) then
				local id = m.class .. ":" .. key
				byClass[id] = byClass[id] or { key = key, list = {}, note = note }
				table.insert(byClass[id].list, m)
			end
		end
	end
	for _, e in pairs(byClass) do
		local b = D.BLESSINGS[e.key]
		Cast(out, e.list, b.ranks, BestRank(b.greater), D.GREATER_MIN, "BLESSING", e.note)
	end
end

-- your target, when it's a player outside your group: the buff the addon
-- picks for them (their class's blessing, or your buff they're missing).
-- Targeting someone says you mean to buff them, so it goes first
-- (anyone: group members too, for the mouseover)
local function TargetBuff(buffs, u, anyone)
	u = u or "target"
	-- "Just me": nobody else; "Me and my group": only group members. The
	-- button's only: the macro isn't a reminder
	local scope = macroPass and "ALL" or db.scope or "ALL"
	if scope == "SELF" or (scope == "GROUP" and not (UnitInParty(u) or UnitInRaid(u))) then
		return nil
	end
	if not UnitExists(u) or not UnitIsPlayer(u) or UnitIsUnit(u, "player") or not UnitCanAssist("player", u)
		or UnitIsDeadOrGhost(u) or (not anyone and (UnitInParty(u) or UnitInRaid(u))) then
		return nil
	end
	local guid = Clean(UnitGUID(u))
	local _, class = UnitClass(u)
	class = Clean(class)
	if not guid or overrides[guid] == "SKIP" or (class and db.classSkip and db.classSkip[class]) then
		return nil
	end
	local level = tonumber(Clean(UnitLevel(u)))
	local auras = Auras(u)
	for _, buff in ipairs(buffs) do
		if On(buff) and not buff.self and not buff.stance then
			local key = buff.blessing and "BLESSING" or buff.key
			local k = DKey(guid, key)
			local spell, note
			if Dismissed(k) then
				spell = nil
			elseif buff.blessing then
				local bkey
				if class then
					bkey, note = BlessingFor(auras, class, level, guid)
				end
				local r = bkey and BestRank(D.BLESSINGS[bkey].ranks)
				spell = r and r[1]
			elseif not (buff.skip and class and buff.skip[class]) and Needs(auras, D.AllIds(buff), buff.key) then
				local r = BestRank(buff.ranks)
				spell = r and r[1]
			end
			if spell and Reachable(u, spell) then
				return { unit = u, name = Clean(UnitName(u)), spell = spell, keys = { k }, note = note }
			end
		end
	end
end

-- the last aura you switched on, else devotion, else the first one known
local function AuraRank()
	local want = db.lastAura or "DEVOTION"
	for _, a in ipairs(D.PALADIN_AURAS) do
		if a.key == want then
			local r = BestRank(a.ranks)
			if r then
				return r
			end
		end
	end
	for _, a in ipairs(D.PALADIN_AURAS) do
		local r = BestRank(a.ranks)
		if r then
			return r
		end
	end
end

local function ItemName(id)
	return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) or ("item:" .. id)
end

local function ItemIcon(id)
	return C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id) or 134400
end

-- the oil or stone on a hand (Enum.WeaponSlot): enchant, or nil; secret: true
local function TempEnchant(weaponSlot)
	local list = C_Item.GetWeaponEnchantInfo(weaponSlot)
	if list ~= nil and Clean(list) == nil then
		return nil, true
	end
	if type(list) ~= "table" then
		return nil
	end
	local wanted = Enum.ItemEnchantType and Enum.ItemEnchantType.Temporary or 2
	for _, e in ipairs(list) do
		local has, kind = Clean(e.hasEnchant), Clean(e.enchantType)
		if has == nil or kind == nil then
			return nil, true
		end
		if has and kind == wanted then
			return e
		end
	end
end

local function Stones(out, me, buff)
	if not (C_Item and C_Item.GetWeaponEnchantInfo and C_Item.GetItemInfoInstant) then
		return
	end
	local hands = {
		{ slot = 16, weapon = Enum.WeaponSlot and Enum.WeaponSlot.MainHand or 0, where = L.MAIN_HAND },
		{ slot = 17, weapon = Enum.WeaponSlot and Enum.WeaponSlot.OffHand or 1, where = L.OFF_HAND },
	}
	for _, hand in ipairs(hands) do
		local itemId = GetInventoryItemID("player", hand.slot)
		local classId, subId
		if itemId then
			classId, subId = select(6, C_Item.GetItemInfoInstant(itemId))
		end
		local kind = classId == 2 and D.WEAPON_KIND[subId]
		local k = DKey(me.guid, buff.key .. hand.slot)
		if kind then
			local e, secret = TempEnchant(hand.weapon)
			local left = e and (tonumber(Clean(e.timeLeft)) or 0) / 1000
			local remind = Remind(buff.key, D.STONE_DURATION)
			if not secret and e and left >= remind then
				dismissed[k] = nil
				Soon(GetTime() + left - remind)
			elseif not secret and not dismissed[k] then
				for _, stone in ipairs(D.WeaponItems(kind, me.class)) do
					if ItemCount(stone) > 0 then
						Push(out, 1, { item = stone, keys = { k }, isPlayer = true, where = hand.where,
							macro = "/use item:" .. stone .. "\n/use " .. hand.slot })
						break
					end
				end
			end
		end
	end
end

local function Flask(out, me, buff)
	local k = DKey(me.guid, buff.key)
	local now = GetTime()
	local on
	if me.auras.__secret then
		return
	end
	for _, f in ipairs(D.FLASKS) do
		local a = me.auras[f[2]]
		if a then
			on = f
			local left = a.exp > 0 and (a.exp - now) or math.huge
			local remind = Remind(buff.key, D.FLASK_DURATION)
			if left >= remind then
				dismissed[k] = nil
				if left ~= math.huge then
					Soon(now + left - remind)
				end
				return
			end
		end
	end
	if dismissed[k] then
		return
	end
	-- the one running out first, else the first in the bags
	local pick = on and ItemCount(on[1]) > 0 and on[1]
	if not pick then
		for _, f in ipairs(D.FLASKS) do
			if ItemCount(f[1]) > 0 then
				pick = f[1]
				break
			end
		end
	end
	if pick then
		Push(out, 1, { item = pick, keys = { k }, isPlayer = true, macro = "/use item:" .. pick })
	end
end

-- no tracking skill on: the last one used on this character, else the first
-- known. After everything else; in the macro too, but only when reminded
-- (never cast for someone who left it off).
local function Tracking(out, me)
	if me.auras.__secret then
		return
	end
	local k = DKey(me.guid, D.TRACKING.key)
	db.tracking = db.tracking or {}
	if me.auras[D.TRACKING.also] then
		dismissed[k] = nil
		return
	end
	local last = db.tracking[me.guid] or (SetGoCharDB and tonumber(SetGoCharDB.tracking))
	local pick
	for _, id in ipairs(D.TRACKING.spells) do
		if me.auras[id] then
			db.tracking[me.guid] = id
			dismissed[k] = nil
			return
		end
		if Known(id) and (not pick or id == last) then
			pick = id
		end
	end
	if pick and not Dismissed(k) then
		Push(out, 9, { unit = "player", name = me.name, spell = pick, keys = { k }, isPlayer = true })
	end
end

local function Collect()
	local out = {}
	wake = GetTime() + 60
	local buffs = MyBuffs()
	local roster = Roster()
	for _, m in ipairs(roster) do
		m.auras = CachedAuras(m.unit, m.guid)
	end
	local me = roster[1]
	-- you can't be read yet (loading in, or hidden by the game): later
	if not me or not me.isPlayer then
		Soon(GetTime() + 2)
		return out
	end
	for _, buff in ipairs(buffs) do
		if On(buff) then
			if buff.stance then
				local k = DKey(me.guid, buff.key)
				local form = tonumber(Clean(GetShapeshiftForm())) or -1
				if form > 0 then
					dismissed[k] = nil
				elseif form == 0 and db.self ~= false and not Dismissed(k) then
					local r = AuraRank()
					if r then
						Push(out, 1, { unit = "player", name = me.name, spell = r[1], keys = { k }, isPlayer = true })
					end
				end
			elseif buff.blessing then
				Blessings(out, roster)
			elseif buff.self then
				local k = DKey(me.guid, buff.key)
				if me.auras.__secret then
					k = nil
				elseif not Needs(me.auras, D.AllIds(buff), buff.key) then
					dismissed[k] = nil
				elseif db.self ~= false and not Dismissed(k) then
					local r = BestRank(buff.ranks)
					if r then
						Push(out, 1, { unit = "player", name = me.name, spell = r[1], keys = { k }, isPlayer = true })
					end
				end
			else
				GroupBuff(out, roster, buff)
			end
		end
	end
	-- stones, oils and flasks: on you, out of combat; never in the macro
	if db.self ~= false and not macroPass then
		for _, buff in ipairs(D.CONSUMABLES) do
			if BuffOn(buff) then
				if buff.stone then
					Stones(out, me, buff)
				elseif buff.flask then
					Flask(out, me, buff)
				end
			end
		end
	end
	if db.self ~= false and BuffOn(D.TRACKING) then
		Tracking(out, me)
	end
	local t = TargetBuff(buffs)
	if t then
		Push(out, 0, t)
	end
	table.sort(out, function(a, b)
		if a.order ~= b.order then
			return a.order < b.order
		end
		return a.n < b.n
	end)
	return out
end

-- the button's list, or (forMacro) the macro's: see macroPass
local function Candidates(forMacro)
	if not forMacro then
		return Collect()
	end
	local keep = wake
	macroPass = true
	local ok, out = pcall(Collect)
	macroPass = false
	-- the button's wake-up times stay
	wake = math.min(keep, wake)
	if not ok then
		-- shown (BugSack), not swallowed: the macro would just do nothing
		geterrorhandler()(out)
		return {}
	end
	return out
end

-- the macro's pick: the first buff (no stones or flasks)
local function MacroPick(list)
	for _, c in ipairs(list) do
		if not c.item then
			return c
		end
	end
end

-- the player under the mouse, for the macro: the buff they miss, or nil
local function MouseCand()
	if not UnitExists("mouseover") then
		return nil
	end
	macroPass = true
	local ok, c = pcall(TargetBuff, MyBuffs(), "mouseover", true)
	macroPass = false
	if not ok then
		geterrorhandler()(c)
		return nil
	end
	return c
end

-- Nothing missing: the macro refreshes a buff anyway, on the player under
-- the mouse, else your target, else you. A paladin's blessing would wipe
-- another paladin's, so: yours on them first, else (all someone else's)
-- the first of their priority. Other buffs: your first one that fits them
-- (the game refuses it if theirs is a higher rank). Returns the cast, or
-- nil and why not (shown at the click).
local function RefreshCand()
	local u = "player"
	for _, t in ipairs({ "mouseover", "target" }) do
		if UnitExists(t) and UnitIsPlayer(t) and UnitCanAssist("player", t) then
			u = t
			break
		end
	end
	if UnitIsDeadOrGhost(u) then
		return nil, L.ERR_DEAD
	end
	local guid = Clean(UnitGUID(u))
	local _, class = UnitClass(u)
	class = Clean(class)
	local level = tonumber(Clean(UnitLevel(u)))
	local auras = Auras(u)
	if not guid or not class or not auras or auras.__secret then
		return nil, L.ERR_NOTHING
	end
	local spell, key
	for _, buff in ipairs(MyBuffs()) do
		if spell then
			break
		end
		if On(buff) and buff.blessing then
			local pick
			for bkey, b in pairs(D.BLESSINGS) do
				for id in pairs(D.AllIds(b)) do
					if auras[id] and auras[id].mine and BestRank(b.ranks, level) then
						pick = bkey
					end
				end
			end
			if not pick then
				for _, bkey in ipairs(BlessingOrder(class, guid)) do
					if D.BLESSINGS[bkey] and BestRank(D.BLESSINGS[bkey].ranks, level) then
						pick = bkey
						break
					end
				end
			end
			local r = pick and BestRank(D.BLESSINGS[pick].ranks, level)
			spell, key = r and r[1], "BLESSING"
		elseif On(buff) and not buff.stance and buff.ranks
			and (not buff.self or u == "player")
			and not (buff.skip and buff.skip[class]) then
			local r = BestRank(buff.ranks, level)
			spell, key = r and r[1], buff.key
		end
	end
	if not spell then
		return nil, L.ERR_NOTHING
	end
	if not Reachable(u, spell) then
		return nil, _G.ERR_OUT_OF_RANGE or L.ERR_RANGE
	end
	return { unit = u, name = Clean(UnitName(u)), spell = spell, keys = { DKey(guid, key) }, refresh = true }
end

--------------------------------------------------------------------------------
-- The button
--------------------------------------------------------------------------------

local ATLAS = "LootToast-LessAwesome"
local btn, icon, box, title, target, note, count, pad
local current, lastClick
local dirty, since = true, 0

local function Request()
	dirty = true
end

local function KeyDown()
	return C_CVar and C_CVar.GetCVarBool and C_CVar.GetCVarBool("ActionButtonUseKeyDown") or false
end

-- What a button casts: the spell on its unit, or a macro (strangers,
-- stones, flasks). nil clears it.
local function SetCast(b, c)
	if not c then
		b:SetAttribute("type1", nil)
		b:SetAttribute("spell1", nil)
		b:SetAttribute("unit1", nil)
		b:SetAttribute("macrotext1", nil)
	elseif c.macro then
		b:SetAttribute("type1", "macro")
		b:SetAttribute("macrotext1", c.macro)
		b:SetAttribute("spell1", nil)
		b:SetAttribute("unit1", nil)
	else
		b:SetAttribute("type1", "spell")
		b:SetAttribute("spell1", c.spell)
		b:SetAttribute("unit1", c.unit)
		b:SetAttribute("macrotext1", nil)
	end
end

-- The "BlessYou!" macro clicks a hidden button of its own (SetGoBlessMacro),
-- so it can live on any bar and use the bar's key. That button picks the
-- buff right at the click, out of combat: the auras of that moment, the
-- player under the mouse first. In combat nothing can change, so it casts
-- what was picked last. The macro's text only changes for its icon
-- (#showtooltip), which follows the pick.
local MACRO = "BlessYou!"
local MACRO_ICON = "INV_MISC_QUESTIONMARK"
local MACRO_BUTTON = "SetGoBlessMacro"
local mbtn -- the macro's button

local function MacroBody(c)
	local name = c and c.spell and SpellName(c.spell)
	return "#showtooltip" .. (name and (" " .. name) or "") .. "\n/click " .. MACRO_BUTTON
end

local lastBody, macroCand, macroError, mouseCand

-- the macro button's cast, out of combat
local function SetMacroButton(c)
	if mbtn and not InCombatLockdown() then
		mbtn.cand = c
		SetCast(mbtn, c)
	end
end

-- Writing the macro makes Blizzard's macro window load the selected one again,
-- and what the player was typing there is lost: while it is open the text
-- waits, and is written once it closes. (The cast doesn't: the button picks
-- it at the click.)
local macroWindowHooked = false
local SetMacro
local function MacroWindowOpen()
	local w = _G.MacroFrame
	if not (w and w:IsShown()) then
		return false
	end
	if not macroWindowHooked then
		macroWindowHooked = true
		w:HookScript("OnHide", function()
			-- after Blizzard has saved what was typed
			C_Timer.After(0, function()
				if ON then
					SetMacro(mouseCand or macroCand)
				end
			end)
		end)
	end
	return true
end

function SetMacro(c)
	SetMacroButton(c)
	if InCombatLockdown() or not GetMacroIndexByName then
		return
	end
	local idx = GetMacroIndexByName(MACRO) or 0
	if idx == 0 then
		return
	end
	local body = MacroBody(c)
	if body ~= lastBody and not MacroWindowOpen() then
		-- name and icon left as they are; remembered only once it worked
		local _, icon = GetMacroInfo(idx)
		local ok, err = pcall(EditMacro, idx, MACRO, icon or MACRO_ICON, body)
		if ok then
			lastBody, macroError = body, nil
		else
			macroError = tostring(err)
		end
	end
end

-- /blessyou macro: what the macro holds, what it should hold, and why not
local function MacroReport()
	local idx = GetMacroIndexByName and GetMacroIndexByName(MACRO) or 0
	if idx == 0 then
		SetGo.Print("BlessYou! macro: not found (drag it from the BlessYou! page first).")
		return
	end
	local body = GetMacroBody and GetMacroBody(idx) or "?"
	SetGo.Print(("BlessYou! macro #%d holds: %s"):format(idx, (body or ""):gsub("\n", " | ")))
	SetGo.Print("Should hold: " .. MacroBody(mouseCand or macroCand):gsub("\n", " | "))
	SetGo.Print("Last error: " .. (macroError or "none"))
	local shown = "nothing (button hidden)"
	if current then
		shown = (current.item and ("item " .. ItemName(current.item)) or (SpellName(current.spell) or "?"))
			.. " / " .. (current.where or current.name or "you") .. (btn and btn:IsShown() and "" or " (button hidden)")
	end
	SetGo.Print("Button shows: " .. shown)
end

local function EnsureMacro()
	if InCombatLockdown() or not GetMacroIndexByName then
		return nil
	end
	local idx = GetMacroIndexByName(MACRO) or 0
	if idx == 0 then
		local ok, r = pcall(CreateMacro, MACRO, MACRO_ICON, MacroBody(macroCand), false)
		idx = ok and tonumber(r) or 0
		if idx == 0 then
			SetGo.Print(L.MACRO_FULL)
		end
		lastBody = nil
	end
	SetMacro(mouseCand or macroCand)
	return idx > 0 and idx or nil
end

local function TargetText(c)
	if c.where then
		return c.where
	end
	if c.item then
		return L.ON_YOU
	end
	if c.stranger then
		return L.BACK:format(c.name or "?")
	end
	if c.multi then
		if c.greater then
			local class = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[c.class] or c.class
			return L.ON_CLASS:format(class or "?")
		end
		return L.ON_PARTY:format(c.name or "?")
	end
	if c.isPlayer then
		return L.ON_YOU
	end
	return L.ON:format(c.name or "?")
end

local function Show(c, total)
	if InCombatLockdown() then
		return
	end
	current = c
	if not c then
		btn:SetAttribute("type1", nil)
		btn:Hide()
		SetMacro(nil)
		return
	end
	SetCast(btn, c)
	if c.item then
		icon:SetTexture(ItemIcon(c.item))
		title:SetText(ItemName(c.item))
	else
		icon:SetTexture(SpellIcon(c.spell))
		title:SetText(SpellName(c.spell) or "")
	end
	target:SetText(TargetText(c))
	note:SetText(c.note or "")
	-- two lines in the middle of the box, three with a note
	local hasNote = c.note ~= nil
	title:ClearAllPoints()
	target:ClearAllPoints()
	note:ClearAllPoints()
	if hasNote then
		title:SetPoint("TOPLEFT", box, "TOPLEFT", pad, -2)
		target:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -1)
		note:SetPoint("TOPLEFT", target, "BOTTOMLEFT", 0, -1)
	else
		title:SetPoint("BOTTOMLEFT", box, "LEFT", pad, 1)
		target:SetPoint("TOPLEFT", box, "LEFT", pad, -1)
	end
	note:SetShown(hasNote)
	count:SetText(total and total > 1 and ("+" .. (total - 1)) or "")
	btn:Show()
	if GameTooltip:IsOwned(btn) then
		btn:GetScript("OnEnter")(btn)
	end
end

-- /blessyou debug: a line each time the button goes away, and why
local function Hidden(why)
	if db.debug and current then
		SetGo.Print(L.DEBUG_HIDE:format(why, current.item and ItemName(current.item) or SpellName(current.spell) or "?",
			TargetText(current)))
	end
end

local RefreshMini
local minimized = {} -- the reminders dismissed with the right click, in order

local function Update()
	if InCombatLockdown() then
		return
	end
	-- in Edit Mode a box stands for each window (Positions.lua)
	if ns.editing then
		Show(nil)
		RefreshMini()
		return
	end
	if UnitIsDeadOrGhost("player") or UnitOnTaxi("player") then
		Hidden(UnitOnTaxi("player") and "taxi" or "dead")
		Show(nil)
		return
	end
	local list = Candidates()
	if not list[1] then
		Hidden("nothing left")
	end
	Show(list[1], #list)
	-- the macro: its own list (every buff, whatever the reminders say)
	macroCand = MacroPick(Candidates(true))
	if not macroCand then
		-- nothing missing: the refresh the click would cast, for the icon
		macroPass = true
		local ok, c = pcall(RefreshCand)
		macroPass = false
		macroCand = ok and c or nil
	end
	SetMacro(mouseCand or macroCand)
	RefreshMini()
end

local function Dismiss()
	if not current then
		return
	end
	for _, k in ipairs(current.keys) do
		dismissed[k] = true
	end
	-- kept on the small round button, to bring back later
	minimized[#minimized + 1] = { keys = current.keys, spell = current.spell, item = current.item,
		who = TargetText(current) }
	Update()
end

-- The minimized reminders: a small round button, its own place
-- (Positions.lua), with how many there are. A click brings back the first one. One
-- leaves the list by itself once it's no longer needed (dismissed cleared).
local mini
local function MiniStillHidden(e)
	for _, k in ipairs(e.keys) do
		if dismissed[k] then
			return true
		end
	end
end

local function MiniTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip_SetTitle(GameTooltip, L.MINI_TITLE)
	for _, e in ipairs(minimized) do
		local what = e.item and ItemName(e.item) or SpellName(e.spell) or "?"
		GameTooltip:AddDoubleLine(what, e.who or "", 1, 1, 1, 0.7, 0.7, 0.7)
	end
	GameTooltip:AddLine(L.MINI_HINT, 0.6, 0.6, 0.6, true)
	GameTooltip:Show()
end

-- the circle the level sits in on Blizzard's player frame, its ground
-- included; without it, a round dark ground with the minimap buttons' ring
local MINI = 39 -- the size it has there
local function MiniArt(f)
	local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("UI-HUD-UnitFrame-SmallCircle")
	if info then
		local circle = f:CreateTexture(nil, "ARTWORK")
		circle:SetAtlas("UI-HUD-UnitFrame-SmallCircle")
		local w, h = info.width or 1, info.height or 1
		local k = f:GetWidth() / math.max(w, h, 1)
		circle:SetSize(w * k, h * k)
		circle:SetPoint("CENTER")
		return
	end
	f.icon = f:CreateTexture(nil, "BACKGROUND")
	f.icon:SetColorTexture(0, 0, 0, 0.6)
	f.icon:SetPoint("TOPLEFT", 4, -4)
	f.icon:SetPoint("BOTTOMRIGHT", -4, 4)
	local mask = f:CreateMaskTexture()
	mask:SetAllPoints(f.icon)
	if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("CircleMask") then
		mask:SetAtlas("CircleMask")
	else
		mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	end
	f.icon:AddMaskTexture(mask)
	local ring = f:CreateTexture(nil, "OVERLAY")
	ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	ring:SetSize(MINI * 52 / 30, MINI * 52 / 30)
	ring:SetPoint("TOPLEFT", -1, 1)
end

local function BuildMini()
	mini = CreateFrame("Button", "SetGoBlessMinimized", UIParent)
	mini:SetSize(MINI, MINI)
	mini:SetFrameStrata("TOOLTIP") -- over every window
	mini:RegisterForClicks("LeftButtonUp")
	ns.AddWindow("mini", mini)
	MiniArt(mini)
	local hl = mini:CreateTexture(nil, "HIGHLIGHT")
	hl:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	hl:SetBlendMode("ADD")
	hl:SetAllPoints()
	mini.count = mini:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
	local font, _, flags = mini.count:GetFont()
	if font then
		mini.count:SetFont(font, 19, flags)
	end
	mini.count:SetJustifyH("CENTER")
	mini.count:SetPoint("CENTER", 0, -0.5) -- as Blizzard has the level
	mini.count:SetDrawLayer("OVERLAY", 7)

	mini:SetScript("OnClick", function(self)
		-- the first one back
		local e = table.remove(minimized, 1)
		if e then
			for _, k in ipairs(e.keys) do
				dismissed[k] = nil
			end
		end
		Update()
		if GameTooltip:IsOwned(self) and self:IsShown() then
			MiniTooltip(self)
		end
	end)
	mini:SetScript("OnEnter", MiniTooltip)
	mini:SetScript("OnLeave", GameTooltip_Hide)
end

function RefreshMini()
	for i = #minimized, 1, -1 do
		if not MiniStillHidden(minimized[i]) then
			table.remove(minimized, i)
		end
	end
	local first = minimized[1]
	if not first or not ON or ns.editing then
		if mini then
			mini:Hide()
		end
		return
	end
	if not mini then
		BuildMini()
	end
	mini.count:SetText(#minimized)
	mini:Show()
end

-- the party's members, for the right click menu
local function PartyMembers()
	local list = {}
	for i = 1, 4 do
		local unit = "party" .. i
		if UnitExists(unit) then
			local guid = Clean(UnitGUID(unit))
			local _, class = UnitClass(unit)
			if guid then
				list[#list + 1] = { guid = guid, name = Clean(UnitName(unit)) or "?", class = Clean(class) }
			end
		end
	end
	return list
end

-- What one party member gets, until they or you leave: radios under an entry
-- of the right click menu on their unit frame
local function MemberChoices(sub, m)
	local _, myClass = UnitClass("player")
	local function Is(v)
		return function()
			return overrides[m.guid] == v
		end
	end
	local function Set(v)
		return function()
			overrides[m.guid] = v
			Request()
		end
	end
	sub:CreateRadio(L.MENU_DEFAULT, Is(nil), Set(nil))
	if myClass == "PALADIN" then
		for _, key in ipairs(D.BLESSING_ORDER) do
			sub:CreateRadio(SpellName(D.BLESSINGS[key].ranks[1][1]) or key, Is(key), Set(key))
		end
	end
	sub:CreateRadio(L.MENU_SKIP, Is("SKIP"), Set("SKIP"))
end

--------------------------------------------------------------------------------
-- The page's class list: a row per class, with the buff each one gets
--------------------------------------------------------------------------------

local ROW = 26
local SLOT = 22
local _, MY_CLASS = UnitClass("player")

-- every class, melee then casters then hybrids, for the defaults
local ALL_CLASSES = {}
for _, group in ipairs(D.BLESS_GROUPS) do
	for _, class in ipairs(D.BLESS_GROUP_CLASSES[group]) do
		ALL_CLASSES[#ALL_CLASSES + 1] = class
	end
end

local function ClassName(class)
	local name = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class] or class
	local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
	return color and color.WrapTextInColorCode and color:WrapTextInColorCode(name) or name
end

-- a non paladin's buff for a class by default (nil: switched off for it)
local function ClassSpell(class)
	if db.classSkip and db.classSkip[class] then
		return nil
	end
	for _, buff in ipairs(MyBuffs()) do
		if not buff.self and not buff.stance and not buff.blessing and not buff.off
			and not (buff.skip and buff.skip[class]) then
			return buff.ranks[1][1]
		end
	end
end

local RefreshDefaults -- the page's class list, below

-- a click on a slot: the choices for what it stands for
local function SlotMenu(slot)
	if not (MenuUtil and MenuUtil.CreateContextMenu) then
		return
	end
	MenuUtil.CreateContextMenu(slot, function(_, root)
		if slot.kind == "prio" then
			local class, i = slot.class, slot.i
			root:CreateTitle(ClassName(class) .. " " .. i)
			local function Pick(v)
				db.classPrio = db.classPrio or {}
				db.classPrio[class] = ClassChoices(class)
				db.classPrio[class][i] = v
				Request()
				RefreshDefaults()
			end
			root:CreateRadio(L.EMPTY, function()
				return ClassChoices(class)[i] == "NONE"
			end, function()
				Pick("NONE")
			end)
			for _, key in ipairs(D.BLESSING_ORDER) do
				root:CreateRadio(SpellName(D.BLESSINGS[key].ranks[1][1]) or key, function()
					return ClassChoices(class)[i] == key
				end, function()
					Pick(key)
				end)
			end
		else
			local class = slot.class
			root:CreateTitle(ClassName(class))
			local function Set(skip)
				db.classSkip = db.classSkip or {}
				db.classSkip[class] = skip or nil
				Request()
				RefreshDefaults()
			end
			root:CreateRadio(L.CLASS_BUFF, function()
				return not (db.classSkip and db.classSkip[class])
			end, function()
				Set(false)
			end)
			root:CreateRadio(L.MENU_SKIP, function()
				return db.classSkip and db.classSkip[class] and true or false
			end, function()
				Set(true)
			end)
		end
	end)
end

local function Slot(parent)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(SLOT, SLOT)
	b.tex = b:CreateTexture(nil, "ARTWORK")
	b.tex:SetAllPoints()
	local hl = b:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints()
	hl:SetColorTexture(1, 1, 1, 0.2)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:SetScript("OnClick", SlotMenu)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if self.spell then
			GameTooltip:SetSpellByID(self.spell)
		else
			GameTooltip:SetText(self.kind == "prio" and L.EMPTY or L.GRID_SKIP, 1, 1, 1)
		end
		GameTooltip:AddLine(self.kind == "prio" and L.GRID_PRIO_TIP or L.CLASS_TIP, 0.6, 0.6, 0.6, true)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	return b
end

-- a row: class icon, name, and up to three slots on the right
local function ClassRow(parent, width, y)
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(width, ROW)
	row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -y)
	row.class = row:CreateTexture(nil, "ARTWORK")
	row.class:SetSize(18, 18)
	row.class:SetPoint("LEFT", row, "LEFT", 2, 0)
	row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	row.name:SetPoint("LEFT", row.class, "RIGHT", 6, 0)
	row.name:SetPoint("RIGHT", row, "RIGHT", -(3 * (SLOT + 4) + 2), 0)
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)
	row.slots = {}
	for j = 1, 3 do
		local b = Slot(row)
		b:SetPoint("RIGHT", row, "RIGHT", -2 - (3 - j) * (SLOT + 4), 0)
		row.slots[j] = b
	end
	return row
end

local function SetSlot(b, kind, spell, empty)
	b.kind, b.spell = kind, spell
	if spell then
		b.tex:SetTexture(SpellIcon(spell))
		b.tex:SetAlpha(1)
	elseif empty then
		b.tex:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
		b.tex:SetAlpha(0.8)
	else
		b.tex:SetTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
		b.tex:SetAlpha(1)
	end
	b:Show()
end

local function SetClassIcon(row, class)
	local coords = CLASS_ICON_TCOORDS and class and CLASS_ICON_TCOORDS[class]
	if coords then
		row.class:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
		row.class:SetTexCoord(unpack(coords))
	else
		row.class:SetTexture(nil)
	end
end

-- The page's list: every class and what it gets by default. A paladin's
-- blessings in order; for the others, their buff or none. Nothing for a
-- class with no buff for others.
local defaultLists = {} -- one per page built: its refresh
function RefreshDefaults()
	for _, refresh in ipairs(defaultLists) do
		refresh()
	end
end

local function HasClassBuffs()
	for _, buff in ipairs(MyBuffs()) do
		if not buff.self and not buff.stance and not buff.off then
			return true
		end
	end
	return false
end

local function BuildDefaults(page, y, width)
	local rows = {}
	for i, class in ipairs(ALL_CLASSES) do
		local row = ClassRow(page, width, y + (i - 1) * ROW)
		SetClassIcon(row, class)
		row.name:SetText(ClassName(class))
		rows[i] = row
	end
	local function Refresh()
		for i, class in ipairs(ALL_CLASSES) do
			local slots = rows[i].slots
			if MY_CLASS == "PALADIN" then
				local choices = ClassChoices(class)
				for j = 1, 3 do
					local b = D.BLESSINGS[choices[j]]
					SetSlot(slots[j], "prio", b and b.ranks[1][1], true)
					slots[j].class, slots[j].i = class, j
				end
			else
				slots[1]:Hide()
				slots[2]:Hide()
				SetSlot(slots[3], "class", ClassSpell(class))
				slots[3].class = class
			end
		end
	end
	Refresh()
	defaultLists[#defaultLists + 1] = Refresh
	if type(page.refreshers) == "table" then
		table.insert(page.refreshers, Refresh)
	end
	return y + #ALL_CLASSES * ROW + 10
end

-- Blizzard's right click menu on a unit frame: the same choices, for a
-- member of your party
local function HookUnitMenus()
	if not (Menu and Menu.ModifyMenu) then
		return
	end
	local function Modify(_, root, context)
		local unit = context and context.unit
		local guid = unit and Clean(UnitGUID(unit))
		if not guid then
			return
		end
		for _, m in ipairs(PartyMembers()) do
			if m.guid == guid then
				root:CreateDivider()
				local sub = root:CreateButton(L.TITLE)
				MemberChoices(sub, m)
				-- this module's options
				if SetGo.OpenModules then
					sub:CreateDivider()
					sub:CreateButton(L.SETTINGS, function()
						SetGo.OpenModules(KEY)
					end)
				end
				break
			end
		end
	end
	for _, tag in ipairs({ "MENU_UNIT_SELF", "MENU_UNIT_PARTY", "MENU_UNIT_RAID_PLAYER", "MENU_UNIT_RAID", "MENU_UNIT_PLAYER", "MENU_UNIT_FRIEND" }) do
		pcall(Menu.ModifyMenu, tag, Modify)
	end
end

local function Build()
	btn = CreateFrame("Button", "SetGoBlessButton", UIParent, "SecureActionButtonTemplate")
	-- the loot toast's size; the icon square sits where the toast has it
	-- (Blizzard's loot toast: 276x96, a 52 icon 23 from the left)
	local w, h = 276, 96
	local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(ATLAS)
	if info and tonumber(info.width) and info.width > 0 then
		w, h = info.width, info.height
	end
	local sx, sy = w / 276, h / 96
	btn:SetSize(w, h)
	btn:SetFrameStrata("MEDIUM")
	btn:RegisterForClicks("AnyUp", "AnyDown")
	ns.AddWindow("button", btn)

	local bg = btn:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	if not bg:SetAtlas(ATLAS) then
		bg:SetColorTexture(0, 0, 0, 0.7)
	end
	local size = 52 * sy
	icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetSize(size, size)
	icon:SetPoint("LEFT", btn, "LEFT", 23 * sx, 0)
	icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	local hl = btn:CreateTexture(nil, "HIGHLIGHT")
	hl:SetAllPoints(icon)
	hl:SetColorTexture(1, 1, 1, 0.15)
	-- the toast's dark box right of the icon, measured against the icon
	-- (in game: 10 right of it, 5 below its top, 3.8 icons wide, 0.85 high)
	box = CreateFrame("Frame", nil, btn)
	box:SetPoint("TOPLEFT", icon, "TOPRIGHT", size * 10 / 46, -size * 5 / 46)
	box:SetSize(size * 3.78, size * 0.85)
	pad = math.floor(size * 6 / 46 + 0.5)
	local textWidth = size * 3.78 - pad * 2
	title = box:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetWidth(textWidth - 22)
	title:SetJustifyH("LEFT")
	title:SetWordWrap(false)
	target = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	target:SetWidth(textWidth)
	target:SetJustifyH("LEFT")
	target:SetWordWrap(false)
	note = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	note:SetWidth(textWidth)
	note:SetJustifyH("LEFT")
	note:SetWordWrap(false)
	note:SetTextColor(1, 0.55, 0.2)
	-- how many more wait behind this one
	count = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	count:SetPoint("TOPRIGHT", box, "TOPRIGHT", -pad, -3)

	btn:SetScript("PostClick", function(_, button, down)
		if down ~= KeyDown() then
			return
		end
		if button == "RightButton" then
			Dismiss()
		elseif button == "LeftButton" and current and not IsControlKeyDown() then
			lastClick = { keys = current.keys, t = GetTime(), spell = current.spell, stranger = current.stranger }
		end
	end)
	-- the macro's button: hidden, clicked by the macro (/click). Acts on the
	-- release only (what /click sends), so the game's "cast on key down"
	-- setting can't make it fire twice or not at all.
	mbtn = CreateFrame("Button", MACRO_BUTTON, UIParent, "SecureActionButtonTemplate")
	mbtn:RegisterForClicks("AnyUp", "AnyDown")
	mbtn:SetAttribute("useOnKeyDown", false)
	mbtn:Hide()
	mbtn:SetScript("PreClick", function(self, button, down)
		if down or InCombatLockdown() or not ON then
			return
		end
		-- picked now, from the auras of this moment
		if UnitIsDeadOrGhost("player") or UnitOnTaxi("player") then
			SetCast(self, nil)
			self.cand = nil
			return
		end
		local c = MouseCand() or MacroPick(Candidates(true))
		if not c then
			-- nothing missing: a refresh, or why not, where the game
			-- shows its own errors
			local why
			macroPass = true
			local ok, r, w = pcall(RefreshCand)
			macroPass = false
			if ok then
				c, why = r, w
			else
				geterrorhandler()(r)
			end
			if not c and why and UIErrorsFrame then
				UIErrorsFrame:AddMessage(why, 1, 0.1, 0.1)
			end
		end
		self.cand = c
		SetCast(self, c)
	end)
	mbtn:SetScript("PostClick", function(self, button, down)
		local c = self.cand
		if not down and c then
			lastClick = { keys = c.keys, t = GetTime(), spell = c.spell, stranger = c.stranger }
		end
	end)

	btn:SetScript("OnEnter", function(self)
		if not current then
			return
		end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if current.item then
			GameTooltip:SetItemByID(current.item)
		else
			GameTooltip:SetSpellByID(current.spell)
		end
		GameTooltip:AddLine(L.TIP_CLICKS, 0.6, 0.6, 0.6)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function(self)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end)
	btn:Hide()

	local ticker = CreateFrame("Frame")
	ticker:SetScript("OnUpdate", function(_, elapsed)
		since = since + elapsed
		-- changes within half a second; otherwise only when something is due
		if since < 0.5 or (not dirty and GetTime() < wake) then
			return
		end
		since, dirty = 0, false
		Update()
	end)
end

--------------------------------------------------------------------------------
-- Who buffed you: thanks and a buff back
--------------------------------------------------------------------------------

local playerGUID

local function FullName(name, realm)
	if not name then
		return nil
	end
	if realm and realm ~= "" then
		return name .. "-" .. realm
	end
	return name
end

-- buffs seen right after a login, reload or loading screen were already
-- there: no thanks for those
local quietUntil = 0

local function BuffedBy(guid, spellId, unit, how)
	if not guid or guid == playerGUID or not guid:find("^Player%-") then
		return
	end
	local a = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID and C_UnitAuras.GetPlayerAuraBySpellID(spellId)
	local dur = a and tonumber(Clean(a.duration)) or 0
	local _, class, _, _, _, name, realm = GetPlayerInfoByGUID(guid)
	name, class, realm = Clean(name), Clean(class), Clean(realm)
	if not name then
		return
	end
	unit = unit or (UnitTokenFromGUID and Clean(UnitTokenFromGUID(guid)))
	if db.debug then
		SetGo.Print(L.DEBUG_BUFFED:format(name, SpellName(spellId) or spellId, how, math.floor(dur / 60), unit or "-"))
	end
	local function Why(text)
		if db.debug then
			SetGo.Print(L.DEBUG_THANK:format(text))
		end
	end
	if dur < D.MIN_DURATION then
		Why("shorter than 5 min")
		return
	end
	local inGroup = InGroup(guid)
	local now = GetTime()
	if db.thanksOn == false then
		Why("thanks switched off")
	elseif now < quietUntil then
		Why("just logged in, reloaded or changed zone")
	elseif InCombatLockdown() then
		Why("in combat")
	elseif thanked[guid] and now - thanked[guid] <= D.THANK_EVERY then
		Why("already thanked in the last 5 min")
	else
		thanked[guid] = now
		-- DoEmote takes the person's name (as typing /thank Name), not a unit
		local who = FullName(name, realm)
		local ok, err = pcall(DoEmote, "THANK", who)
		Why(ok and ("/thank " .. who) or ("failed: " .. tostring(err)))
	end
end

-- the aura's caster, only known while a unit token points at them
local function NewAuras(info)
	-- in combat these come secret: nothing to read then
	if type(info) ~= "table" then
		return
	end
	local full = info.isFullUpdate
	if full ~= nil and (Clean(full) == nil or full == true) then
		return
	end
	local added = Clean(info.addedAuras)
	if type(added) ~= "table" then
		return
	end
	-- whatever the game still hides, nothing breaks
	pcall(function()
	for _, a in ipairs(added) do
		local id, src, helpful = Clean(a.spellId), Clean(a.sourceUnit), Clean(a.isHelpful)
		if id and src and helpful then
			local guid = Clean(UnitGUID(src))
			if guid then
				-- after this event, so the aura reads fully
				C_Timer.After(0.2, function()
					BuffedBy(guid, id, src, "aura")
				end)
			end
		end
	end
	end)
end

local function CombatLog()
	local _, sub, _, src, _, _, _, dst, _, _, _, spellId, _, _, auraType = CombatLogGetCurrentEventInfo()
	if dst == playerGUID and auraType == "BUFF" and (sub == "SPELL_AURA_APPLIED" or sub == "SPELL_AURA_REFRESH") then
		C_Timer.After(0.2, function()
			BuffedBy(src, spellId, nil, "log")
		end)
	end
end

--------------------------------------------------------------------------------
-- Page in SetGo!
--------------------------------------------------------------------------------

-- a reminder: its name, then when (dropdown) and, for buffs with a length,
-- how long before the end under it (slider, greyed while Never).
-- extras: checkboxes after the dropdown instead ({ label, tip, setting })
local function RemindRow(buff, name, mode, ModeOptions, extras)
	return { kind = "custom", build = function(page, y, width)
		local W = SetGo.Widgets
		local label, lh = W.Text(page, W.FONT_BODY, width, name)
		label:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -y)
		y = y + lh + 5
		local dd = CreateFrame("DropdownButton", nil, page, "WowStyle1DropdownTemplate")
		dd:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -y)
		dd:SetWidth(140)
		W.TipScripts(dd, name, buff.tip or buff.tracking and L.TRACKING_DESC or L.BUFF_DESC, true)
		local refreshers = {}
		local height = 26
		local slider
		if buff.dur then
			slider = CreateFrame("Frame", nil, page, "MinimalSliderWithSteppersTemplate")
			slider:SetPoint("TOPLEFT", page, "TOPLEFT", 4, -(y + 32))
			slider:SetSize(math.max(100, math.min(250, width - 70)), 20)
			height = 52
			W.TipScripts(slider, name, L.REMIND_DESC, true)
			local max = math.min(buff.dur, 60)
			local auto = math.max(1, math.floor(D.Threshold(buff.dur * 60) / 60 + 0.5))
			local busy = false
			slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
				if busy then
					return
				end
				db.remind = db.remind or {}
				db.remind[buff.key] = math.floor(value + 0.5)
				Request()
			end, slider)
			local formatters = MinimalSliderWithSteppersMixin.Label and {
				[MinimalSliderWithSteppersMixin.Label.Right] = function(v)
					return L.MINUTES:format(math.floor(v + 0.5))
				end,
			}
			refreshers[#refreshers + 1] = function()
				busy = true
				local m = db.remind and tonumber(db.remind[buff.key])
				slider:Init(math.max(0, math.min(max, m or auto)), 0, max, max, formatters)
				if slider.SetEnabled then
					slider:SetEnabled(mode:GetValue() ~= "NEVER")
				end
				busy = false
			end
		elseif extras then
			-- checkboxes on the same line; the next one drops below if there's
			-- no room left
			local x, line = 140 + 18, 0
			for _, e in ipairs(extras) do
				local cb = CreateFrame("CheckButton", nil, page, "UICheckButtonTemplate")
				cb:SetSize(24, 24)
				local text = W.Text(page, W.FONT_BODY, 260, e.label)
				local need = 24 + 2 + math.ceil(text:GetStringWidth()) + 14
				if x + need > width and x > 140 + 18 then
					x, line = 140 + 18, line + 1
				end
				cb:SetPoint("TOPLEFT", page, "TOPLEFT", x, -(y + line * 26) + 1)
				text:ClearAllPoints()
				text:SetPoint("LEFT", cb, "RIGHT", 2, 0)
				text:SetWidth(math.ceil(text:GetStringWidth()) + 4)
				W.TipScripts(cb, e.label, e.tip)
				cb:SetScript("OnClick", function(self)
					e.setting:SetValue(self:GetChecked() and true or false)
				end)
				refreshers[#refreshers + 1] = function()
					cb:SetChecked(e.setting:GetValue() and true or false)
				end
				x = x + need
			end
			height = 26 + line * 26
		end
		local function Refresh()
			for _, f in ipairs(refreshers) do
				f()
			end
			dd:SetupMenu(function(_, root)
				for _, opt in ipairs(ModeOptions()) do
					root:CreateRadio(opt.label, function()
						return mode:GetValue() == opt.value
					end, function()
						mode:SetValue(opt.value)
						if slider and slider.SetEnabled then
							slider:SetEnabled(opt.value ~= "NEVER")
						end
					end)
				end
			end)
		end
		Refresh()
		if type(page.refreshers) == "table" then
			table.insert(page.refreshers, Refresh)
		end
		return y + height + 10
	end }
end

local items
local function Items()
	if items then
		return items
	end
	local Pseudo = SetGo.Pseudo
	local thanks = Pseudo("SETGO_BLESS_THANKS_ON", L.THANKS, L.THANKS_DESC, true, function()
		return db.thanksOn ~= false
	end, function(on)
		db.thanksOn = on and true or false
	end)
	local scope = Pseudo("SETGO_BLESS_SCOPE", L.SCOPE, L.SCOPE_DESC, "ALL", function()
		return db.scope or "ALL"
	end, function(v)
		db.scope = v
		Request()
	end)
	local function ScopeOptions()
		return {
			{ value = "SELF", label = L.SCOPE_SELF },
			{ value = "GROUP", label = L.SCOPE_GROUP },
			{ value = "ALL", label = L.SCOPE_ALL },
		}
	end
	-- the macro to drag to a bar, and the switch beside it
	local extras = {
		{ label = L.THANKS, tip = L.THANKS_DESC, setting = thanks },
	}
	-- with them, unseen: where the windows are
	local quiet = ns.PlaceSettings()
	quiet[#quiet + 1] = thanks
	items = {
		{ kind = "custom", settings = quiet, build = function(page, y, width)
			local W = SetGo.Widgets
			local b = CreateFrame("Button", nil, page)
			b:SetSize(36, 36)
			b:SetPoint("TOPLEFT", page, "TOPLEFT", 2, -(y + 4))
			local tex = b:CreateTexture(nil, "ARTWORK")
			tex:SetAllPoints()
			tex:SetTexture("Interface\\Icons\\Spell_Magic_GreaterBlessingofKings")
			local hl = b:CreateTexture(nil, "HIGHLIGHT")
			hl:SetAllPoints()
			hl:SetColorTexture(1, 1, 1, 0.2)
			local function Pick()
				local idx = EnsureMacro()
				if idx then
					PickupMacro(idx)
				end
			end
			b:RegisterForDrag("LeftButton")
			b:SetScript("OnDragStart", Pick)
			b:SetScript("OnClick", Pick)
			W.TipScripts(b, MACRO, L.MACRO_DRAG)
			-- the checkboxes, one under the other, right of the icon
			local refreshers = {}
			for i, e in ipairs(extras) do
				local cb = CreateFrame("CheckButton", nil, page, "UICheckButtonTemplate")
				cb:SetSize(24, 24)
				cb:SetPoint("TOPLEFT", page, "TOPLEFT", 50, -(y + 10 + (i - 1) * 22))
				local text = W.Text(page, W.FONT_BODY, width - 80, e.label)
				text:ClearAllPoints()
				text:SetPoint("LEFT", cb, "RIGHT", 2, 0)
				W.TipScripts(cb, e.label, e.tip)
				cb:SetScript("OnClick", function(self)
					e.setting:SetValue(self:GetChecked() and true or false)
				end)
				refreshers[#refreshers + 1] = function()
					cb:SetChecked(e.setting:GetValue() and true or false)
				end
			end
			local function Refresh()
				for _, f in ipairs(refreshers) do
					f()
				end
			end
			Refresh()
			if type(page.refreshers) == "table" then
				table.insert(page.refreshers, Refresh)
			end
			return y + 4 + 44 + 10
		end },
		{ kind = "dropdown", setting = scope, settings = { scope }, name = L.SCOPE, tooltip = L.SCOPE_DESC, options = ScopeOptions },
	}
	-- each suggestion: never, in a group, always
	local function ModeOptions()
		return {
			{ value = "NEVER", label = L.MODE_NEVER },
			{ value = "GROUP", label = L.MODE_GROUP },
			{ value = "ALWAYS", label = L.MODE_ALWAYS },
		}
	end
	local list = {}
	-- the class's buffs, one row for all: what they are, in its tip
	local names, tank, dur = {}, nil, nil
	for _, buff in ipairs(MyBuffs()) do
		local name = buff.blessing and L.BLESSINGS or buff.stance and L.AURA or SpellName(buff.ranks[1][1]) or buff.key
		if not buff.off then
			names[#names + 1] = name
			dur = buff.dur and math.max(dur or 0, buff.dur) or dur
		end
		if buff.tank then
			tank = L.TANK_DESC:format(name)
		end
	end
	if #names > 0 then
		list[1] = { key = "BUFFS", name = L.BUFFS, dur = dur,
			tip = L.BUFFS_DESC:format(table.concat(names, ", ")) .. "\n\n" .. L.BUFF_DESC .. (tank and "\n\n" .. tank or "") }
	end
	for _, buff in ipairs(D.CONSUMABLES) do
		list[#list + 1] = buff
	end
	list[#list + 1] = D.TRACKING
	items[#items + 1] = { kind = "header", name = L.SEC_BUFFS }
	for _, buff in ipairs(list) do
		local name = buff.name or buff.stone and L.STONE or buff.flask and L.FLASK or L.TRACKING
		local s = Pseudo("SETGO_BLESS_MODE_" .. buff.key, name, L.BUFF_DESC, buff.default or (buff.off and "NEVER" or "ALWAYS"), function()
			return buff.key == "BUFFS" and BuffsMode() or Mode(buff)
		end, function(v)
			db.mode = db.mode or {}
			db.mode[buff.key] = v
			Request()
		end)
		local row = RemindRow(buff, name, s, ModeOptions)
		row.settings = { s }
		if buff.dur then
			-- the slider's minutes (0 is a choice; -1: BlessYou!'s own)
			row.settings[2] = Pseudo("SETGO_BLESS_REMIND_" .. buff.key, name, L.REMIND_DESC, -1, function()
				return db.remind and tonumber(db.remind[buff.key]) or -1
			end, function(v)
				v = tonumber(v) or -1
				db.remind = db.remind or {}
				db.remind[buff.key] = v >= 0 and v or nil
				Request()
			end)
		end
		items[#items + 1] = row
	end
	-- what each class gets, when yours has something for them
	if HasClassBuffs() then
		items[#items + 1] = { kind = "header", name = MY_CLASS == "PALADIN" and L.GRID_PRIO or L.SEC_CLASSES }
		items[#items + 1] = { kind = "custom", build = BuildDefaults }
	end
	return items
end

SetGo.RegisterModule({ key = KEY, title = L.TITLE, items = Items })

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

SLASH_SETGOBLESS1 = "/blessyou"
SlashCmdList.SETGOBLESS = function(msg)
	if not ON then
		SetGo.Print(L.OFF_IN_SETGO)
		return
	end
	if strtrim(msg or ""):lower() == "macro" then
		lastBody = nil
		SetMacro(macroCand)
		MacroReport()
		return
	end
	if strtrim(msg or ""):lower() == "debug" then
		db.debug = not db.debug or nil
		SetGo.Print(db.debug and L.DEBUG_ON or L.DEBUG_OFF)
	end
end

-- the macro and the mouseover: hovering a player (in the world or on a
-- unit frame) who misses a buff of yours turns the macro into that buff on
-- them, until the mouse leaves; the big button doesn't change
local mouseWatch = CreateFrame("Frame")
mouseWatch:Hide()
local function MouseoverMacro()
	if InCombatLockdown() or not ON then
		return
	end
	local c = MouseCand()
	mouseCand = c
	SetMacro(mouseCand or macroCand)
	mouseWatch:SetShown(c ~= nil)
end
do
	local since = 0
	mouseWatch:SetScript("OnUpdate", function(self, elapsed)
		since = since + elapsed
		if since < 0.2 then
			return
		end
		since = 0
		if not UnitExists("mouseover") then
			self:Hide()
			mouseCand = nil
			if not InCombatLockdown() then
				SetMacro(macroCand)
			end
		end
	end)
end

-- the boxes that stand for the windows in Edit Mode
local function EditBoxes()
	local w, h = btn:GetSize()
	ns.SetupEditMode({
		{ key = "button", name = L.EDIT_BUTTON, width = w, height = h, draw = function(f)
			local bg = f:CreateTexture(nil, "BACKGROUND")
			bg:SetAllPoints()
			if not bg:SetAtlas(ATLAS) then
				bg:SetColorTexture(0, 0, 0, 0.7)
			end
			local tex = f:CreateTexture(nil, "ARTWORK")
			tex:SetSize(52 * h / 96, 52 * h / 96)
			tex:SetPoint("LEFT", f, "LEFT", 23 * w / 276, 0)
			tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			tex:SetTexture("Interface\\Icons\\Spell_Magic_GreaterBlessingofKings")
		end },
		{ key = "mini", name = L.EDIT_MINI, width = MINI, height = MINI, draw = MiniArt },
	}, function()
		Update()
	end)
end

local lastInstance

-- remembers the aura you switch on, to put that one back
local function NoteAura()
	local form = tonumber(Clean(GetShapeshiftForm())) or 0
	if form <= 0 or not GetShapeshiftFormInfo then
		return
	end
	local spellId = Clean(select(4, GetShapeshiftFormInfo(form)))
	for _, a in ipairs(D.PALADIN_AURAS) do
		for _, r in ipairs(a.ranks) do
			if r[1] == spellId then
				db.lastAura = a.key
				return
			end
		end
	end
end

-- the combat log fires hundreds of times a second in a fight. Forever
-- doesn't let addons unregister it, so it's registered once and every event
-- in combat stops at the first line
local inFight = false
local logOn = false
local function CombatLogOn(frame)
	if not logOn and CombatLogGetCurrentEventInfo then
		logOn = pcall(frame.RegisterEvent, frame, "COMBAT_LOG_EVENT_UNFILTERED")
	end
end

-- only you and your group's buffs matter (not target, mouseover, nameplates)
local function GroupUnit(unit)
	return unit == "player" or unit == "target"
		or (type(unit) == "string" and (unit:find("^party%d") or unit:find("^raid%d"))) and true or false
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, arg1, arg2, arg3)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON then
			return
		end
		SetGoBlessDB = type(SetGoBlessDB) == "table" and SetGoBlessDB or {}
		db = SetGoBlessDB
		-- the old "What to remind" switches are gone: each reminder has its own
		db.self, db.group, db.returnBuffs = nil, nil, nil
		-- thanks used to be Never / Outside your group / Everyone
		if db.thanksOn == nil and db.thanks ~= nil then
			db.thanksOn = db.thanks ~= "OFF"
		end
		db.thanks = nil
		if not ON then
			return
		end
		Build()
		HookUnitMenus()
		for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE", "UNIT_AURA",
			"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "BAG_UPDATE_DELAYED", "SPELLS_CHANGED",
			"UNIT_INVENTORY_CHANGED", "PLAYER_EQUIPMENT_CHANGED",
			"PLAYER_LEVEL_UP", "UI_ERROR_MESSAGE", "PLAYER_TARGET_CHANGED", "PLAYER_UNGHOST", "PLAYER_ALIVE",
			"UPDATE_SHAPESHIFT_FORM", "UPDATE_SHAPESHIFT_FORMS", "UPDATE_MOUSEOVER_UNIT" }) do
			self:RegisterEvent(e)
		end
		-- your role in the group (Righteous Fury), where the client has them
		pcall(self.RegisterEvent, self, "PLAYER_ROLES_ASSIGNED")
		pcall(self.RegisterEvent, self, "ROLE_CHANGED_INFORM")
		self:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
		-- the combat log, where Forever still gives it to addons; only out of
		-- combat (thanks and buffs back are out of combat things anyway)
		inFight = InCombatLockdown() and true or false
		CombatLogOn(self)
	elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
		if not inFight then
			CombatLog()
		end
	elseif event == "UNIT_AURA" then
		if not GroupUnit(arg1) then
			return
		end
		if arg1 == "player" then
			NewAuras(arg2)
		end
		local guid = Clean(UnitGUID(arg1))
		if guid then
			auraCache[guid] = nil
		end
		Request()
	elseif event == "PLAYER_LOGIN" then
		playerGUID = UnitGUID("player")
		EditBoxes()
		Request()
	elseif event == "PLAYER_ENTERING_WORLD" then
		-- entering an instance brings dismissed buffs back
		local inside = IsInInstance()
		local id = inside and select(8, GetInstanceInfo()) or nil
		if inside and id ~= lastInstance then
			wipe(dismissed)
		end
		lastInstance = id
		quietUntil = GetTime() + 5
		wipe(auraCache)
		Request()
	elseif event == "GROUP_ROSTER_UPDATE" then
		wipe(auraCache)
		-- the party's own choices end with the party
		if not IsInGroup() then
			wipe(overrides)
		else
			for guid in pairs(overrides) do
				if not InGroup(guid) then
					overrides[guid] = nil
				end
			end
		end
		Request()
	elseif event == "PLAYER_REGEN_DISABLED" then
		-- the last moment the button can still change
		Hidden("combat")
		Show(nil)
		inFight = true
	elseif event == "PLAYER_REGEN_ENABLED" then
		inFight = false
		-- buffs changed in combat may have come secret: read everyone again
		wipe(auraCache)
		Request()
	elseif event == "UPDATE_MOUSEOVER_UNIT" then
		MouseoverMacro()
	elseif event == "UPDATE_SHAPESHIFT_FORM" then
		NoteAura()
		Request()
	elseif event == "SPELLS_CHANGED" or event == "PLAYER_LEVEL_UP" then
		wipe(knownCache)
		Request()
	elseif event == "BAG_UPDATE_DELAYED" then
		wipe(itemCache)
		Request()
	elseif event == "UI_ERROR_MESSAGE" then
		-- refused for something stronger already there (camp benefits)
		if lastClick and GetTime() - lastClick.t < D.REFUSAL_WINDOW and SPELL_FAILED_AURA_BOUNCED
			and Clean(arg2) == SPELL_FAILED_AURA_BOUNCED then
			for _, k in ipairs(lastClick.keys) do
				dismissed[k] = true
			end
			lastClick = nil
			Request()
		end
	elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
		-- a buff back went out: that's done
		local spellId = Clean(arg3)
		if lastClick and lastClick.stranger and spellId == lastClick.spell then
			strangers[lastClick.stranger] = nil
			lastClick = nil
		end
		Request()
	else
		Request()
	end
end)
