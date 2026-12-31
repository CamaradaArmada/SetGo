local _, ns = ...
local Try, Art = ns.Try, ns.Art
-- shared by the UI Tweaks files (Tweaks\Core.lua)
local TW = ns.TW
local T, On, Keep, Value, KeepValue, Store = TW.T, TW.On, TW.Keep, TW.Value, TW.KeepValue, TW.Store
--------------------------------------------------------------------------------
-- Better XP bar: a bar of our own for experience and the reputation you
-- track, instead of Blizzard's (StatusTrackingBarManager).
--   The look is Blizzard's: the sizes, the frame, the dividers and the
--   colours are read from its bars, which go invisible and keep updating
--   (EditBoxes.lua). They keep their place, as Blizzard lays the action bars
--   out around them.
--   Unified Bar: one bar, a right click switches between experience and
--   reputation; back to experience at every login. Off: while both show, the
--   reputation sits on top of the experience.
--   Hover: the numbers and a tooltip.
--------------------------------------------------------------------------------

local VAR_XP = "SETGO_TWEAK_XPBAR"
local VAR_XP_WIDTH = "SETGO_TWEAK_XPBAR_WIDTH"
local VAR_XP_UNIFIED = "SETGO_TWEAK_XPBAR_UNIFIED"
local VAR_SIZE = "SETGO_TWEAK_XPBAR_SIZE" -- in %; none: as Blizzard's is now
local VAR_POS = "SETGO_TWEAK_XPBAR_POS"
local XP_MIN, XP_MAX, XP_STEP = 0.5, 1.5, 0.01
local FILL = "UI-HUD-ExperienceBar-Fill-"
local showRep = false

-- there from the start, so Hide! finds it
local holder = CreateFrame("Frame", "SetGoXPBar", UIParent)
holder:SetSize(570, 17)
holder:SetPoint("CENTER")
holder:Hide()

local function Containers()
	local m = StatusTrackingBarManager
	return m and m.MainStatusTrackingBarContainer, m and m.SecondaryStatusTrackingBarContainer
end

-- Blizzard's bar of a kind ("Experience", "Reputation"), in either container
local function BlizzardBar(kind)
	local E = StatusTrackingBarInfo and StatusTrackingBarInfo.BarsEnum
	local main, second = Containers()
	local index = E and E[kind]
	if not index then
		return nil
	end
	-- the one showing it, else the main one's
	for _, c in ipairs({ main, second }) do
		local bar = c and c.bars and c.bars[index]
		if bar and (c.shownBarIndex == index or (c.shownBarIndex == nil and bar:IsShown())) then
			return bar
		end
	end
	return main and main.bars and main.bars[index]
end

local function Width()
	return math.max(XP_MIN, math.min(XP_MAX, Value(VAR_XP_WIDTH, 1)))
end

local function SizeNow()
	local v = ns.db and tonumber(Store(VAR_SIZE)[VAR_SIZE])
	if not v then
		local main = Containers()
		v = main and ns.ScaleOf(main) * 100 or 100
	end
	return math.max(50, math.min(200, math.floor(v + 0.5)))
end

--------------------------------------------------------------------------------
-- Blizzard's look, read once
--------------------------------------------------------------------------------

local function AtlasOf(tex)
	return tex and tex.GetAtlas and tex:GetAtlas() or nil
end

-- a region's middle and size, against the container's middle
local function Rect(region, cx, cy)
	local x, y = region:GetCenter()
	local w, h = region:GetSize()
	if x and w and w > 0 and h > 0 then
		return { x = x - cx, y = y - cy, w = w, h = h }
	end
end

local look
local function Look()
	if look then
		return look
	end
	-- Blizzard's sizes, in case they can't be read
	local out = { w = 571, h = 17, bar = { x = 0, y = 0, w = 563, h = 11 }, back = { x = 0, y = 0, w = 563, h = 11 }, frame = { x = 0, y = 0, w = 571, h = 17 },
		frameAtlas = "UI-HUD-ExperienceBar-Frame", backAtlas = "UI-HUD-ExperienceBar-Background", ticks = {} }
	local c = Containers()
	local cx, cy
	if c then
		cx, cy = c:GetCenter()
	end
	if not cx then
		return out -- not laid out yet: read again the next time
	end
	out.w, out.h = c:GetSize()
	-- a bar of this same container: with two bars showing, experience may be in
	-- the other one, a row above
	local E = StatusTrackingBarInfo and StatusTrackingBarInfo.BarsEnum or {}
	local own = c.bars or {}
	local bar = own[E.Experience or 0] or own[E.Reputation or 0]
	for _, b in pairs(own) do
		if b:IsShown() then
			bar = b
			break
		end
	end
	local sb = bar and (bar.StatusBar or bar)
	out.bar = sb and Rect(sb, cx, cy) or { x = 0, y = 0, w = out.w - 8, h = out.h - 6 }
	local back = sb and (sb.Background or sb.BackgroundTexture) or bar and bar.Background
	out.back = back and back.GetCenter and Rect(back, cx, cy) or out.bar
	out.backAtlas = AtlasOf(back) or out.backAtlas
	if c.BarFrameTexture then
		out.frame = Rect(c.BarFrameTexture, cx, cy) or { x = 0, y = 0, w = out.w, h = out.h }
		out.frameAtlas = AtlasOf(c.BarFrameTexture) or out.frameAtlas
	end
	-- the dividers this client draws: small frames of one texture
	local isBar = {}
	for _, b in pairs(c.bars or {}) do
		isBar[b] = true
	end
	for _, f in ipairs({ c:GetChildren() }) do
		if not isBar[f] and f ~= c.Selection and f:GetNumChildren() == 0 and f:GetNumRegions() == 1 then
			local tex = f:GetRegions()
			local r = tex and tex.IsObjectType and tex:IsObjectType("Texture") and f:GetPoint(1) == "LEFT" and Rect(tex, cx, cy)
			if r then
				r.atlas, r.file = AtlasOf(tex), tex:GetTexture()
				r.coords = { tex:GetTexCoord() }
				out.ticks[#out.ticks + 1] = r
			end
		end
	end
	look = out
	return out
end

local function SetArt(tex, atlas, r, g, b, a)
	if atlas and Art.AtlasExists(atlas) then
		tex:SetAtlas(atlas)
		tex:SetVertexColor(1, 1, 1, 1)
	else
		tex:SetColorTexture(r, g, b, a)
	end
end

--------------------------------------------------------------------------------
-- What to show
--------------------------------------------------------------------------------

-- a number the game lets us read
local function Num(v)
	if v == nil or (issecretvalue and issecretvalue(v)) then
		return nil
	end
	return tonumber(v)
end

local function Experience()
	local level = UnitLevel("player")
	if (IsLevelAtEffectiveMaxLevel and IsLevelAtEffectiveMaxLevel(level)) or (IsXPUserDisabled and IsXPUserDisabled()) then
		return nil
	end
	local cur, max = Num(UnitXP("player")), Num(UnitXPMax("player"))
	if not (cur and max and max > 0) then
		return nil
	end
	local rested = Num(GetXPExhaustion and GetXPExhaustion()) or 0
	return { kind = "Experience", cur = cur, max = max, rested = rested, name = "XP",
		fallback = FILL .. (rested > 0 and "Rested" or "Experience"),
		color = rested > 0 and { 0, 0.39, 0.88 } or { 0.58, 0, 0.55 } }
end

local REP = { "Red", "Red", "Orange", "Yellow", "Green", "Green", "Green", "Green" }
local function Reputation()
	local name, reaction, low, high, value
	if C_Reputation and C_Reputation.GetWatchedFactionData then
		local d = Try(C_Reputation.GetWatchedFactionData)
		if type(d) == "table" and d.factionID ~= 0 then
			name, reaction = d.name, d.reaction
			low, high, value = d.currentReactionThreshold, d.nextReactionThreshold, d.currentStanding
		end
	elseif GetWatchedFactionInfo then
		name, reaction, low, high, value = GetWatchedFactionInfo()
	end
	if not name or name == "" then
		return nil
	end
	reaction, low, high, value = Num(reaction) or 4, Num(low), Num(high), Num(value)
	if not (low and high and value) then
		return nil
	end
	local cur, max = value - low, high - low
	if max <= 0 then
		cur, max = 1, 1 -- as high as it goes
	end
	local c = FACTION_BAR_COLORS and FACTION_BAR_COLORS[reaction]
	return { kind = "Reputation", cur = cur, max = max, rested = 0, name = name, reaction = reaction,
		fallback = FILL .. "Reputation-Faction-" .. (REP[reaction] or "Yellow"),
		color = c and { c.r, c.g, c.b } or { 0, 0.6, 0.1 } }
end

--------------------------------------------------------------------------------
-- Our bars: [1] the main one, [2] the reputation over it
--------------------------------------------------------------------------------

local bars = {}
local Update

local function Big(n)
	return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n)
end

local function ShowText(f)
	local d = f.data
	local always = C_CVar and C_CVar.GetCVarBool and Try(C_CVar.GetCVarBool, "xpBarText")
	f.text:SetText(d and ("%s %s / %s"):format(d.name, Big(d.cur), Big(d.max)) or "")
	f.text:SetShown(d ~= nil and (f.over or always) and true or false)
end

local function Tooltip(f)
	local d = f.data
	if not d then
		return
	end
	GameTooltip:SetOwner(f, "ANCHOR_TOP")
	if d.kind == "Experience" then
		GameTooltip:SetText(d.name, 1, 1, 1)
		GameTooltip:AddLine(("%s / %s (%d%%)"):format(Big(d.cur), Big(d.max), math.floor(d.cur / d.max * 100)))
		GameTooltip:AddLine(T.XP_LEFT:format(Big(d.max - d.cur)))
		if d.rested > 0 then
			GameTooltip:AddLine(T.XP_RESTED:format(Big(d.rested), math.floor(d.rested / d.max * 100 + 0.5)), 0.3, 0.6, 1)
		end
	else
		GameTooltip:SetText(d.name, 1, 1, 1)
		local female = UnitSex and UnitSex("player") == 3
		local standing = _G["FACTION_STANDING_LABEL" .. d.reaction .. (female and "_FEMALE" or "")]
			or _G["FACTION_STANDING_LABEL" .. d.reaction]
		GameTooltip:AddLine(("%s %s / %s"):format(standing or "", Big(d.cur), Big(d.max)))
	end
	if f.switches then
		GameTooltip:AddLine(T.XP_SWITCH, 0.6, 0.6, 0.6)
	end
	GameTooltip:AddLine(T.XP_OPENREP, 0.6, 0.6, 0.6)
	GameTooltip:Show()
end

local function Bar(i)
	if bars[i] then
		return bars[i]
	end
	local f = CreateFrame("Button", nil, holder)
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	f.back = f:CreateTexture(nil, "BACKGROUND")
	f.rest = f:CreateTexture(nil, "BORDER")
	f.rest:SetColorTexture(0, 0.39, 0.88, 0.35)
	f.fill = CreateFrame("StatusBar", nil, f)
	f.fill:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
	f.top = CreateFrame("Frame", nil, f)
	f.top:SetAllPoints()
	f.top:SetFrameLevel(f.fill:GetFrameLevel() + 2)
	f.art = f.top:CreateTexture(nil, "ARTWORK")
	f.ticks = {}
	f.text = f.top:CreateFontString(nil, "OVERLAY", "TextStatusBarText")
	f:SetScript("OnEnter", function(self)
		self.over = true
		ShowText(self)
		Tooltip(self)
	end)
	f:SetScript("OnLeave", function(self)
		self.over = nil
		ShowText(self)
		GameTooltip_Hide()
	end)
	f:SetScript("OnClick", function(self, button)
		if IsShiftKeyDown() then
			-- the game doesn't let an addon open its windows in combat
			if ToggleCharacter and not InCombatLockdown() then
				ToggleCharacter("ReputationFrame")
			end
		elseif button == "RightButton" and self.switches then
			showRep = not showRep
			Update()
			if self:IsMouseOver() then
				Tooltip(self)
			end
		end
	end)
	bars[i] = f
	return f
end

-- the bar's shape: Blizzard's, narrower or wider. What is around the
-- colour keeps its distance to it, and every edge falls on a whole pixel, so
-- the frame and the colour always meet.
local function Shape(f, l, pct, up)
	local px = PixelUtil and PixelUtil.GetPixelToUIUnitFactor and PixelUtil.GetPixelToUIUnitFactor() / holder:GetEffectiveScale() or 1
	local function Pix(v)
		return math.floor(v / px + 0.5) * px
	end
	local W = Pix(l.w + l.bar.w * (pct - 1))
	f:SetSize(W, Pix(l.h))
	-- the holder may sit between two pixels: the bar doesn't
	local left, bottom = holder:GetLeft(), holder:GetBottom()
	f:ClearAllPoints()
	f:SetPoint("BOTTOMLEFT", holder, "BOTTOMLEFT", left and Pix(left) - left or 0, (bottom and Pix(bottom) - bottom or 0) + Pix(up))
	local function Put(region, r)
		local x1 = l.w / 2 + r.x - r.w / 2
		local x2 = l.w - (x1 + r.w)
		local y1 = l.h / 2 + r.y - r.h / 2
		x1, x2, y1 = Pix(x1), Pix(x2), Pix(y1)
		region:ClearAllPoints()
		region:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", x1, y1)
		region:SetSize(W - x1 - x2, Pix(r.h))
	end
	Put(f.back, l.back)
	Put(f.fill, l.bar)
	SetArt(f.back, l.backAtlas, 0, 0, 0, 0.6)
	f.text:ClearAllPoints()
	f.text:SetPoint("CENTER", f.fill, "CENTER", 0, 1)
	local has = Art.AtlasExists(l.frameAtlas)
	f.art:SetShown(has)
	if has then
		-- another width: sliced, so its ends keep their shape (giving it its
		-- atlas again undoes that, so only when the width changes)
		if f.pct ~= pct then
			f.pct = pct
			f.art:SetAtlas(l.frameAtlas)
			if pct ~= 1 and f.art.SetTextureSliceMargins and pcall(f.art.SetTextureSliceMargins, f.art, 24, 0, 24, 0)
				and f.art.SetTextureSliceMode then
				pcall(f.art.SetTextureSliceMode, f.art, 0)
			end
		end
		Put(f.art, l.frame)
	end
	for i, r in ipairs(l.ticks) do
		local t = f.ticks[i]
		if not t then
			t = f.top:CreateTexture(nil, "BORDER")
			f.ticks[i] = t
			if r.atlas then
				t:SetAtlas(r.atlas)
			else
				t:SetTexture(r.file)
				t:SetTexCoord(unpack(r.coords))
			end
		end
		-- whole pixels wide and from a whole pixel on: with an edge between two
		-- pixels, some came out thinner or blurred
		local w = math.max(px, Pix(r.w))
		t:SetSize(w, Pix(r.h))
		t:ClearAllPoints()
		t:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", Pix(W / 2 + r.x * W / l.w - w / 2), Pix(l.h / 2 + r.y - r.h / 2))
	end
	return W
end

local function Fill(f, d)
	f.data = d
	-- the colour Blizzard's own bar has now
	local real = BlizzardBar(d.kind)
	local sb = real and (real.StatusBar or real)
	local atlas = sb and sb.GetStatusBarTexture and AtlasOf(sb:GetStatusBarTexture())
	if not (atlas and Art.AtlasExists(atlas)) then
		atlas = Art.AtlasExists(d.fallback) and d.fallback or nil
	end
	if atlas then
		if f.atlas ~= atlas then
			f.atlas = atlas
			f.fill:GetStatusBarTexture():SetAtlas(atlas)
		end
		f.fill:SetStatusBarColor(1, 1, 1)
	else
		f.fill:SetStatusBarColor(d.color[1], d.color[2], d.color[3])
	end
	f.fill:SetMinMaxValues(0, d.max)
	f.fill:SetValue(d.cur)
	-- how far the rested experience goes
	local w, h = f.fill:GetSize()
	local from = d.cur / d.max
	local to = math.min(1, (d.cur + d.rested) / d.max)
	f.rest:SetShown(to > from)
	if to > from then
		f.rest:ClearAllPoints()
		f.rest:SetPoint("LEFT", f.fill, "LEFT", w * from, 0)
		f.rest:SetSize(w * (to - from), h)
	end
	ShowText(f)
end

function Update()
	if not (ns.db and On(VAR_XP)) then
		return
	end
	local xp, rep = Experience(), Reputation()
	local list = {}
	local unified = On(VAR_XP_UNIFIED)
	if unified and xp and rep then
		list[1] = showRep and rep or xp
	else
		list[1] = xp or rep
		list[2] = xp and rep or nil
	end
	-- nothing to show: in Edit Mode still something to drag
	if not list[1] and ns.boxesEditing then
		list[1] = { kind = "Experience", cur = 1, max = 2, rested = 0, name = "XP", fallback = FILL .. "Experience", color = { 0.58, 0, 0.55 } }
	end
	local l, pct = Look(), Width()
	holder:SetSize(l.w + l.bar.w * (pct - 1), l.h * math.max(1, #list))
	for i = 1, 2 do
		local d = list[i]
		if d then
			local f = Bar(i)
			Shape(f, l, pct, (i - 1) * l.h)
			f.switches = unified and xp ~= nil and rep ~= nil
			Fill(f, d)
			f:Show()
		elseif bars[i] then
			bars[i]:Hide()
		end
	end
	holder:SetShown(list[1] ~= nil)
end

local queued = false
local function Queue()
	if queued or not (ns.db and On(VAR_XP)) then
		return
	end
	queued = true
	-- after Blizzard's bars have their new colour
	C_Timer.After(0, function()
		queued = false
		Try(Update)
	end)
end

local function HideBlizzard(on)
	-- all of it: a container fades itself in and out with an animation, which
	-- gives it back its alpha without a call to SetAlpha
	ns.Ghost(StatusTrackingBarManager, on)
	for _, c in ipairs({ Containers() }) do
		ns.Ghost(c, on)
		for _, b in pairs(c.bars or {}) do
			ns.NoMouse(b, on)
		end
		-- Edit Mode's box doesn't follow its bar's alpha
		ns.Ghost(c.Selection, on)
		ns.NoMouse(c.Selection, on)
	end
end

local function ApplyXPBar()
	if not ns.db then
		return
	end
	if InCombatLockdown() then
		TW.pendingCombat = true
		return
	end
	if not On(VAR_XP) then
		holder:Hide()
		HideBlizzard(false)
		return
	end
	holder:SetScale(SizeNow() / 100)
	HideBlizzard(true)
	Update() -- its size, for its place; then again, on whole pixels there
	ns.PlaceBox(holder)
	Update()
end

local events = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_XP_UPDATE", "UPDATE_EXHAUSTION", "PLAYER_LEVEL_UP", "PLAYER_UPDATE_RESTING", "UPDATE_FACTION",
	"ENABLE_XP_GAIN", "DISABLE_XP_GAIN", "PLAYER_ENTERING_WORLD", "CVAR_UPDATE" }) do
	pcall(events.RegisterEvent, events, e)
end
events:SetScript("OnEvent", function(_, event, name)
	if event ~= "CVAR_UPDATE" or name == "xpBarText" then
		Queue()
	end
end)

--------------------------------------------------------------------------------
-- Edit Mode
--------------------------------------------------------------------------------

local function Done()
	Try(ApplyXPBar)
	if ns.Refresh then
		Try(ns.Refresh)
	end
end

local settings = {}
local LEM = ns.LibEditMode
local Type = LEM and LEM.SettingType
local function Percent(v)
	return ("%d%%"):format(v)
end
if Type then
	settings = {
		{
			kind = Type.Slider, name = T.XP_WIDTH, desc = T.XP_WIDTH_DESC, default = 100, minValue = XP_MIN * 100, maxValue = XP_MAX * 100, valueStep = 1,
			formatter = Percent,
			get = function()
				return math.floor(Width() * 100 + 0.5)
			end,
			set = function(_, value)
				KeepValue(VAR_XP_WIDTH, math.floor(value + 0.5) / 100, 1)
				Done()
			end,
		},
		{
			kind = Type.Slider, name = T.SIZE, default = 100, minValue = 50, maxValue = 200, valueStep = 5,
			formatter = Percent,
			get = SizeNow,
			set = function(_, value)
				-- opening the window reads the size back: not a choice
				if math.abs(value - SizeNow()) >= 1 then
					Store(VAR_SIZE, true)[VAR_SIZE] = math.floor(value + 0.5)
					Done()
				end
			end,
		},
		{
			kind = Type.Checkbox, name = T.XP_UNIFIED, desc = T.XP_UNIFIED_DESC, default = false,
			get = function()
				return On(VAR_XP_UNIFIED)
			end,
			set = function(_, on)
				Keep(VAR_XP_UNIFIED, on)
				showRep = false
				Done()
			end,
		},
	}
end

ns.AddBox(holder, {
	var = VAR_POS, name = T.XP_BETTER, settings = settings, onEdit = Update, onMove = Update,
	start = function()
		local main = Containers()
		if main then
			local s = holder:GetScale()
			return ns.StartOver(main, holder:GetWidth() * s, Look().h * s)
		end
	end,
})

-- for the page and the other UI Tweaks files
TW.ApplyXPBar = ApplyXPBar
TW.VAR_XP = VAR_XP
TW.VAR_XP_WIDTH = VAR_XP_WIDTH
TW.VAR_XP_UNIFIED = VAR_XP_UNIFIED
TW.XP_MIN = XP_MIN
TW.XP_MAX = XP_MAX
TW.XP_STEP = XP_STEP

-- the page's boxes: the experience bar first again
function TW.ResetRep()
	showRep = false
end
