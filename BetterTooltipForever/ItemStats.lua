-- Better Tooltip Forever: short item stat lines (the method PrettyTooltip uses, written for this addon).
--
-- The game words an item's bonuses as long sentences:
--     "Equip: Increases damage done by Shadow spells and effects by up to 30."
-- This module recognises those sentences and prints them the way the game prints a plain stat:
--     "+30 Shadow Damage"
--
-- Nothing is hard-coded in English. The sentences are built from the client's own strings
-- (TOOLTIP_ITEM_STAT_<STAT>_INCREASE / _DECREASE and ITEM_MOD_<STAT>), turned into Lua patterns, and the
-- names come from ITEM_MOD_<STAT>_SHORT, so it works in every language the client has. A sentence the
-- client does not have a string for is simply left as the game wrote it.
--
-- Three kinds of line are rewritten:
--  * "Equip: <sentence>"          -> one "+N Name" per stat, each on its own line.
--  * "Use: <sentence> <duration>" -> "Use: +N Name <duration>" (elixirs, flasks, potions ...). The tail after
--    the sentence is kept only when it is a single clause with one number (a duration); anything longer or
--    compound is left alone, so no effect is ever half-rewritten.
--  * Flat bonuses against creature types, on "Equip:", "Use:" and set bonus lines ("Set:", "(3) Set:"): the
--    standard sentences above plus the item texts the client has no string for (DT.creatureWordings, see
--    Locales/). Whole further sentences after the bonus are kept. Set bonuses about anything else stay as they are.
-- Every name shown is a string of the client: where it has none, or a wrong one, the line stays as the game wrote it.
local _, DT = ...
local ItemStats = {}
DT.ItemStats = ItemStats

-- ---------------------------------------------------------------------------------------------
-- Colours
-- ---------------------------------------------------------------------------------------------
local CATEGORY_COLORS = {
    magic   = { 0.78, 0.66, 0.99 },
    healing = { 0.54, 0.85, 0.61 },
    attack  = { 0.98, 0.64, 0.40 },
    defense = { 0.65, 0.76, 0.87 },
    mana    = { 0.62, 0.72, 1.00 },
    primary = { 0.91, 0.87, 0.77 },
}
local NEGATIVE = { 0.96, 0.43, 0.40 }
-- School bit masks (the same ones the school palettes of Sections.lua are keyed by).
local SCHOOLS = { { "HOLY", 2 }, { "FIRE", 4 }, { "NATURE", 8 }, { "FROST", 16 }, { "SHADOW", 32 }, { "ARCANE", 64 } }
local CREATURES = { "BEAST", "DEMON", "DRAGONKIN", "ELEMENTAL", "GIANT", "HUMANOID", "MECHANICAL", "UNDEAD" }

local function colorOf(cat, school)
    local c = school and DT.Sections and DT.Sections.Palette(DT.db and DT.db.theme)[school]
    if c then return c end
    return CATEGORY_COLORS[cat] or CATEGORY_COLORS.magic
end

local function hex(c) return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) end

--- Did the player ask for shortened lines in the game's own colour (Items > Colour of shortened lines)?
local function gameColours()
    local types = DT.db and DT.db.types
    return types ~= nil and types.item ~= nil and types.item.shortenColors == "game"
end

-- The font strings left in the game's colour, with the text we wrote on them: nothing else may repaint those.
local inGameColour = setmetatable({}, { __mode = "k" })

--- Is this font string showing a short line that keeps the game's colour?
function ItemStats.KeepsGameColour(fs, text) return gameColours() and inGameColour[fs] == text end

-- ---------------------------------------------------------------------------------------------
-- Reading the game's sentences
-- ---------------------------------------------------------------------------------------------
-- A number is read as "digits, a separator, digits" (1.5, 1,200) or as plain digits, tried in that order. It
-- can therefore never end on a separator: the comma of "by up to 36, and heals you" is not part of the amount.
local NUMBERS = { "(%d+[%.,]%d+)", "(%d+)" }

--- Text without colour codes, with no-break spaces as spaces, and trimmed. Case is kept.
local function clean(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("\194\160", " "):gsub("\226\128\175", " ")
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

--- Text as the sentences are compared: clean, lower case (which keeps its length), and optionally without
-- its final period.
local function normalise(text, keepPeriod)
    text = clean(text):lower()
    if not keepPeriod then text = text:gsub("%.$", "") end
    return text
end

local function escape(text) return (text:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end

--- A game format string ("... by up to %1$d.") as Lua patterns that read the text printed from it.
-- `order[k]` is the argument the k-th capture holds. Every directive is an amount (the game uses %d, %s and
-- %.1f for them). Returns nil for grammar this module does not read, so such a sentence is never matched
-- wrongly: %c, and every |escape except |4plural;.
local function bodiesOf(text)
    local bodies, order = { "" }, {}
    local function append(choices)
        local grown = {}
        for _, body in ipairs(bodies) do
            for _, choice in ipairs(choices) do grown[#grown + 1] = body .. choice end
        end
        if #grown > 8 then return false end
        bodies = grown
        return true
    end
    local pos = 1
    while pos <= #text do
        local ch = text:sub(pos, pos)
        if ch == "%" then
            if text:sub(pos + 1, pos + 1) == "%" then
                append({ "%%" })
                pos = pos + 2
            else
                local _, stop, index, conv = text:find("^%%(%d*)%$?[%-%+ #0]*%d*%.?%d*([cdsfgxXiu])", pos)
                if not stop or conv == "c" then return nil end
                order[#order + 1] = tonumber(index) or #order + 1
                if not append(NUMBERS) then return nil end
                pos = stop + 1
            end
        elseif ch == "|" then
            local _, stop, forms = text:find("^|4([^;]*);", pos)
            if not stop then return nil end
            local choices = {}
            for form in (forms .. ":"):gmatch("(.-):") do choices[#choices + 1] = escape(form) end
            if not append(choices) then return nil end
            pos = stop + 1
        else
            local stop = (text:find("[%%|]", pos + 1) or #text + 1) - 1
            append({ escape(text:sub(pos, stop)) })
            pos = stop + 1
        end
    end
    if #order == 0 then return nil end
    return bodies, order
end

--- A game format string as Lua patterns:
--   exact  - the whole line (final period optional),
--   tailB  - the sentence without its final period, then whatever follows,
--   tailA  - the same keeping the sentence's period, only when it has one. Spanish writes "30 p." (points),
--            whose period belongs to the sentence, so that reading is tried first.
local function compile(format)
    if type(format) ~= "string" or format == "" then return nil end
    local stripped = normalise(format)
    local bodies, order = bodiesOf(stripped)
    if not bodies then return nil end
    local function wrap(list, tail)
        local out = {}
        for i, body in ipairs(list) do out[i] = "^" .. body .. (tail and "(.*)$" or "$") end
        return out
    end
    local compiled = { exact = wrap(bodies, false), tailB = wrap(bodies, true), order = order,
                       opening = bodies[1]:match("^[^%%%(]*") }
    local kept = normalise(format, true)
    if kept ~= stripped then
        local keptBodies = bodiesOf(kept)
        if keptBodies then compiled.tailA = wrap(keptBodies, true) end
    end
    return compiled
end

-- ---------------------------------------------------------------------------------------------
-- The table of sentences. Each row: the TOOLTIP_ITEM_STAT_<key> family, and what its arguments are.
--   stats = { { name = "<ITEM_MOD_xxx_SHORT without _SHORT>", cat = ..., school = mask, pct = bool }, ... }
-- one entry per argument of the sentence, in order. The _INCREASE form has sign "+", _DECREASE "-".
-- ---------------------------------------------------------------------------------------------
local FAMILY = {
    { "SPELL_POWER", { { name = "SPELL_POWER", cat = "magic" } } },
    { "SPELL_DAMAGE", { { name = "SPELL_DAMAGE_DONE", cat = "magic" } } },
    { "SPELL_HEALING", { { name = "SPELL_HEALING_DONE", cat = "healing" } } },
    { "SPELL_PENETRATION", { { name = "SPELL_PENETRATION", cat = "magic" } } },
    { "ATTACK_POWER", { { name = "ATTACK_POWER", cat = "attack" } } },
    { "RANGED_ATTACK_POWER", { { name = "RANGED_ATTACK_POWER", cat = "attack" } } },
    { "ARMOR_PENETRATION", { { name = "ARMOR_PENETRATION_RATING", cat = "attack" } } },
    { "HIT_PERCENT", { { name = "HIT_RATING", cat = "attack", pct = true } } },
    { "CRIT_PERCENT", { { name = "CRIT_RATING", cat = "attack", pct = true } } },
    { "HASTE_PCT", { { name = "HASTE_RATING", cat = "attack", pct = true } } },
    { "DODGE_PCT", { { name = "DODGE_RATING", cat = "defense", pct = true } } },
    { "PARRY_PCT", { { name = "PARRY_RATING", cat = "defense", pct = true } } },
    { "BLOCK_CHANCE", { { name = "BLOCK_RATING", cat = "defense", pct = true } } },
    { "BLOCK_VALUE", { { name = "BLOCK_VALUE", cat = "defense" } } },
    { "DEFENSE", { { name = "DEFENSE_SKILL_RATING", cat = "defense" } } },
    { "MANA_REGEN", { { name = "POWER_REGEN0", cat = "mana" } } },
    { "HEALTH_REGEN", { { name = "HEALTH_REGEN", cat = "healing" } } },
}
for _, s in ipairs(SCHOOLS) do
    FAMILY[#FAMILY + 1] = { s[1] .. "_DAMAGE", { { name = s[1] .. "_DAMAGE_DONE", school = s[2] } } }
    FAMILY[#FAMILY + 1] = { s[1] .. "_PENETRATION", { { name = s[1] .. "_PENETRATION", school = s[2] } } }
end
for _, c in ipairs(CREATURES) do
    FAMILY[#FAMILY + 1] = { "SD_VS_" .. c, { { name = "SPELL_DAMAGE_VS_" .. c, cat = "magic" } } }
    FAMILY[#FAMILY + 1] = { "AP_VS_" .. c, { { name = "ATTACK_POWER_VS_" .. c, cat = "attack" } } }
end
-- "Increases healing done by up to %1$d and damage done by up to %2$d ...": four sign combinations.
for _, a in ipairs({ "INCREASE", "DECREASE" }) do
    for _, b in ipairs({ "INCREASE", "DECREASE" }) do
        FAMILY[#FAMILY + 1] = { "SPELL_HEALING_" .. a .. "_DAMAGE", { { name = "SPELL_HEALING_DONE", cat = "healing", sign = a },
            { name = "SPELL_DAMAGE_DONE", cat = "magic", sign = b } }, whole = "SPELL_HEALING_" .. a .. "_DAMAGE_" .. b }
    end
end

-- Sentences of the form ITEM_MOD_<key> ("Increases spell power by %s."), the way older items word them.
-- Name is ITEM_MOD_<key>_SHORT unless a row says otherwise.
local MODS = {
    { "SPELL_POWER", "magic" }, { "SPELL_DAMAGE_DONE", "magic" }, { "SPELL_HEALING_DONE", "healing" },
    { "SPELL_PENETRATION", "magic" }, { "ATTACK_POWER", "attack" }, { "RANGED_ATTACK_POWER", "attack" },
    { "HIT_RATING", "attack" }, { "CRIT_RATING", "attack" }, { "HASTE_RATING", "attack" },
    { "EXPERTISE_RATING", "attack" }, { "HIT_SPELL_RATING", "magic" }, { "CRIT_SPELL_RATING", "magic" },
    { "DODGE_RATING", "defense" }, { "PARRY_RATING", "defense" }, { "BLOCK_RATING", "defense" },
    { "BLOCK_VALUE", "defense" }, { "DEFENSE_SKILL_RATING", "defense" }, { "RESILIENCE_RATING", "defense" },
    { "EXTRA_ARMOR", "defense" },
    { "MANA_REGENERATION", "mana", name = "POWER_REGEN0" }, { "HEALTH_REGEN", "healing" },
}
for _, s in ipairs(SCHOOLS) do MODS[#MODS + 1] = { s[1] .. "_DAMAGE_DONE", nil, school = s[2] } end

-- The stats a locale's own wordings (DT.itemWordings, see Locales/) can name: every single-stat row of FAMILY by
-- its key, plus the plain attributes and armor that consumables raise.
local WORDING_STATS = {}
for _, row in ipairs(FAMILY) do
    if not row.whole and #row[2] == 1 then WORDING_STATS[row[1]] = row[2][1] end
end
for _, name in ipairs({ "STRENGTH", "AGILITY", "STAMINA", "INTELLECT", "SPIRIT" }) do
    WORDING_STATS[name] = { name = name, cat = "primary" }
end
WORDING_STATS.ARMOR = { global = "ARMOR", cat = "defense" }       -- the game's word for armor (ARMOR)

-- ---------------------------------------------------------------------------------------------
-- Building the rules (lazily: the client's strings exist by the time a tooltip is shown)
-- ---------------------------------------------------------------------------------------------
local EQUIP_RULES, USE_RULES      -- lists of { compiled, stats = { argument -> stat }, opening }
local CREATURE_RULES              -- the same: bonuses against creature types, written without a label
local equipLabel, useLabel, labelNorm
local equipLabels                 -- every normalised wording of "Equip:" the client uses
local setLabels                   -- { { pattern, active = bool }, ... }

local function G(name) return _G[name] end

--- The stat table of one rule, or nil when the client has no name for it (the rule is then not used).
local function resolve(stat, sign)
    local name
    if stat.global then name = G(stat.global) else name = G("ITEM_MOD_" .. stat.name .. "_SHORT") end
    if type(name) ~= "string" or name == "" then return nil end
    -- DT.wrongStatNames: a name the language file knows the client gets wrong; shown as it is, it would name another stat
    if DT.wrongStatNames and DT.wrongStatNames[stat.name] == name then return nil end
    return { name = name, key = stat.global or stat.name, sign = stat.sign and (stat.sign == "DECREASE" and "-" or "+") or sign,
             cat = stat.cat, school = stat.school, pct = stat.pct }
end

local function addRule(list, format, stats)
    local compiled = compile(format)
    if not compiled or #compiled.order ~= #stats then return end
    local seen = {}
    for _, arg in ipairs(compiled.order) do
        if not stats[arg] or seen[arg] then return end
        seen[arg] = true
    end
    local rule = { compiled = compiled, stats = stats, opening = compiled.opening or "" }
    list[#list + 1] = rule
    return rule
end

--- The client's set bonus format ("(%d) Set: %s") as a pattern for the label of a normalised line.
local function setPattern(format)
    if type(format) ~= "string" then return nil end
    local label = format:match("^(.-)%%s$")
    if not label or label == "" then return nil end
    -- "(%d |4предмет:предмета:предметов;)": the line may hold the plural escape or the form the game picked
    label = label:gsub("|4[^;]*;", "\1")
    return "^" .. escape(normalise(label, true)):gsub("%%%%d", "%%d+"):gsub("\1", "[^:]-")
end

--- One row of DT.creatureWordings: { sentence, { stat, ... } }. A stat is the name of an ITEM_MOD_<name>_SHORT
-- string of the client.
local function addWording(row)
    local list = {}
    for i, name in ipairs(row[2]) do
        list[i] = resolve({ name = name, cat = name:find("^ATTACK_POWER") and "attack" or "magic" }, "+")
        if not list[i] then return end
    end
    addRule(CREATURE_RULES, row[1], list)
end

local function build()
    if EQUIP_RULES then return end
    EQUIP_RULES, USE_RULES, CREATURE_RULES, setLabels, equipLabels = {}, {}, {}, {}, {}
    local function safely(fn, ...) pcall(fn, ...) end
    equipLabel, useLabel = G("ITEM_SPELL_TRIGGER_ONEQUIP"), G("ITEM_SPELL_TRIGGER_ONUSE")
    if type(equipLabel) ~= "string" or equipLabel == "" then return end
    labelNorm = { equip = normalise(equipLabel), use = type(useLabel) == "string" and normalise(useLabel) or nil }
    for _, key in ipairs({ "ITEM_SET_BONUS", "ITEM_SET_BONUS_GRAY" }) do
        local pattern = setPattern(G(key))
        if pattern then setLabels[#setLabels + 1] = { pattern = pattern, active = key == "ITEM_SET_BONUS" } end
    end

    -- The "Equip:" wording of a sentence is the client's trigger label, or the one the sentence itself opens with:
    -- frFR writes "Equipé :" in the label and "Équipé :" in the sentences, ptBR "Equipado:" and "Equipar:".
    local seen = {}
    local function addLabel(label)
        local norm = normalise(label, true)
        if norm ~= "" and not seen[norm] then seen[norm] = true; equipLabels[#equipLabels + 1] = norm end
    end
    addLabel(equipLabel)
    --- The sentence without its "Equip:" label, or nil when it opens with none.
    local function unlabelled(sentence)
        if type(sentence) ~= "string" then return nil end
        local label = sentence:sub(1, #equipLabel) == equipLabel and equipLabel or sentence:match("^[^:%%%.]-:")
        if not label then return nil end
        addLabel(label)
        return (sentence:sub(#label + 1):gsub("^%s+", ""))
    end

    local function both(sentenceWithLabel, stats)
        local body = unlabelled(sentenceWithLabel)
        if not body then return end
        addRule(EQUIP_RULES, body, stats)                    -- the label is taken off the line before matching
        addRule(USE_RULES, body, stats)
    end

    local function addFamily(global, defs, sign)
        local list = {}
        for i, def in ipairs(defs) do
            list[i] = resolve(def, sign)
            if not list[i] then return end                  -- the client has no name for it: skip the rule
        end
        both(G(global), list)
    end
    for _, row in ipairs(FAMILY) do
        if row.whole then                                    -- combined rows carry their own signs
            safely(addFamily, "TOOLTIP_ITEM_STAT_" .. row.whole, row[2], "+")
        else
            safely(addFamily, "TOOLTIP_ITEM_STAT_" .. row[1] .. "_INCREASE", row[2], "+")
            safely(addFamily, "TOOLTIP_ITEM_STAT_" .. row[1] .. "_DECREASE", row[2], "-")
        end
    end

    for _, row in ipairs(MODS) do
        safely(function()
            local sentence = G("ITEM_MOD_" .. row[1])
            local stat = resolve({ name = row.name or row[1], cat = row[2], school = row.school }, "+")
            if type(sentence) == "string" and stat then
                addRule(EQUIP_RULES, sentence, { stat })
                addRule(USE_RULES, sentence, { stat })
            end
        end)
    end

    -- Bonuses against creature types: the client's standard sentences, then the language file's wordings.
    for _, c in ipairs(CREATURES) do
        for _, kind in ipairs({ { "SD", "SPELL_DAMAGE_VS_" }, { "AP", "ATTACK_POWER_VS_" } }) do
            for verb, sign in pairs({ INCREASE = "+", DECREASE = "-" }) do
                safely(function()
                    local body = unlabelled(G("TOOLTIP_ITEM_STAT_" .. kind[1] .. "_VS_" .. c .. "_" .. verb))
                    local stat = resolve({ name = kind[2] .. c, cat = kind[1] == "AP" and "attack" or "magic" }, sign)
                    if body and stat then addRule(CREATURE_RULES, body, { stat }) end
                end)
            end
        end
    end
    for _, row in ipairs(DT.creatureWordings or {}) do safely(addWording, row) end

    -- Wordings of consumables, which the game writes in each spell's own text and has no string for. They come
    -- from the client's language file ({ "Increases armor by %d", "ARMOR" }) and only apply to "Use:" lines.
    for _, wording in ipairs(DT.itemWordings or {}) do
        safely(function()
            local def = WORDING_STATS[wording[2]]
            local stat = def and resolve(def, "+")
            if stat then addRule(USE_RULES, wording[1], { stat }) end
        end)
    end
end

-- ---------------------------------------------------------------------------------------------
-- Matching and printing
-- ---------------------------------------------------------------------------------------------
--- "%1$c%2$s %3$s" filled with sign, amount and name (the client's own order, so languages that put the
-- name first keep doing so).
local function fill(format, ...)
    local args, n = { ... }, 0
    return (format:gsub("%%(%d*)%$?[%-%+ #0%.%d]*[cdsfgxXiu]", function(pos)
        n = n + 1
        return tostring(args[tonumber(pos) or n] or "")
    end))
end

local function capitalise(text) return (text:gsub("^%l", string.upper)) end

--- "2.0" -> "2", "1,50" -> "1.5": the game prints percentages with one decimal.
local function tidy(amount)
    if amount:find("[%.,]%d%d%d$") then return amount end  -- a thousands group must keep its separator
    amount = amount:gsub(",", "."):gsub("%.$", "")
    if amount:find(".", 1, true) then amount = amount:gsub("0+$", ""):gsub("%.$", "") end
    return amount
end

local function formatStat(stat, amount)
    local format = G("TOOLTIP_ITEM_STAT_FORMAT")
    if type(format) ~= "string" or not format:find("%%") then format = "%1$c%2$s %3$s" end
    local sign = stat.sign
    local value = stat.pct and (tidy(amount) .. "%") or amount
    local text = fill(format, sign, value, capitalise(stat.name))
    if gameColours() then return text end                -- no code of ours: the line keeps the colour the game gave it
    local c = sign == "-" and NEGATIVE or colorOf(stat.cat, stat.school)
    return hex(c) .. text .. "|r"
end

--- Is `tail` (what follows a recognised effect, lower case) something that can be kept as it is? It must
-- start with a space and its first sentence must be one short clause with at most one number and no
-- punctuation: "for 1 hr", "durante 1 h", "when consumed". Anything longer or compound ("..., and heals you
-- for 100", "... and damage done by ... up to 15 for 1 hr") is refused, so an effect is never half-rewritten.
-- Further sentences ("You can only have one flask at a time.") are kept untouched.
-- A language file can list the only clauses it accepts instead (DT.durationTails: Lua patterns, lower case). The rule
-- above leans on how English orders a sentence: in other languages "of the target", "and Spirit" or a loose unit word
-- follow the amount just as briefly, and would be left behind a short line that says something else.
local function acceptableTail(tail)
    if tail == "" then return true end
    if DT.durationTails then
        if tail == "." then return true end
        if tail:sub(1, 1) ~= " " then return false end
        for _, pattern in ipairs(DT.durationTails) do
            local _, stop = tail:find("^ " .. pattern)
            if stop and (stop == #tail or tail:sub(stop + 1, stop + 1) == ".") then return true end
        end
        return false
    end
    if tail:sub(1, 1) ~= " " then return false end
    local head = tail:match("^(.-)%.%s") or tail:gsub("%.$", "")
    if #head > 40 then return false end
    -- enUS and esES use this fallback. A second stat may fit in a short clause with just one number.
    if head:find("^%s*%d") or head:find("%f[%a]and%f[%A]") or head:find("%f[%a]y%f[%A]") then return false end
    head = head:gsub("%d[%.,]%d", "0")                   -- 1.5 is one number, not punctuation
    if head:find("[%.,;:!?]") or head:find("\194[\161\191]") then return false end   -- also the Spanish ¡ and ¿
    local _, numbers = head:gsub("%d+", "")
    return numbers <= 1
end

--- The amounts a rule found in the text, indexed by argument. In `tail` mode the sentence may be followed by
-- more words (kept by the caller): then the words after it come second, and a third result says whether the
-- sentence's own period was consumed. nil when the text is not this sentence.
local function matchRule(rule, text, tail)
    if text:sub(1, #rule.opening) ~= rule.opening then return nil end
    local count = #rule.compiled.order
    local function read(patterns, withPeriod)
        for _, pattern in ipairs(patterns) do
            local found = { text:match(pattern) }
            if found[1] and (not tail or acceptableTail(found[count + 1])) then
                local amounts = {}
                for k, arg in ipairs(rule.compiled.order) do amounts[arg] = found[k] end
                return amounts, found[count + 1], withPeriod
            end
        end
    end
    if not tail then return read(rule.compiled.exact, false) end
    local amounts, rest, withPeriod
    if rule.compiled.tailA then amounts, rest, withPeriod = read(rule.compiled.tailA, true) end
    if not amounts then amounts, rest, withPeriod = read(rule.compiled.tailB, false) end
    return amounts, rest, withPeriod
end

local function stats(rule, amounts, plain)
    local out = {}
    for k = 1, #rule.stats do
        out[k] = formatStat(rule.stats[k], amounts[k])
        if plain then out[k] = out[k]:gsub("^|c%x%x%x%x%x%x%x%x", ""):gsub("|r$", "") end
    end
    return out
end

--- Does this text start with a capital letter (the start of a new sentence)? ASCII and Latin-1 accented capitals.
local function startsSentence(text) return DT.StartsUpper(text:match("^%s*(.*)$")) end

--- A creature bonus in `body` (the normalised line after its label; `original` is the same words with their own
-- capitals). The sentence must be the whole line, or be followed by whole sentences, which are returned as the
-- second result exactly as the game wrote them (with their leading space).
local function matchCreature(body, original)
    for _, rule in ipairs(CREATURE_RULES) do
        local amounts = matchRule(rule, (body:gsub("%.$", "")), false)
        if amounts then return rule, "" , amounts end
        if rule.compiled.tailA and body:sub(1, #rule.opening) == rule.opening then
            local count = #rule.compiled.order
            for _, pattern in ipairs(rule.compiled.tailA) do
                local found = { body:match(pattern) }
                local tail = found[1] and found[count + 1]
                if tail and tail:sub(1, 1) == " " then
                    local after = original:sub(#original - #tail + 1)
                    if startsSentence(after) then
                        amounts = {}
                        for k, arg in ipairs(rule.compiled.order) do amounts[arg] = found[k] end
                        return rule, after, amounts
                    end
                end
            end
        end
    end
end

--- The line split at its label: the normalised words after it and the same words with their own capitals.
local function afterLabel(text, full, length)
    local body = full:sub(length + 1):gsub("^%s+", "")
    local original = clean(text)
    return body, original:sub(#original - #body + 1)
end

--- The "Equip:" wording this normalised line opens with, or nil.
local function equipLabelOf(line)
    for _, label in ipairs(equipLabels) do
        if line:sub(1, #label) == label then return label end
    end
end

local function rewriteCreature(text, full)
    -- "Equip:" - one stat per line, then any further sentence on its own line
    local equip = equipLabelOf(full)
    if equip then
        local rule, after, amounts = matchCreature(afterLabel(text, full, #equip))
        if not rule then return nil end
        local out = table.concat(stats(rule, amounts), "\n")
        if after ~= "" then out = out .. "\n" .. after:gsub("^%s+", "") end
        return out
    end
    -- "Use:" and the set bonuses keep their label, which says when the bonus applies
    local label, plain
    if labelNorm.use and full:sub(1, #labelNorm.use) == labelNorm.use then
        label = labelNorm.use
    else
        for _, set in ipairs(setLabels) do
            local found = full:match(set.pattern)
            if found then label, plain = found, not set.active break end
        end
    end
    if not label then return nil end
    local body, original = afterLabel(text, full, #label)
    local rule, after, amounts = matchCreature(body, original)
    if not rule then return nil end
    local whole = clean(text)
    local shown = label == labelNorm.use and useLabel or whole:sub(1, #label)
    -- an inactive set bonus gets no colour of ours, so it stays in the game's grey
    local out = shown .. " " .. table.concat(stats(rule, amounts, plain), ", ")
    if after ~= "" then out = out .. "." .. after end
    return out
end

--- A "Use:" sentence with its duration in the middle ("Erhöht die Angriffskraft 1 Std. lang um 30."), for the
-- languages whose file says how such a duration looks (DT.itemDuration). The duration is taken out, what is left has
-- to be a known sentence exactly, and the duration is written after the short line. Further whole sentences stay.
local function rewriteTimed(rest, original)
    if not DT.itemDuration then return nil end
    local from, to = rest:find(DT.itemDuration)
    if not from or rest:sub(1, from - 1):find("%.%s") then return nil end      -- a later sentence's own duration
    local duration = original:sub(from, to):gsub("^%s+", "")
    local body, words = rest:sub(1, from - 1) .. rest:sub(to + 1), original:sub(1, from - 1) .. original:sub(to + 1)
    local first, after, at = body, "", 1
    while true do
        local dot = body:find(".", at, true)
        if not dot then break end
        local following = words:sub(dot + 1)
        if following:find("^%s") and startsSentence(following) then
            first, after = body:sub(1, dot), following
            break
        end
        at = dot + 1
    end
    first = first:gsub("%.$", "")
    for _, rule in ipairs(USE_RULES) do
        local amounts = matchRule(rule, first, false)
        if amounts then
            return useLabel .. " " .. table.concat(stats(rule, amounts), ", ") .. " " .. duration
                .. (after ~= "" and ("." .. after) or "")
        end
    end
end

local function rewrite(text)
    build()
    if not labelNorm then return nil end
    local exact = normalise(text)
    local label = equipLabelOf(exact)
    if label then
        local body = exact:sub(#label + 1):gsub("^%s+", "")
        for _, rule in ipairs(EQUIP_RULES) do
            local amounts = matchRule(rule, body, false)
            if amounts then return table.concat(stats(rule, amounts), "\n"), true end
        end
    end
    local use = labelNorm.use
    local full = normalise(text, true)
    local creature = rewriteCreature(text, full)
    if creature then return creature end
    if use and full:sub(1, #use) == use then
        local rest = full:sub(#use + 1):gsub("^%s+", "")
        local original = clean(text)
        original = original:sub(#original - #rest + 1)         -- the same words, with their own capitals
        for _, rule in ipairs(USE_RULES) do
            local amounts, tail, withPeriod = matchRule(rule, rest, true)
            if amounts then
                local after = original:sub(#original - #tail + 1)
                -- "...up to 36. Lasts 1 hr.": the sentence's period stays. "...30 p. durante 1 h": it was "points".
                local period = (withPeriod and startsSentence(after)) and "." or ""
                -- one clause: no final period, like the stat lines
                if period == "" and not after:find("%.%s") then after = after:gsub("%.$", "") end
                return useLabel .. " " .. table.concat(stats(rule, amounts), ", ") .. period .. after, false
            end
        end
        local timed = rewriteTimed(rest, original)
        if timed then return timed, false end
    end
end

local memo, memoSize = {}, 0
local memoPalette, memoGame        -- the school palette and the colour choice the remembered lines were written with
--- The short wording of an item line, or nil when the line is not a stat sentence we know.
-- The second result is true when the result holds several lines.
function ItemStats.Rewrite(text)
    if type(text) ~= "string" or text == "" or #text > 400 then return nil end
    local palette = DT.Sections and DT.Sections.Palette(DT.db and DT.db.theme)
    local game = gameColours()
    if palette ~= memoPalette or game ~= memoGame then                              -- other colours, other lines
        memo, memoSize, memoPalette, memoGame = {}, 0, palette, game
    end
    local hit = memo[text]
    if hit ~= nil then
        if hit == false then return nil end
        return hit, hit:find("\n", 1, true) ~= nil
    end
    local ok, result = pcall(rewrite, text)
    if not ok then result = nil end
    if memoSize >= 1000 then memo, memoSize = {}, 0 end
    memo[text] = result or false
    memoSize = memoSize + 1
    if not result then return nil end
    return result, result:find("\n", 1, true) ~= nil
end

--- The stats an "Equip:" sentence of the game gives, as { { key = "ATTACK_POWER", sign = "+", amount = "20" }, ... }
-- (key: the ITEM_MOD_<key>_SHORT name; amount: the text of the number), or nil when the line is not one we know.
-- Used by ItemScaling.lua to read the numbers of a line the game worded as a sentence, whether or not it is shortened.
function ItemStats.Read(text)
    if type(text) ~= "string" or text == "" or #text > 400 then return nil end
    local ok, result = pcall(function()
        build()
        if not labelNorm then return nil end
        local exact = normalise(text)
        local label = equipLabelOf(exact)
        if not label then return nil end
        local body = exact:sub(#label + 1):gsub("^%s+", "")
        for _, rule in ipairs(EQUIP_RULES) do
            local amounts = matchRule(rule, body, false)
            if amounts then
                local out = {}
                for k, stat in ipairs(rule.stats) do
                    out[k] = { key = stat.key, sign = stat.sign, amount = amounts[k], pct = stat.pct }
                end
                return out
            end
        end
    end)
    return ok and result or nil
end

--- A stat in the game's own line format ("+24 Attack Power", "-5 Armor"), without colour. `amount` is the text of
-- the number; `pct` adds a percent sign; `name` is a client stat name.
function ItemStats.Line(sign, amount, name, pct)
    local format = G("TOOLTIP_ITEM_STAT_FORMAT")
    if type(format) ~= "string" or not format:find("%%") then format = "%1$c%2$s %3$s" end
    return (fill(format, sign, pct and (amount .. "%") or amount, capitalise(name)))
end

--- Drop what was learnt (the client's strings changed, e.g. in tests).
function ItemStats.Reset()
    EQUIP_RULES, USE_RULES, CREATURE_RULES, setLabels, labelNorm, equipLabels = nil, nil, nil, nil, nil, nil
    memo, memoSize = {}, 0
end

--- Rewrite the stat lines of an item tooltip in place. `eachLine(tt, fn)` calls fn(index, fontString, text)
-- for every line whose text we are allowed to read. Returns how many lines changed.
function ItemStats.Apply(tt, eachLine)
    local changed = 0
    eachLine(tt, function(i, fs, text)
        if i == 1 then return end                         -- the item's name
        local short, multi = ItemStats.Rewrite(text)
        if not short then return end
        local game = gameColours()
        if game then
            local code = text:match("^%s*(|c%x%x%x%x%x%x%x%x)")      -- a colour the game wrote into the text itself
            if code then short = code .. short .. "|r" end
        end
        if pcall(fs.SetText, fs, short) then
            inGameColour[fs] = game and short or nil
            changed = changed + 1
            if multi and fs.SetWordWrap then pcall(fs.SetWordWrap, fs, true) end
        end
    end)
    return changed
end
