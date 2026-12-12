-- Better Tooltip Forever: the "pretty" layer (inspired by PrettyTooltip).
--  * Spells: fully re-laid out (header with school colour, a cost / cast / cooldown / range strip,
--    description one sentence per line with the numbers highlighted). Lines we do not recognise
--    are kept and placed below.
--  * Items, units and buffs: recoloured in place (stat categories, class / reaction colours,
--    dispel types). Their structure is left alone, except for units (players and NPCs): the name (in
--    its class / reaction colour) gets the separator right under it and the font / size settings apply.
--    Item stat sentences are also shortened
--    ("+30 Shadow Damage", see ItemStats.lua).
-- Protected spell text is passed to the game's font strings for display. Hold the bypass key
-- (Alt by default) to see the original tooltip at any time.
local _, DT = ...
local Pretty = {}
DT.Pretty = Pretty
local Types = DT.Types

local issecret = issecretvalue or function() return false end

Pretty.SCHOOL_COLORS = DT.Sections.SCHOOL_COLORS

local DEFAULT_SCHOOL = { 1, 0.82, 0 }
local function schoolColor(mask, palette) return DT.Sections.SchoolColor(mask, palette) or DEFAULT_SCHOOL end

local function hex(c) return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) end

-- ---------------------------------------------------------------------------------------------
-- Turning a game format string ("%d Mana", "Level %s") into a Lua pattern, so classification
-- works in every client language without hard-coded words.
-- ---------------------------------------------------------------------------------------------
local DIRECTIVE = "%%%d*%$?[%-%+ #0]*%d*%.?%d*[cdsfgxXiu]"     -- %s  %d  %.1f  %c  %1$s ...

local function formatToPattern(fmt)
    if type(fmt) ~= "string" then return nil end
    local p = fmt:gsub("%%%%", "\1")                          -- a literal percent sign
    p = p:gsub(DIRECTIVE, "\2"):gsub("|4[^;]*;", "\2")      -- "|4Stunde:Stunden;": the line may show the form picked
    p = p:gsub("[%^%$%(%)%.%[%]%*%+%-%?%%]", "%%%0")           -- escape what is left
    p = p:gsub("\2", ".-"):gsub("\1", "%%%%")
    return "^" .. p .. "$"
end
Pretty.formatToPattern = formatToPattern

-- The descriptive words of a format string ("%c%d Attack Power" -> "Attack Power").
local function keyword(fmt)
    if type(fmt) ~= "string" then return nil end
    local w = fmt:gsub(DIRECTIVE, ""):gsub("[%+%-:%.]", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if #w >= 4 then return w end
end

local function collectKeywords(names)
    local out = {}
    for _, n in ipairs(names) do
        local k = keyword(_G[n])
        if k then out[#out + 1] = k end
    end
    return out
end

local STAT_GROUPS   -- built lazily (globals are localized by the client); the colour of group n is the theme's stat[n]
local function statGroups()
    if STAT_GROUPS then return STAT_GROUPS end
    STAT_GROUPS = {
        { words = collectKeywords({ "SPELL_STAT1_NAME", "SPELL_STAT2_NAME", "SPELL_STAT3_NAME", "SPELL_STAT4_NAME", "SPELL_STAT5_NAME" }) },
        { words = collectKeywords({ "ITEM_MOD_SPELL_POWER", "ITEM_MOD_SPELL_DAMAGE_DONE", "ITEM_MOD_SPELL_HEALING_DONE",
            "ITEM_MOD_MANA_REGENERATION", "ITEM_MOD_MANA", "ITEM_MOD_SPELL_CRIT_RATING", "ITEM_MOD_SPELL_HIT_RATING", "ITEM_MOD_SPELL_HASTE_RATING", "ITEM_MOD_SPELL_PENETRATION" }) },
        { words = collectKeywords({ "ITEM_MOD_DEFENSE_SKILL_RATING", "ITEM_MOD_DODGE_RATING", "ITEM_MOD_PARRY_RATING",
            "ITEM_MOD_BLOCK_RATING", "ITEM_MOD_BLOCK_VALUE", "ITEM_MOD_RESILIENCE_RATING", "ARMOR" }) },
        { words = collectKeywords({ "ITEM_MOD_ATTACK_POWER", "ITEM_MOD_RANGED_ATTACK_POWER", "ITEM_MOD_FERAL_ATTACK_POWER",
            "ITEM_MOD_CRIT_RATING", "ITEM_MOD_HIT_RATING", "ITEM_MOD_HASTE_RATING", "ITEM_MOD_EXPERTISE_RATING", "ITEM_MOD_ARMOR_PENETRATION_RATING" }) },
    }
    return STAT_GROUPS
end

local function hexToRGB(h)
    return { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
end

-- Item tooltips have 20-40 lines and the same lines come back on every hover, so remember the group of each line of
-- text (the colour is read from the theme at use, so changing the theme needs no cache clearing). Bounded: it is
-- simply emptied when it gets large.
local statMemo, statMemoSize = {}, 0
local themeColours, themeKey = {}, nil
local function statColor(text)
    local group = statMemo[text]
    if group == nil then
        group = false
        for n, g in ipairs(statGroups()) do
            for _, w in ipairs(g.words) do
                if text:find(w, 1, true) then group = n; break end
            end
            if group then break end
        end
        if statMemoSize >= 1000 then statMemo, statMemoSize = {}, 0 end
        statMemo[text] = group
        statMemoSize = statMemoSize + 1
    end
    if not group then return nil end
    local id = DT.db and DT.db.theme
    if themeKey ~= id then themeKey, themeColours = id, {} end
    local c = themeColours[group]
    if not c then
        c = hexToRGB(DT.Sections.Theme(id).stat[group])
        themeColours[group] = c
    end
    return c
end
Pretty.statColor = statColor

-- ---------------------------------------------------------------------------------------------
-- Text helpers
-- ---------------------------------------------------------------------------------------------
local function plainString(v) return type(v) == "string" and not issecret(v) end

--- Split a paragraph into sentences. A sentence ends at . ! ? followed by a space and a capital
--- (DT.StartsUpper, Locales/enUS.lua); decimals like 1.5 never split.
local function splitSentences(text)
    local out = {}
    for para in (text .. "\n"):gmatch("(.-)\n") do
        local start, i, n = 1, 1, #para
        while i <= n do
            local ch = para:sub(i, i)
            if (ch == "." or ch == "!" or ch == "?") and para:sub(i + 1, i + 1) == " " then
                if DT.StartsUpper(para:sub(i + 2, i + 3)) then
                    out[#out + 1] = para:sub(start, i)
                    start, i = i + 2, i + 2
                end
            end
            i = i + 1
        end
        local rest = para:sub(start)
        if rest ~= "" then out[#out + 1] = rest end
    end
    return out
end
Pretty.splitSentences = splitSentences

-- What must keep its digits uncoloured: the game's plural escape ("1 |4hour:hours;" in English, "|4hora:horas;" in
-- Spanish: the number before it and the forms inside it), textures ("|T...|t") and links ("|H...|h[text]|h"). Putting a colour
-- code on one of those digits turns the "|" into the start of a colour code and prints the rest as plain text.
local KEEP_AS_IS = { "%d[%d%.,]*%s*|4[^;]*;", "|4[^;]*;", "|T.-|t", "|A.-|a", "|H.-|h.-|h" }

-- Which numbers of a description are amounts of damage, and of which school. The words are the client language's
-- (DT.damageText, see Locales/). A number is damage when what follows it reads "[filler words] <school> damage".
-- Damage with no school named ("causing 30 damage") counts only in a Physical spell: in the others it is as often a
-- shield or even a heal.
local PHYSICAL = 1

--- The next word of `text` from `pos` (after blanks only: punctuation ends the phrase), lower case, and where it ends.
local function nextWord(text, pos)
    local from, to = text:find("^[ \t]+[^ \t%.,;:%(%)!%?%d|]+", pos)
    if not from then return nil end
    local word = text:sub(from, to):gsub("^[ \t]+", ""):lower()
    local _, plural = text:find("^%(%l+%)", to + 1)                   -- deDE "Punkt(e)", "Punkt(en)"
    if plural then word, to = word .. text:sub(to + 1, plural), plural end
    local words = DT.damageText
    if words.abbreviations[word .. "."] and text:sub(to + 1, to + 1) == "." then return word .. ".", to + 1 end
    return word, to
end

--- The school of the damage phrase that starts right after a number (at `pos`), or nil when there is none.
-- `percent`: the number is a percentage. "150% weapon damage" is damage; "10% more damage" only changes some other.
local function schoolAfter(text, pos, spellSchool, percent)
    local words = DT.damageText
    local named, more, weapon
    for _ = 1, 5 do
        local word, stop = nextWord(text, pos)
        if not word then return nil end
        local compound = words.compounds and words.compounds[word]      -- deDE "Feuerschaden"
        if compound then
            if percent and more and not weapon then return nil end
            return compound
        end
        if word == words.damage or (words.damageForms and words.damageForms[word]) then
            if percent and more and not weapon then return nil end
            -- the school can also follow the word: "damage of Fire" ("daño de Fuego", "daño Sagrado")
            local p = stop + 1
            for _ = 1, 3 do
                local after, last = nextWord(text, p)
                if not after then break end
                if percent and words.moreFollows and words.more[after] and not weapon then return nil end   -- "10% de dégâts supplémentaires"
                if words.after[after] then
                    -- "damage of Fire or of Shadow": which of the two it is depends on something else
                    local following = nextWord(text, last + 1)
                    if following and words.either and words.either[following] then return nil end
                    return words.after[after]
                end
                if not words.linking[after] then break end
                p = last + 1
            end
            if named then return named end
            return spellSchool == PHYSICAL and PHYSICAL or nil
        end
        if words.before[word] then named = words.before[word]
        elseif not words.fillers[word] then return nil end
        more = more or words.more[word]
        weapon = weapon or words.weapon[word]
        pos = stop + 1
    end
end

local function endsWithAny(text, endings)
    for _, ending in ipairs(endings or {}) do
        if text:sub(-#ending) == ending then return true end
    end
    return false
end

--- Is the percentage that ends at `to` a share of weapon damage ("150 % des dégâts de l’arme")? Only in the exact
-- phrases the language file lists (`weaponShare`), where the words between the number and "damage" cannot be taken as
-- mere fillers: "20% do dano causado" is no damage. A space may part the number from its % sign (frFR).
local function isWeaponShare(text, to, percent)
    local phrases = DT.damageText.weaponShare
    if not phrases then return false end
    local rest = text:sub(to + 1, to + 80):gsub("\194\160", " "):gsub("\226\128\175", " "):lower()
    if not percent then rest = rest:match("^ ?%%(.*)$") end
    if not rest then return false end
    for _, phrase in ipairs(phrases) do
        if rest:sub(1, #phrase) == phrase then return true end
    end
    return false
end

--- {position of a number's first digit -> school} for the numbers of `text` that are damage.
local function damageNumbers(text, spellSchool)
    local out = {}
    local words = DT.damageText
    if not words then return out end
    local numbers, pos = {}, 1
    while true do
        local from, to = text:find("%d[%d%.,]*%%?", pos)
        if not from then break end
        numbers[#numbers + 1] = { from, to }
        pos = to + 1
    end
    for i = #numbers, 1, -1 do                           -- backwards: the first number of a range follows the second
        local from, to = numbers[i][1], numbers[i][2]
        local school
        local number = text:sub(from, to)
        local percent = number:find("%%$") ~= nil
        -- `percentAfter`: words before a percentage that make it a change of some damage ("увеличивается на 10% урон"),
        -- unless the word after it is one of `percentKept` (deDE "zusätzlich 50% Waffenschaden" is damage)
        local change = percent and endsWithAny(text:sub(1, from - 1), words.percentAfter)
            and not (words.percentKept and words.percentKept[nextWord(text, to + 1) or ""])
        if not number:find("[%.,]$") and not change then
            school = schoolAfter(text, to + 1, spellSchool, percent)
        end
        if not school and spellSchool == PHYSICAL and isWeaponShare(text, to, percent) then school = PHYSICAL end
        local following = numbers[i + 1]
        if not school and following and out[following[1]] then
            local between = text:sub(to + 1, following[1] - 1):lower()
            local opener = words.ranges[between]             -- true, or the word that must come before the first number
            if opener == true or (opener and text:sub(1, from - 1):lower():sub(-#opener) == opener) then
                school = out[following[1]]
            end
        end
        if not school and spellSchool == PHYSICAL and endsWithAny(text:sub(1, from - 1):lower(), words.weaponPlus) then
            school = PHYSICAL                                       -- "weapon damage plus 30"
        end
        out[from] = school
    end
    -- "30 Fire damage and 5 extra damage": the second amount is of the school named just before, in the same sentence
    local last, lastEnd
    for i = 1, #numbers do
        local from, to = numbers[i][1], numbers[i][2]
        if not out[from] and last and not text:sub(lastEnd, from):find("[%.!?] +%u") then    -- ("30 p. de" is no end)
            local after = text:sub(to + 1):lower()
            for _, opening in ipairs(words.again) do
                if after:sub(1, #opening) == opening then out[from] = last break end
            end
        end
        if out[from] then last, lastEnd = out[from], to + 1 end
    end
    return out
end

--- Numbers in `colour`. With a school `palette` (the theme's, when it has one) the ones that are damage take their
-- school's colour instead. `spellSchool` is the spell's school mask, when we know it.
local function highlightNumbers(text, colour, spellSchool, palette)
    if text:find("|c", 1, true) then return text end             -- already coloured by the game
    local schools = palette and damageNumbers(text, spellSchool) or {}
    local out, pos = {}, 1
    while true do
        local from, to
        for _, pattern in ipairs(KEEP_AS_IS) do
            local a, b = text:find(pattern, pos)
            if a and (not from or a < from) then from, to = a, b end
        end
        local chunk = text:sub(pos, (from or #text + 1) - 1)
        local offset = pos - 1
        out[#out + 1] = (chunk:gsub("()(%d[%d%.,]*%%?)", function(at, number)
            local school = schools[offset + at]
            local c = school and DT.Sections.SchoolColor(school, palette)
            return (c and hex(c) or colour) .. number .. "|r"
        end))
        if not from then break end
        out[#out + 1] = text:sub(from, to)
        pos = to + 1
    end
    return table.concat(out)
end
Pretty.highlightNumbers = highlightNumbers

-- ---------------------------------------------------------------------------------------------
-- Spells
-- ---------------------------------------------------------------------------------------------
local stripKinds   -- patterns from the game's own format strings
local function stripPatterns()
    if stripKinds then return stripKinds end
    local function pats(names)
        local out = {}
        for _, n in ipairs(names) do local p = formatToPattern(_G[n]); if p then out[#out + 1] = p end end
        return out
    end
    stripKinds = {
        { kind = "cost", color = { 0.45, 0.75, 1.0 }, pats = pats({ "MANA_COST", "ENERGY_COST", "RAGE_COST", "HEALTH_COST", "MANA_COST_PER_TIME", "POWER_TYPE_COST" }) },
        { kind = "cooldown", color = { 1.0, 0.6, 0.3 }, pats = pats({ "SPELL_RECAST_TIME_SEC", "SPELL_RECAST_TIME_MIN", "SPELL_RECAST_TIME_HOURS", "SPELL_RECAST_TIME_CHARGES_SEC" }) },
        { kind = "cast", color = { 1, 1, 1 }, pats = pats({ "SPELL_CAST_TIME_SEC", "SPELL_CAST_TIME_MIN", "SPELL_CAST_TIME_INSTANT", "SPELL_CAST_TIME_INSTANT_NO_MANA", "SPELL_CAST_CHANNELED" }) },
        { kind = "range", color = { 0.7, 0.7, 0.7 }, pats = pats({ "SPELL_RANGE", "SPELL_RANGE_AREA", "SPELL_RANGE_MELEE", "MELEE_RANGE" }) },
    }
    return stripKinds
end

local function stripColor(text)
    for _, k in ipairs(stripPatterns()) do
        for _, p in ipairs(k.pats) do
            if text:match(p) then return k.color end
        end
    end
end

local WHITE, DIM = { 1, 1, 1 }, { 0.62, 0.62, 0.62 }
local SEP = {}          -- marker in the planned layout: "a separator goes here"

--- How long a line is, for the "short enough to be a subtitle" rule: bytes, except that a Cyrillic letter (two bytes)
-- counts once.
local function lineLength(text)
    local _, cyrillic = text:gsub("[\208\209][\128-\191]", "")
    return #text - cyrillic
end

-- Reserve a cell for protected text without comparing, measuring or colouring it. Only the
-- renderer uses the original value, passing it directly to the corresponding FontString.
local function displayLine(l)
    if not (issecret(l.leftText) or issecret(l.rightText) or issecret(l.wrapText)) then return l end
    return { leftText = issecret(l.leftText) and " " or l.leftText,
             rightText = issecret(l.rightText) and " " or l.rightText,
             wrapText = issecret(l.wrapText) or l.wrapText,
             leftColor = l.leftColor, rightColor = l.rightColor, original = l }
end

--- Build the new layout for a spell tooltip, or nil to leave the tooltip alone.
function Pretty.PlanSpell(lines, spellID)
    if type(lines) ~= "table" or #lines < 2 then return nil end
    local plan = { strip = {}, desc = {}, extra = {} }
    local inStrip, seenDesc = true, false
    for i, line in ipairs(lines) do
        local l = displayLine(line)
        if l.leftText ~= nil and not plainString(l.leftText) then return nil end
        if l.rightText ~= nil and not plainString(l.rightText) then return nil end
        local text = l.leftText or ""
        if i == 1 then
            plan.header = l
        elseif inStrip and not l.wrapText and (l.rightText and l.rightText ~= "" or stripColor(text) or lineLength(text) <= 40) then
            plan.strip[#plan.strip + 1] = l
        elseif l.wrapText and (not l.rightText or l.rightText == "") and not (seenDesc and #plan.extra > 0) then
            inStrip = false
            plan.desc[#plan.desc + 1] = l; seenDesc = true
        else
            inStrip = false
            plan.extra[#plan.extra + 1] = l
        end
    end
    if #plan.desc == 0 then return nil end
    local sdata = not issecret(spellID) and DT.spells[spellID]
    plan.school = sdata and sdata.sc or nil
    return plan
end

--- Width (in pixels) the tooltip should have for a description of `chars` characters at text size `size`
-- (nil / 0 = the game's 12). A short description stays compact, a long one gets wider instead of taller:
-- the width follows the square root of the text's area, clamped to a sensible range.
function Pretty.WidthFor(chars, size)
    local s = ((size and size > 0) and size or 12) / 12
    local area = (chars or 0) * (6.6 * s) * (14.4 * s)       -- characters x average glyph width x line height
    local w = math.sqrt(area * 3.2)                           -- about three times wider than tall
    return math.floor(math.max(260 * s, math.min(w, 480 * s)) + 0.5)
end

local function colourOf(c, default)
    if not issecret(c) and type(c) == "table" and not (issecret(c.r) or issecret(c.g) or issecret(c.b)) and c.r then
        return c.r, c.g, c.b
    end
    return default[1], default[2], default[3]
end

local function originalRow(l)
    local r, g, b = colourOf(l.leftColor, WHITE)
    local rr, rg, rb = colourOf(l.rightColor, WHITE)
    return { l.leftText or "", (l.rightText ~= "" and l.rightText) or nil, r, g, b, rr, rg, rb, l.wrapText, original = l.original }
end

--- Replace the tooltip's lines with the planned layout.
function Pretty.RestyleSpell(tt, data, cfg)
    if not data or not data.lines then return end
    local plan = Pretty.PlanSpell(data.lines, data.id)
    if not plan then return end

    local theme = DT.Sections.Theme(DT.db.theme)
    local dim, numColour = DIM, "|cff" .. theme.num
    local out = {}      -- {text, right, r,g,b, rr,gg,bb, wrap}
    local sc = schoolColor(plan.school, DT.Sections.Palette(DT.db.theme))

    -- header
    local h = plan.header
    local rank = h.rightText
    out[#out + 1] = { h.leftText or "", rank and rank ~= "" and rank or nil, sc[1], sc[2], sc[3], dim[1], dim[2], dim[3], original = h.original }

    -- strip: cost / range, cast / cooldown ... Each row has a left and a right cell so the values sit at
    -- opposite edges of the (wide) tooltip instead of being glued together. The game already pairs them;
    -- lone cells on consecutive lines are paired up here.
    local function cell(t)
        if not t or t == "" then return nil end
        return hex(stripColor(t) or WHITE) .. t .. "|r"
    end
    local pending
    local function row(a, b)
        out[#out + 1] = { a, b, 1, 1, 1, 1, 1, 1, true }
    end
    for _, l in ipairs(plan.strip) do
        local a, b = cell(l.leftText), cell(l.rightText)
        if l.original then
            if pending then row(pending); pending = nil end
            local entry = originalRow(l)
            if not issecret(l.original.leftText) then entry[1] = a or "" end
            if not issecret(l.original.rightText) then entry[2] = b end
            out[#out + 1] = entry
        elseif a and b then
            if pending then row(pending); pending = nil end
            row(a, b)
        elseif a or b then
            if pending then row(pending, a or b); pending = nil else pending = a or b end
        end
    end
    if pending then row(pending) end

    -- description, one sentence per line (unless switched off), numbers highlighted (see highlightNumbers)
    out[#out + 1] = SEP
    local perSentence = DT.db.sentenceLines
    for _, l in ipairs(plan.desc) do
        if l.original then
            out[#out + 1] = originalRow(l)
        elseif perSentence then
            for _, s in ipairs(splitSentences(l.leftText or "")) do
                out[#out + 1] = { highlightNumbers(s, numColour, plan.school, theme.schools), nil, 0.88, 0.88, 0.88, nil, nil, nil, true }
            end
        else
            out[#out + 1] = { highlightNumbers(l.leftText or "", numColour, plan.school, theme.schools), nil, 0.88, 0.88, 0.88, nil, nil, nil, true }
        end
    end

    -- everything we did not recognise stays, below
    if #plan.extra > 0 then out[#out + 1] = SEP end
    for _, l in ipairs(plan.extra) do
        out[#out + 1] = originalRow(l)
    end

    local function emit(list)
        tt:ClearLines()
        if DT.Tooltip then DT.Tooltip.ResetDecor(tt) end
        for _, e in ipairs(list) do
            if e == SEP then
                if DT.Tooltip then DT.Tooltip.AddSeparator(tt, cfg) end
            elseif e[2] then tt:AddDoubleLine(e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8])
            else tt:AddLine(e[1], e[3], e[4], e[5], e[9]) end
            if e.original then
                local prefix, i = tt:GetName() .. "Text", tt:NumLines()
                if issecret(e.original.leftText) then _G[prefix .. "Left" .. i]:SetText(e.original.leftText) end
                if issecret(e.original.rightText) then _G[prefix .. "Right" .. i]:SetText(e.original.rightText) end
            end
        end
    end
    local emitted = pcall(emit, out)
    if emitted then
        local chars = 0
        for _, l in ipairs(plan.desc) do chars = chars + #(l.leftText or "") end
        if DT.Tooltip then DT.Tooltip.SetMinWidth(tt, Pretty.WidthFor(chars, tonumber(cfg and cfg.textSize))) end
    end
    if not emitted then
        -- put the game's own lines back (data.lines is untouched by ClearLines, so rebuild from it only now)
        local snapshot = {}
        for i, l in ipairs(data.lines) do
            snapshot[i] = originalRow(displayLine(l))
        end
        pcall(emit, snapshot)
    end
end

-- ---------------------------------------------------------------------------------------------
-- Buffs, items, units: in place
-- ---------------------------------------------------------------------------------------------
local function leftLine(tt, i)
    local name = tt:GetName()
    return name and _G[name .. "TextLeft" .. i]
end

local function eachLine(tt, fn)
    for i = 1, tt:NumLines() do
        local fs = leftLine(tt, i)
        if fs then
            local text = fs:GetText()
            if plainString(text) and text ~= "" then fn(i, fs, text) end
        end
    end
end

Pretty.eachLine = eachLine

local AURA_TYPES = { { "DEBUFF_TYPE_MAGIC", { 0.2, 0.6, 1.0 } }, { "DEBUFF_TYPE_CURSE", { 0.6, 0.0, 1.0 } },
                     { "DEBUFF_TYPE_DISEASE", { 0.6, 0.4, 0.0 } }, { "DEBUFF_TYPE_POISON", { 0.0, 0.6, 0.0 } } }

local separateName   -- below

--- Buffs and debuffs: the dispel type in its colour, and the rule under the name when the kind has one.
function Pretty.RestyleAura(tt, data, cfg)
    local types = AURA_TYPES
    eachLine(tt, function(i, fs, text)
        if i > 1 then
            for _, t in ipairs(types) do
                local word = _G[t[1]]
                if word and text == word then fs:SetTextColor(t[2][1], t[2][2], t[2][3]) return end
            end
        end
    end)
    if cfg and DT.Tooltip and DT.Tooltip.StyleName(cfg.separator) then separateName(tt, data, cfg) end
end

--- Items: the stat lines in the theme's colours, long bonus sentences shortened (ItemStats.lua), then the kind's font
-- and sizes. Nothing is rebuilt: a vendor price or a socket stays where the game put it.
local function restyleItem(tt, data)
    local cfg = Types.Active("item")
    if not cfg then return end
    DT.Tooltip.Hook(tt)
    DT.Tooltip.ResetDecor(tt)
    if cfg.shortenStats and DT.ItemStats and DT.ItemStats.Apply(tt, eachLine) > 0 then
        DT.Tooltip.Track(tt)
        pcall(tt.Show, tt)                                   -- the lines got shorter or taller: lay out again
    end
    local recoloured = false
    eachLine(tt, function(i, fs, text)
        if i > 1 and not text:find("|c", 1, true)
            and not (DT.ItemStats and DT.ItemStats.KeepsGameColour(fs, text)) then
            local c = statColor(text)
            if c then fs:SetTextColor(c[1], c[2], c[3]); recoloured = true end
        end
    end)
    if recoloured then DT.Tooltip.Track(tt) end
    DT.Tooltip.StyleKind(tt, "item")
end

local function rightLine(tt, i)
    local name = tt:GetName()
    return name and _G[name .. "TextRight" .. i]
end

local function textColour(fs)
    local ok, r, g, b = pcall(fs.GetTextColor, fs)
    if ok and type(r) == "number" and type(g) == "number" and type(b) == "number" then
        if issecret(r) or issecret(g) or issecret(b) then return nil end     -- hidden from addons: not ours to copy
        return r, g, b
    end
    return 1, 1, 1
end

--- Player tooltip: the name, a separator right under it, then the game's other lines as they were.
-- The lines are read back from the tooltip's own font strings (so whatever another addon changed stays) and
-- put again after a ClearLines, like the spell layout. Returns false (tooltip untouched) when a line is hidden
-- from addons or one is missing.
function separateName(tt, data, cfg)
    local n = tt:NumLines()
    if n < 2 then return false end
    local snapshot = {}
    for i = 1, n do
        local l, r = leftLine(tt, i), rightLine(tt, i)
        if not l then return false end
        local lt, rt = l:GetText(), r and r:GetText()
        if issecret(lt) or issecret(rt) then return false end
        if (lt ~= nil and not plainString(lt)) or (rt ~= nil and not plainString(rt)) then return false end
        local lr, lg, lb = textColour(l)
        local rr, rg, rb = 1, 1, 1
        if r then rr, rg, rb = textColour(r) end
        if not lr or not rr then return false end             -- a colour the game hides: the tooltip stays as it is
        local src = data and type(data.lines) == "table" and #data.lines == n and data.lines[i]
        local wrap = src and src.wrapText
        if issecret(wrap) then return false end
        snapshot[i] = { lt or "", (rt and rt ~= "") and rt or nil, lr, lg, lb, rr, rg, rb, wrap or nil }
    end
    local function emit(withSeparator)
        tt:ClearLines()
        if DT.Tooltip then DT.Tooltip.ResetDecor(tt) end
        for i, e in ipairs(snapshot) do
            if e[2] then tt:AddDoubleLine(e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8])
            else tt:AddLine(e[1], e[3], e[4], e[5], e[9]) end
            if i == 1 and withSeparator then DT.Tooltip.AddSeparator(tt, cfg) end
        end
    end
    if pcall(emit, true) then
        tt.__dtShown = true
        return true
    end
    pcall(emit, false)                                   -- put the game's own lines back
    return false
end

local function sameGUID(unit, guid)
    local ok, g = pcall(UnitGUID, unit)
    return ok and plainString(g) and g == guid
end

--- The unit a tooltip is about. The mouseover token can still be the previous unit (and is not the unit at all when
-- the tooltip comes from a unit frame or a nameplate), so the tooltip's own unit comes first, then the data's GUID.
local function unitFor(tt, guid)
    if not plainString(guid) then guid = nil end
    local ok, _, unit = pcall(tt.GetUnit, tt)
    if ok and plainString(unit) and UnitExists(unit) and (not guid or sameGUID(unit, guid)) then return unit end
    if guid and UnitTokenFromGUID then
        local ok2, token = pcall(UnitTokenFromGUID, guid)
        if ok2 and plainString(token) and UnitExists(token) then return token end
    end
    if UnitExists("mouseover") and (not guid or sameGUID("mouseover", guid)) then return "mouseover" end
end

local levelPattern
local function restyleUnit(tt, data)
    if tt ~= GameTooltip then return end
    local unit = unitFor(tt, data and data.guid)
    if not unit then return end
    local first = leftLine(tt, 1)
    if not first then return end

    local isPlayer = UnitIsPlayer(unit)
    if issecret(isPlayer) then return end
    local kind = isPlayer and "player" or "npc"
    local cfg = Types.Active(kind)                                          -- players and NPCs have their own settings
    if not cfg then return end
    local Tip = DT.Tooltip
    if Tip then
        Tip.Track(tt)
        Tip.ResetDecor(tt)                               -- start clean even if the game did not clear the tooltip
        if Tip.StyleName(cfg.separator) then separateName(tt, data, cfg) end
        first = leftLine(tt, 1)
    end

    if isPlayer then
        local _, class = UnitClass(unit)
        local col = not issecret(class) and class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        if col then first:SetTextColor(col.r, col.g, col.b) end
        local guild = GetGuildInfo(unit)
        if plainString(guild) and guild then
            eachLine(tt, function(i, fs, text) if i > 1 and text == guild then fs:SetTextColor(0.55, 0.85, 1.0) end end)
        end
    else
        local reaction = UnitReaction(unit, "player")
        local col = not issecret(reaction) and reaction and FACTION_BAR_COLORS and FACTION_BAR_COLORS[reaction]
        if col then first:SetTextColor(col.r, col.g, col.b) end
    end

    levelPattern = levelPattern or formatToPattern(TOOLTIP_UNIT_LEVEL or "Level %s")
    local level = UnitLevel(unit)
    if type(level) == "number" and not issecret(level) then
        local c = (level and level > 0) and GetQuestDifficultyColor and GetQuestDifficultyColor(level)
        if c then
            eachLine(tt, function(i, fs, text)
                if i > 1 and i < 6 and levelPattern and text:match(levelPattern) then fs:SetTextColor(c.r, c.g, c.b) end
            end)
        end
    end

    -- the font, sizes and separator settings (a last pass over every line)
    if Tip then Tip.StyleKind(tt, kind) end
end

--- World objects (ore, herbs, chests ...): the rule under the name, then the kind's font and sizes.
local function restyleObject(tt, data)
    local cfg = Types.Active("object")
    if not cfg or not DT.Tooltip then return end
    DT.Tooltip.Hook(tt)
    DT.Tooltip.ResetDecor(tt)
    if DT.Tooltip.StyleName(cfg.separator) then separateName(tt, data, cfg) end
    DT.Tooltip.StyleKind(tt, "object")
end

--- Every other kind of tooltip (currencies, quests, mounts and pets, the minimap ...): font and sizes only.
local function restyleOther(tt, data)
    local kind = Types.KindOfData(data)
    local cfg = Types.Active(kind)
    if not cfg or not DT.Tooltip then return end
    DT.Tooltip.Hook(tt)
    DT.Tooltip.ResetDecor(tt)
    DT.Tooltip.StyleKind(tt, kind)
end

-- ---------------------------------------------------------------------------------------------
-- Install
-- ---------------------------------------------------------------------------------------------
local installed = false
function Pretty.Install()
    if installed then return end
    if not (TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType) then return end
    installed = true
    local T = Enum.TooltipDataType
    local function guard(fn, kindOf)
        local function run(tt, data)
            local db = DT.db
            if not db or not db.enabled then return end
            if not (tt == GameTooltip or tt == ItemRefTooltip or Types.Supports(tt)) then return end
            tt.__dtPlain = nil
            if DT.Bypassed() then
                DT.Tooltip.Track(tt)
                if not DT.Tooltip.Appended(tt) then DT.Tooltip.ResetDecor(tt) end
            else
                fn(tt, data)
            end
        end
        return function(tt, data)
            local ok, err = pcall(run, tt, data)
            if not ok then DT.ReportError(kindOf or "tooltip", err) end
        end
    end
    -- the kinds with something of their own to do (spells and buffs are in Tooltip.lua)
    local handled = {}
    local function on(dataType, fn, kindOf)
        if dataType ~= nil then
            handled[dataType] = true
            TooltipDataProcessor.AddTooltipPostCall(dataType, guard(fn, kindOf))
        end
    end
    on(T.Item, restyleItem, "item")
    on(T.Unit, restyleUnit, "unit")
    on(T.Object, restyleObject, "object")
    for _, dataType in ipairs({ T.Spell, T.UnitAura, T.Macro }) do handled[dataType] = true end   -- (Tooltip.lua)

    -- everything else the game describes with data: the font and sizes of its kind
    local styleOther = guard(restyleOther, "other")
    Pretty.StyleOther = styleOther      -- (a macro that names no spell is styled like the rest, from Tooltip.lua)
    local function other(tt, data)
        if type(data) == "table" and not issecret(data.type) and not handled[data.type] then styleOther(tt, data) end
    end
    if TooltipDataProcessor.AllTypes ~= nil then
        TooltipDataProcessor.AddTooltipPostCall(TooltipDataProcessor.AllTypes, other)
    else
        for _, value in pairs(T) do
            if not handled[value] then TooltipDataProcessor.AddTooltipPostCall(value, other) end
        end
    end
end
