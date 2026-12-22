-- Better Tooltip Forever: hooks spell tooltips and appends the breakdown lines.
local _, DT = ...
local Tooltip = {}
DT.Tooltip = Tooltip
DT.cache = {}
local Types = DT.Types

local issecret = issecretvalue or function() return false end

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
    return GetSpellInfo and (GetSpellInfo(id)) or nil
end
Tooltip.spellName = spellName

--- {mana=, energy=} cost of a spell, from the game (already includes cost talents).
local function costOf(spellID)
    local fn = C_Spell and C_Spell.GetSpellPowerCost
    if not fn then return nil end
    local ok, costs = pcall(fn, spellID)
    if not ok or type(costs) ~= "table" then return nil end
    local out = {}
    for _, c in ipairs(costs) do
        if not issecret(c.cost) and c.cost and c.cost > 0 then
            if c.type == 0 then out.mana = c.cost elseif c.type == 3 then out.energy = c.cost end
        end
    end
    return out
end

--- Lines (plain strings) for a spell, or nil when we have no data / nothing to show. The second result says
-- whether the breakdown exists but is not shown now (no detail key held): the tooltip then gets a "+" mark.
function Tooltip.BuildLines(spellID, forceDetails)
    local db = DT.db
    local data = DT.spells[spellID]
    -- Pet abilities scale with the pet's stats, not yours: never show your numbers for them.
    if not db or not data or data.pet then return nil end
    -- the spell scaling module is off: no breakdown, no "+" mark, no hint (/btf lookup asks for it all the same)
    if not db.spellScaling and not forceDetails then return nil end
    local compact = not (forceDetails or DT.WantsDetails())
    local ctx = DT.GetContext()          -- first: drops the cache if the stats changed since last time
    local key = spellID .. (compact and "c" or "d") .. ":" .. DT.optVersion
    local hit = DT.cache[key]
    if hit ~= nil then
        if hit then return hit.lines, hit.more end
        return nil
    end

    local res = DT.Calc.analyze(spellID, ctx, { gcd = DT.Stats.SpellGCD(spellID) })
    local lines, more
    if res then
        local hint
        if db.showHint and not db.alwaysDetails then
            hint = DT.L[db.detailMod == "SHIFT" and "Shift" or (db.detailMod == "CTRL" and "Ctrl" or "Alt")]
        end
        local opts = { db = db, role = DT.ResolveRole(), compact = compact, hint = hint,
                       cost = costOf(spellID), spellName = spellName }
        lines = DT.Sections.build(res, ctx, opts)
        if #lines == 0 then lines = nil end
        if compact then
            opts.compact, opts.hint = false, nil
            more = #DT.Sections.build(res, ctx, opts) > 0
        end
    end
    -- the spell's school, in words (the spell's name only has its colour): first line of the details
    if not compact and db.showSchool and data.sc then
        local theme = DT.Sections.Theme(db.theme)
        local text = DT.Sections.SchoolText(data.sc, DT.Sections.Palette(db.theme), theme.dim)
        if text then
            lines = lines or {}
            table.insert(lines, 1, text)
        end
    end
    DT.cache[key] = (lines or more) and { lines = lines, more = more } or false
    return lines, more
end

-- ---------------------------------------------------------------------------------------------
-- Fonts, separators and adding lines to a tooltip
--
-- Everything we change on the game's tooltip frames (font of a line, the separator textures) is
-- recorded on the tooltip and undone when it is cleared, so the next tooltip starts untouched.
-- A separator is a tiny spacer line plus (style "line") a 1px texture placed over it once the
-- tooltip has been laid out. Nothing here runs unless a tooltip is actually being shown.
-- ---------------------------------------------------------------------------------------------
-- Separator styles. `gap` is the font height of the spacer line (what leaves room for the rule) and every part
-- is { dy, thickness, colour }: dy is the distance from the separator's centre, all in pixels at 100 %.
-- The player's "separator size" scales gap, thickness and dy together.
local GREY, GOLD = { 0.6, 0.6, 0.65, 0.45 }, { 1, 0.82, 0, 0.75 }
Tooltip.SEPARATORS = {
    line   = { gap = 6, parts = { { 0, 1, GREY } } },
    thick  = { gap = 8, parts = { { 0, 3, GREY } } },
    double = { gap = 9, parts = { { -2, 1, GREY }, { 2, 1, GREY } } },
    fade   = { gap = 6, parts = { { 0, 2, GREY, fade = true } } },     -- fades out towards both edges
    gold   = { gap = 8, parts = { { 0, 2, GOLD } } },
    space  = { gap = 8, parts = {} },                                  -- only a gap
}
Tooltip.SEPARATOR_ORDER = { "line", "thick", "double", "fade", "gold", "space", "none" }

local function round(x) return math.floor(x + 0.5) end

--- The separator style to use for a saved choice: nil for "none", the plain line for a value we do not know.
function Tooltip.StyleName(style)
    if style == "none" then return nil end
    return Tooltip.SEPARATORS[style] and style or "line"
end

--- A kind's separator size setting as a factor (100 % = 1), held to a sane range.
function Tooltip.SeparatorScale(cfg)
    local percent = tonumber(cfg and cfg.separatorSize) or 100
    return math.max(0.25, math.min(3, percent / 100))
end

local function fontString(tt, side, i)
    local name = tt:GetName()
    return name and _G[name .. side .. i]
end

--- Remember a line's original font (once) so it can be put back.
local function saveFont(tt, fs)
    local saved = tt.__dtFonts
    if not saved then saved = {}; tt.__dtFonts = saved end
    local f = saved[fs]
    if not f then
        local path, size, flags = fs:GetFont()
        f = { path, size, flags }
        saved[fs] = f
    end
    return f
end

local function restoreFonts(tt)
    local saved = tt.__dtFonts
    if not saved then return end
    for fs, f in pairs(saved) do
        if f[1] then fs:SetFont(f[1], f[2], f[3]) end
    end
    tt.__dtFonts = nil
end

-- A pool of rule textures: pool[style][k] = { texture, ... } (k is the n-th separator of the tooltip).
-- One pool per style, so a texture that was a fading gradient is never reused as a solid bar.
local function hideRules(pool, fromK)
    if not pool then return end
    for _, bucket in pairs(pool) do
        for k = fromK or 1, #bucket do
            local set = bucket[k]
            for i = 1, #set do set[i]:Hide() end
        end
    end
end

Tooltip.HideRules = hideRules

--- Make the tooltip at least `width` pixels wide (wrapped text then breaks later: wider instead of taller).
-- Undone when the tooltip is cleared. Does nothing on a client without GameTooltip:SetMinimumWidth.
function Tooltip.SetMinWidth(tt, width)
    if type(tt.SetMinimumWidth) ~= "function" then return end
    if pcall(tt.SetMinimumWidth, tt, width) then tt.__dtMinWidth = true end
end

local function hideSeparators(tt)
    tt.__dtSepList, tt.__dtSpacers, tt.__dtSepStyle, tt.__dtSepScale = nil, nil, nil, nil
    hideRules(tt.__dtTex)
end

--- Undo what we did to the tooltip's lines (fonts, separators).
function Tooltip.ResetDecor(tt)
    if tt.__dtMinWidth then
        tt.__dtMinWidth = nil
        pcall(tt.SetMinimumWidth, tt, 0)
    end
    restoreFonts(tt)
    hideSeparators(tt)
    tt.__dtStyled = nil
    tt.__dtDetailed = nil
end

--- Append a separator (a rule or an empty gap) in the style `cfg` (a kind's settings) asks for.
function Tooltip.AddSeparator(tt, cfg)
    local style = Tooltip.StyleName(cfg and cfg.separator)
    if not style then return end
    local def = Tooltip.SEPARATORS[style]
    local scale = Tooltip.SeparatorScale(cfg)
    tt:AddLine(" ")
    local fs = fontString(tt, "TextLeft", tt:NumLines())
    if not fs then return end
    local ok, f = pcall(saveFont, tt, fs)
    if ok and f[1] then
        pcall(fs.SetFont, fs, f[1], math.max(2, round(def.gap * scale)), f[3])
    end
    local spacers = tt.__dtSpacers
    if not spacers then spacers = {}; tt.__dtSpacers = spacers end
    spacers[fs] = true
    if #def.parts > 0 then
        local list = tt.__dtSepList
        if not list then list = {}; tt.__dtSepList = list end
        list[#list + 1] = fs
        tt.__dtSepStyle, tt.__dtSepScale = style, scale
    end
end

--- A texture of a rule, created on first use and kept in `set`.
local function ruleTexture(frame, set, n)
    local tex = set[n]
    if not tex then
        tex = frame:CreateTexture(nil, "ARTWORK")
        set[n] = tex
    end
    return tex
end

--- Colour a half of a fading rule: transparent at the outer edge, full colour in the middle. Where the client
-- offers no gradient the half is a plain, fainter bar.
local function fadeHalf(tex, c, half)
    local r, g, b, a = c[1], c[2], c[3], c[4]
    local outer, inner = 0, a
    if half == 2 then outer, inner = a, 0 end                 -- left half grows, right half shrinks
    tex:SetColorTexture(1, 1, 1, 1)
    if _G.CreateColor and tex.SetGradient and pcall(tex.SetGradient, tex, "HORIZONTAL",
        _G.CreateColor(r, g, b, outer), _G.CreateColor(r, g, b, inner)) then return end
    if tex.SetGradientAlpha and pcall(tex.SetGradientAlpha, tex, "HORIZONTAL", r, g, b, outer, r, g, b, inner) then return end
    tex:SetColorTexture(r, g, b, a * 0.6)
end

--- Draw separator `style` across `frame`, `y` pixels below its top and `left` / `right` pixels in from its sides.
-- Used for the real tooltip and for the example in the options.
function Tooltip.PaintRule(frame, pool, k, style, scale, left, right, y)
    local def = Tooltip.SEPARATORS[style]
    if not def then return end
    local bucket = pool[style]
    if not bucket then bucket = {}; pool[style] = bucket end
    local set = bucket[k]
    if not set then set = {}; bucket[k] = set end
    local n = 0
    local function bar(from, to, c, h, dy, fade)
        n = n + 1
        local tex = ruleTexture(frame, set, n)
        if fade then fadeHalf(tex, c, from == "TOPLEFT" and 1 or 2) else tex:SetColorTexture(c[1], c[2], c[3], c[4]) end
        tex:SetHeight(h)
        tex:ClearAllPoints()
        local top = y + dy - (h - 1) / 2
        if fade then
            if from == "TOPLEFT" then
                tex:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -top)
                tex:SetPoint("TOPRIGHT", frame, "TOP", 0, -top)
            else
                tex:SetPoint("TOPLEFT", frame, "TOP", 0, -top)
                tex:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -right, -top)
            end
        else
            tex:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -top)
            tex:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -right, -top)
        end
        tex:Show()
    end
    for _, part in ipairs(def.parts) do
        local dy, h = round(part[1] * scale), math.max(1, round(part[2] * scale))
        if part.fade then
            bar("TOPLEFT", nil, part[3], h, dy, true)
            bar("TOPRIGHT", nil, part[3], h, dy, true)
        else
            bar("TOPLEFT", "TOPRIGHT", part[3], h, dy, false)
        end
    end
    for i = n + 1, #set do set[i]:Hide() end
end

--- Put the rules over their spacer lines. Needs the tooltip to be laid out (call after Show).
function Tooltip.PlaceSeparators(tt)
    local list = tt.__dtSepList
    local pool = tt.__dtTex
    if not list then return end
    if not pool then pool = {}; tt.__dtTex = pool end
    local style, scale = tt.__dtSepStyle or "line", tt.__dtSepScale or 1
    local top, left = tt:GetTop(), tt:GetLeft()
    for k = 1, #list do
        local fs = list[k]
        local fTop, fLeft, fH = fs:GetTop(), fs:GetLeft(), fs:GetHeight()
        if top and left and fTop and fLeft and fH then
            local pad, y = fLeft - left, top - fTop + fH / 2
            Tooltip.PaintRule(tt, pool, k, style, scale, pad, pad, y)
        else
            hideRules(pool, k)
            break
        end
    end
    hideRules(pool, #list + 1)
end

--- The size to use for a setting, or nil for "the game's own" (0).
local function sizeOf(value)
    value = tonumber(value) or 0
    return value > 0 and value or nil
end

--- Put a font and / or size on one line. When the game cannot load the font file the line keeps its own font
-- (only the size is applied).
local function styleLine(tt, fs, path, size)
    local f = saveFont(tt, fs)
    if not path and not size then return end
    local ok = fs:SetFont(path or f[1], size or f[2], f[3])
    if ok == false and path then fs:SetFont(f[1], size or f[2], f[3]) end
end

--- A tooltip's text line `i` on one side ("TextLeft" / "TextRight"). Looked up by the frame's name, like the game's own.
local function lineOf(tt, side, i)
    local name = tt:GetName()
    return name and _G[name .. side .. i]
end

--- The kind's font on every line, its title size on the first line and its text size on the others (the spacer lines
-- of the separators keep the small size they were given).
local SIDES = { "TextLeft", "TextRight" }
local function applyFont(tt, cfg)
    local path = DT.Fonts and DT.Fonts.Path(cfg.font)
    local text, title = sizeOf(cfg.textSize), sizeOf(cfg.titleSize)
    if not path and not text and not title then return end
    local spacers = tt.__dtSpacers
    for i = 1, tt:NumLines() do
        for s = 1, #SIDES do
            local side = SIDES[s]
            local fs = lineOf(tt, side, i)
            if fs and not (spacers and spacers[fs]) then
                local size = text
                if i == 1 then size = title end                  -- the title keeps the game's size when none is set
                styleLine(tt, fs, path, size)
            end
        end
    end
end

--- Does this tooltip need a last pass (a font, a size, a separator) even when we added no lines?
local function wantsFinish(tt, cfg)
    return tt.__dtSepList or (DT.Fonts and DT.Fonts.Path(cfg.font)) or sizeOf(cfg.textSize) or sizeOf(cfg.titleSize)
end
Tooltip.WantsFinish = wantsFinish

--- The "+" mark: a small, minimal icon (Media/plus.tga, made by tools/make_plus.py) at the right end of a last
-- row of its own, i.e. the bottom right corner.
local PLUS = "|T" .. DT.PLUS_ICON .. ":12:12:0:0|t"

local function addLines(tt, lines, idLine, cfg)
    Tooltip.AddSeparator(tt, cfg)
    if lines then
        for _, l in ipairs(lines) do tt:AddLine(l, 1, 1, 1, true) end
    end
    if idLine then tt:AddLine(idLine, 1, 1, 1, true) end
end

--- Last step of a tooltip: the kind's font and sizes, one layout pass, then the separator lines.
local function finish(tt, cfg)
    tt.__dtStyled = true            -- before Show(): its hooks must not style the tooltip a second time
    applyFont(tt, cfg)
    tt:Show()                       -- recompute the size now that lines / fonts changed
    Tooltip.PlaceSeparators(tt)
end
Tooltip.Finish = finish

-- Every tooltip we have hooked (weak: a tooltip another addon throws away is not kept alive by us).
local hooked = setmetatable({}, { __mode = "k" })
local visible = setmetatable({}, { __mode = "k" })

local function keyState()
    if not DT.db then return 0 end
    return (DT.WantsDetails() and 1 or 0) + (DT.Bypassed() and 2 or 0)
end
local seenKeys = 0

local function watch(tt)
    if tt.__dtSeen and not visible[tt] and Tooltip.watcher then
        if not next(visible) then seenKeys = keyState() end
        visible[tt] = true
        Tooltip.watcher:Show()
    end
end

--- Make sure what we did to a tooltip is undone when the game clears it (once per tooltip, whatever its name).
function Tooltip.Hook(tt)
    if tt.__dtHooked or type(tt.HookScript) ~= "function" then return end
    tt:HookScript("OnTooltipCleared", function(self)
        Tooltip.ResetDecor(self)
        self.__dtShown = nil
        self.__dtPlain = nil
    end)
    -- (__dtShown says "styled since the last rebuild"; __dtSeen survives a rebuild and ends when the tooltip hides)
    tt:HookScript("OnShow", watch)
    tt:HookScript("OnHide", function(self)
        if self.__dtPlain then Tooltip.ResetDecor(self) end
        self.__dtSeen, self.__dtShown, self.__dtPlain = nil, nil, nil
        visible[self] = nil
        if not next(visible) and Tooltip.watcher then Tooltip.watcher:Hide() end
    end)
    tt.__dtHooked = true
    hooked[tt] = true
end

function Tooltip.Track(tt)
    Tooltip.Hook(tt)
    if not tt.__dtHooked then return end
    tt.__dtShown, tt.__dtSeen = true, true
    if tt.IsShown and tt:IsShown() then watch(tt) end
end

--- Is this frame protected (an action button, a secure header ...)? What runs on it from here would taint the game's code.
local function isProtected(frame)
    if type(frame.IsProtected) ~= "function" then return false end
    local ok, protected = pcall(frame.IsProtected, frame)
    return ok and protected == true
end

--- Is this a unit tooltip whose identity the game hides from addons (allies in a dungeon, a restricted fight ...), or one
-- we cannot tell about? Its lines are secret values then. Rebuilding such a tooltip from here (RefreshData runs under this
-- addon's taint) can leave it without lines: the game's own code says as much (GameTooltipDataMixin:SetWorldCursor), and
-- the game rebuilds it by itself, securely, when the mouse moves on or the unit frame redraws it.
local function hiddenUnit(tt)
    if type(tt.GetTooltipData) ~= "function" then return false end
    local ok, data = pcall(tt.GetTooltipData, tt)
    if not ok or type(data) ~= "table" then return false end
    local okType, dataType = pcall(function() return data.type end)
    if not okType or issecret(dataType) then return true end
    local unitType = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit
    if unitType == nil or dataType ~= unitType then return false end
    local okUnit, _, unit = pcall(tt.GetUnit, tt)
    if not okUnit or type(unit) ~= "string" or issecret(unit) then return true end
    local identity = _G.C_Secrets and _G.C_Secrets.ShouldUnitIdentityBeSecret
    if identity then
        local okSecret, hidden = pcall(identity, unit)
        if not okSecret or hidden ~= false then return true end
    end
    local okGuid, guid = pcall(UnitGUID, unit)
    return not okGuid or issecret(guid)
end

--- Build the tooltip again so the detail / bypass key that was just pressed or released takes effect.
-- A tooltip with an owner that draws it on mouse-over (a spell book or talent button, an action button ...) is
-- shown again through that owner's OnEnter, exactly as when the mouse enters it: that is the one way that
-- always rebuilds everything the owner adds to it (the talent window's buttons add their own lines after the
-- spell's, and RefreshData does not bring them back or does not rebuild them at all). A tooltip without such an
-- owner (a unit, the world ...) is rebuilt with the game's RefreshData.
function Tooltip.Refresh(tt)
    if not ((tt.__dtShown or tt.__dtSeen) and type(tt.IsShown) == "function" and tt:IsShown()) then return end
    if tt.__dtPlain then
        if DT.Bypassed() then
            Tooltip.ResetDecor(tt)
            tt:Show()
        else
            Tooltip.StylePlain(tt)
        end
        return
    end
    if hiddenUnit(tt) then return end
    local owner = type(tt.GetOwner) == "function" and tt:GetOwner()
    -- Never run a secure owner's OnEnter from here: it would run tainted by this addon. An action button's OnEnter writes
    -- button.UpdateTooltip and ActionBarButtonEventsFrame.tooltipOwner, which the game's own secure code reads later (a form
    -- change, a cooldown update): from then on that code is tainted, ActionButton1:SetAttribute() is blocked in combat and every
    -- SetCooldown fails on a secret value. Such an owner (protected, or one with an UpdateTooltip) is rebuilt by the game itself,
    -- securely, within TOOLTIP_UPDATE_TIME (GameTooltip_OnUpdate); the key state is read when that rebuild is styled.
    if owner and (type(owner.UpdateTooltip) == "function" or isProtected(owner)) then return end
    local onEnter = owner and type(owner.GetScript) == "function" and owner:GetScript("OnEnter")
    if type(onEnter) == "function" then
        if type(owner.IsMouseOver) == "function" and not owner:IsMouseOver() then return end
        local ok, err = pcall(onEnter, owner, true)
        if not ok then DT.ReportError("refresh", err) end
        return
    end
    if type(tt.RefreshData) == "function" then
        local ok, err = pcall(tt.RefreshData, tt)
        if not ok then DT.ReportError("refresh", err) end
    end
end

--- Is the data being processed now appended under lines the tooltip already has? The talent window writes the
-- talent's name itself and then appends the game's data (GameTooltip:AppendInfo, once per rank shown): the post-call
-- only hears about the appended lines, so clearing the tooltip to lay them out again would lose the name.
function Tooltip.Appended(tt)
    if type(tt.GetProcessingTooltipInfo) ~= "function" then return false end
    local ok, info = pcall(tt.GetProcessingTooltipInfo, tt)
    return ok and type(info) == "table" and info.append == true
end

local function refreshAll()
    seenKeys = keyState()
    local list = {}                      -- (a copy: the owner showing a tooltip again can hook a new one meanwhile)
    for tt in pairs(hooked) do list[#list + 1] = tt end
    for _, tt in ipairs(list) do pcall(Tooltip.Refresh, tt) end
end
Tooltip.RefreshAll = refreshAll

--- A tooltip the game built from plain text (a button's hint, a menu ...) has no data for a post-call to hear about:
-- its font and sizes come from the "everything else" settings when it is shown.
function Tooltip.StylePlain(tt)
    local db = DT.db
    if not db or not db.enabled or tt.__dtStyling then return end
    if tt.__dtShown and not tt.__dtPlain then return end
    if tt.__dtStyled and (not tt.__dtPlain or tt.__dtPlain == tt:NumLines()) then return end
    local cfg = Types.Active("other")                    -- (the cheap questions first: this runs on every Show)
    if not cfg or not wantsFinish(tt, cfg) then return end
    local getData = tt.GetTooltipData
    if type(getData) == "function" and getData(tt) then return end       -- a tooltip with data is styled by its post-call
    if not Types.Supports(tt) then return end
    Tooltip.Track(tt)
    tt.__dtPlain = tt:NumLines()
    if DT.Bypassed() then return end
    tt.__dtStyling = true
    pcall(finish, tt, cfg)
    tt.__dtStyling = nil
end

--- Used by Pretty.lua for the kinds made of the game's own text (players, NPCs, items ...): the same last pass.
function Tooltip.StyleKind(tt, kind)
    local cfg = Types.Active(kind)
    if cfg and wantsFinish(tt, cfg) then Tooltip.Track(tt); finish(tt, cfg) end
end

local function ownerUnit(tt)
    local o = tt:GetOwner()
    if not o then return nil end
    return o.unit or (o.GetParent and o:GetParent() and o:GetParent().unit)
end

local function ours(tt)
    return tt == GameTooltip or tt == ItemRefTooltip or Types.Supports(tt)
end

--- The spell a macro button stands for (the one `#showtooltip` or the first spell of the macro names), or nil. The game
-- describes a macro slot with data of its own kind (Macro), whose id is not always a spell: the spell is read from the
-- button's action slot, the way the game's own action bar does. GetActionInfo answers "macro", id, subType: when the
-- macro shows a spell right now the subType is "spell" and the id already is that spell (AssistedCombatManager.lua
-- relies on the same); otherwise the id is the macro and GetMacroSpell gives its spell.
function Tooltip.MacroSpell(tt)
    if type(GetActionInfo) ~= "function" then return nil end
    local owner = type(tt.GetOwner) == "function" and tt:GetOwner()
    local slot = type(owner) == "table" and owner.action
    if type(slot) ~= "number" or issecret(slot) then return nil end
    local ok, kind, macro, subType = pcall(GetActionInfo, slot)
    if not ok or kind ~= "macro" or type(macro) ~= "number" or issecret(macro) then return nil end
    if subType == "spell" and macro > 0 then return macro end
    if type(GetMacroSpell) ~= "function" then return nil end
    local ok2, spellID = pcall(GetMacroSpell, macro)
    if ok2 and type(spellID) == "number" and not issecret(spellID) and spellID > 0 then return spellID end
    return nil
end

local function onTooltip(isAura, isMacro)
    local kind = isAura and "aura" or "spell"
    local function run(tt, data)
        local db = DT.db
        if not db or not db.enabled or not ours(tt) then return end
        if isMacro then
            local id = Tooltip.MacroSpell(tt)
            if not id then
                -- a macro that names no spell: a tooltip of its own, styled like any other kind of data
                if DT.Pretty and DT.Pretty.StyleOther then DT.Pretty.StyleOther(tt, data) end
                return
            end
            data = { type = data and data.type, lines = data and data.lines, id = id }
        end
        Tooltip.Track(tt)
        tt.__dtPlain = nil
        local appended = Tooltip.Appended(tt)
        -- start clean even if the game did not fire OnTooltipCleared in between (appended data: what the first
        -- part got, its separator and fonts, stays)
        if not appended then Tooltip.ResetDecor(tt) end
        local box = DT.DetailBox
        if box and not appended then box.Begin(tt) end
        if DT.Bypassed() then return end
        -- another addon draws this tooltip itself: it is left alone and the breakdown goes in the addon's own box
        local takenOver = box and box.TakenOver(tt, kind)
        local cfg = Types.Cfg(kind)
        local active = cfg and cfg.enabled and not takenOver
        local style = active and cfg or Types.Neutral()       -- a switched off kind still gets tidy lines of ours
        if isAura and active and DT.Pretty then pcall(DT.Pretty.RestyleAura, tt, data, cfg) end
        if not isAura and not appended and active and DT.Pretty and DT.Pretty.RestyleSpell then
            pcall(DT.Pretty.RestyleSpell, tt, data, cfg)
            tt.__dtShown = true      -- clearing the lines may have reset it
        end

        local id = data and data.id
        local details = not issecret(id) and id and (not isAura or ownerUnit(tt) == "player")
        local lines, more, idLine, found
        -- a talent with a next rank appends the same spell twice: one breakdown (and one "+") is enough
        if details and tt.__dtDetailed and tt.__dtDetailed[id] then details = false end
        if details then
            local ok
            ok, lines, more = pcall(Tooltip.BuildLines, id)
            if not ok then DT.ReportError("spell breakdown", lines); lines, more = nil, nil end
            if db.showSpellID then
                idLine = "|cff" .. DT.Sections.Theme(db.theme).dim .. DT.L["Spell ID"] .. ": " .. id .. "|r"
            end
            found = lines or more
            if box then
                if not box.InTooltip(tt, kind) then lines = nil end
                if takenOver then more, idLine = nil, nil end
                if found then box.Watch(tt, kind, id, lines) end
            end
        end
        if lines or idLine then pcall(addLines, tt, lines, idLine, style) end
        local plus = more and db.showPlus
        if lines or idLine or plus or found then
            tt.__dtDetailed = tt.__dtDetailed or {}
            tt.__dtDetailed[id] = true
        end
        if plus then pcall(tt.AddDoubleLine, tt, " ", PLUS, 1, 1, 1, 1, 1, 1) end
        if lines or idLine or plus or (active and wantsFinish(tt, cfg)) then pcall(finish, tt, style) end
    end
    -- an error here would stop the game's own processing of the tooltip: it is shown once instead
    return function(tt, data)
        local ok, err = pcall(run, tt, data)
        if not ok then DT.ReportError(kind, err) end
    end
end

local installed = false
function Tooltip.Install()
    if installed then return end
    if not (TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType) then
        DT.Print(DT.L["TooltipDataProcessor is not available on this client: spell details are disabled."])
        return
    end
    installed = true
    if DT.DetailBox then DT.DetailBox.Install() end

    -- Pressing / releasing the detail or bypass key while hovering refreshes the tooltip. The talent and spell book
    -- buttons do not redraw their tooltip by themselves (no UpdateTooltip, unlike the action buttons), so this is
    -- all that can. Set up first (nothing below can leave it out), and not left to the event alone: a small frame
    -- also compares the keys every frame, in case the event does not come or comes before the key reads as pressed.
    DT.On("MODIFIER_STATE_CHANGED", refreshAll)
    local watcher = CreateFrame("Frame")
    watcher:Hide()
    watcher:SetScript("OnUpdate", function()
        if keyState() ~= seenKeys then refreshAll() end
    end)
    Tooltip.watcher = watcher

    local T = Enum.TooltipDataType
    if T.Spell then TooltipDataProcessor.AddTooltipPostCall(T.Spell, onTooltip(false)) end
    if T.UnitAura then TooltipDataProcessor.AddTooltipPostCall(T.UnitAura, onTooltip(true)) end
    if T.Macro then TooltipDataProcessor.AddTooltipPostCall(T.Macro, onTooltip(false, true)) end

    local function installFrame(tt)
        Tooltip.Hook(tt)
        local function plain(self) pcall(Tooltip.StylePlain, self) end
        tt:HookScript("OnShow", plain)
        -- Calling Show() again to refresh a plain tooltip does not fire OnShow.
        if hooksecurefunc and tt.Show then hooksecurefunc(tt, "Show", plain) end
    end
    for _, name in ipairs(Types.FRAMES) do
        local tt = _G[name]
        if tt and type(tt.HookScript) == "function" then
            local ok, err = pcall(installFrame, tt)
            if not ok then DT.ReportError(name, err) end
        end
    end
end
