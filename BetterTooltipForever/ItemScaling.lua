-- Better Tooltip Forever: how the stats of an item scale for your class (the idea of the RatingBuster addon, written for
-- this addon and for Forever, where stats are not ratings).
--
--   +12 Strength   ->  +24 Attack Power
--   +10 Agility    ->  +0.6% Critical Strike, +0.6% Dodge, +20 Armor
--
-- Hold the detail key (Shift) over an item and its stats are turned into what they are worth to the player:
--   * Strength:  attack power, and block value for the classes that carry a shield
--   * Agility:   critical strike and dodge chance, armor, and attack power / ranged attack power for the classes the
--                game gives them to (a druid gets attack power from agility in Cat Form only)
--   * Stamina:   health          * Intellect: mana, spell critical strike     * Spirit: health and mana regeneration
--   * Attack power: damage per second (the game's own divisor)             * Defense: dodge, parry and block chance
--   * Feral attack power ("Attack Power In Forms"): counted only in the forms the game names
--   * Armor on the item: what a druid form (and a talent) makes of it
-- plus the talents, racial passives and buffs that change what a point is worth (Data/Scaling.lua: Heart of the Wild,
-- Arcane Mind, Careful Aim, Blessing of Kings ...).
--
-- A druid scales differently in every form, so the numbers are worked out for each form the druid knows (Cat Form,
-- Bear Form, Dire Bear Form, Moonkin Form) and a value that differs from the humanoid one is tagged with the forms it
-- holds in.
--
-- Where the numbers come from (see DATA_SOURCES.md): what the game can tell is asked of the game (critical strike per
-- agility and intellect, dodge per agility, regeneration per spirit: GetCritChanceFromStat, GetSpellCritChanceFromStat,
-- GetDodgeChanceFromAttribute, GetHealthRegenFromSpirit, GetManaRegenFromSpirit, UnitHPPerStamina, the functions the
-- game's own character sheet uses); the constants Blizzard's character sheet defines are read from its globals; talents,
-- racials and buffs come from the client tables (tools/generate_scaling.py). A number the game hides (in combat) or
-- does not have is left out, never guessed. Every name shown is the client's own (ITEM_MOD_*_SHORT ...).
local _, DT = ...
local Scaling = {}
DT.Scaling = Scaling

local issecret = issecretvalue or function() return false end
local floor = math.floor

-- ---------------------------------------------------------------------------------------------
-- Rules that are in no table and no API (DATA_SOURCES.md, section C)
-- ---------------------------------------------------------------------------------------------
local STR, AGI, STA, INT, SPI = 1, 2, 3, 4, 5                        -- UnitStat / GetCritChanceFromStat index
local STAT_INDEX = { STRENGTH = STR, AGILITY = AGI, STAMINA = STA, INTELLECT = INT, SPIRIT = SPI }
local STAT_KEY = { "STR", "AGI", "STA", "INT", "SPI" }              -- the keys Data/Scaling.lua uses

-- Attack power per point of strength / agility, by class. The game's own text for each class (Blizzard's
-- <CLASS>_STRENGTH_TOOLTIP / <CLASS>_AGILITY_TOOLTIP) lists the same conversions; the numbers are the ones every class has
-- had since the game began and are checked in tests/scaling_spec.lua against those texts.
local AP_PER_STR = { WARRIOR = 2, PALADIN = 2, SHAMAN = 2, DRUID = 2, HUNTER = 1, ROGUE = 1, MAGE = 1, PRIEST = 1, WARLOCK = 1 }
local AP_PER_AGI = { HUNTER = 1, ROGUE = 1 }                         -- a druid's agility gives attack power in Cat Form only
local RAP_PER_AGI = { HUNTER = 2, ROGUE = 1, WARRIOR = 1 }
local BLOCK_CLASS = { WARRIOR = true, PALADIN = true, SHAMAN = true }     -- DEFAULT / <CLASS>_STRENGTH_TOOLTIP names block value
local NO_MANA = { WARRIOR = true, ROGUE = true }                     -- WARRIOR_INTELLECT_TOOLTIP: weapon skill only
-- The constants are not written here: Data/Rules.lua holds them (armor per agility, strength per block value, defense per
-- point, the standing penalty of the regeneration the character sheet shows, attack power per damage per second, mana per
-- intellect, health per stamina). tools/official_rules.py reads them from Blizzard's own character-sheet code
-- (Blizzard_UIPanels_Game/Camelot/PaperDollFrameStats.lua) and from the official notes, and DT.Rule lets the game's own
-- global win when it has one.
local Rule = DT.Rule

-- The druid forms: spell id -> key, and the order they are listed in.
local FORM_OF = { [768] = "CAT", [5487] = "BEAR", [9634] = "DIRE_BEAR", [24858] = "MOONKIN" }
local FORM_SPELL = { CAT = 768, BEAR = 5487, DIRE_BEAR = 9634, MOONKIN = 24858 }
local FORM_ORDER = { "CAT", "BEAR", "DIRE_BEAR", "MOONKIN" }
-- The item stat "Attack Power In Forms": the client's own sentence (ITEM_MOD_FERAL_ATTACK_POWER) names these forms.
local FERAL_FORMS = { CAT = true, BEAR = true, DIRE_BEAR = true, MOONKIN = true }

-- The stats an item can have that scale, in the order they are listed, with the ITEM_MOD name the game words them with.
local ITEM_STATS = {
    { "STRENGTH", primary = true }, { "AGILITY", primary = true }, { "STAMINA", primary = true },
    { "INTELLECT", primary = true }, { "SPIRIT", primary = true },
    { "ATTACK_POWER" }, { "RANGED_ATTACK_POWER" }, { "FERAL_ATTACK_POWER" }, { "DEFENSE_SKILL_RATING" },
}
local ORDER = { "STRENGTH", "AGILITY", "STAMINA", "INTELLECT", "SPIRIT", "ATTACK_POWER", "RANGED_ATTACK_POWER",
                "FERAL_ATTACK_POWER", "DEFENSE_SKILL_RATING", "ARMOR" }
-- The group of the theme colours a stat belongs to (Sections.THEMES[..].stat[n]) and the colours of its effects.
local GROUP_OF = { STRENGTH = 1, AGILITY = 1, STAMINA = 1, INTELLECT = 1, SPIRIT = 1, ATTACK_POWER = 4, RANGED_ATTACK_POWER = 4,
                   FERAL_ATTACK_POWER = 4, DEFENSE_SKILL_RATING = 3, ARMOR = 3 }
local EFFECT_GROUP = { AP = 4, RAP = 4, DPS = 4, CRIT = 4, BLOCK_VALUE = 3, DODGE = 3, PARRY = 3, BLOCK = 3, ARMOR = 3,
                       HEALTH = 3, MANA = 2, SPELL_CRIT = 2, SPELL_DAMAGE = 2, SPELL_HEALING = 2, MANA_REGEN = 2,
                       HEALTH_REGEN = "heal" }
-- The client string that names each effect (nil name: the effect is left out). ARMOR is the game's word for armor.
local EFFECT_NAME = {
    AP = "ITEM_MOD_ATTACK_POWER_SHORT", RAP = "ITEM_MOD_RANGED_ATTACK_POWER_SHORT", DPS = "ITEM_MOD_DAMAGE_PER_SECOND_SHORT",
    CRIT = "ITEM_MOD_CRIT_RATING_SHORT", SPELL_CRIT = "ITEM_MOD_CRIT_SPELL_RATING_SHORT",
    DODGE = "ITEM_MOD_DODGE_RATING_SHORT", PARRY = "ITEM_MOD_PARRY_RATING_SHORT", BLOCK = "ITEM_MOD_BLOCK_RATING_SHORT",
    BLOCK_VALUE = "ITEM_MOD_BLOCK_VALUE_SHORT", ARMOR = "ARMOR", HEALTH = "ITEM_MOD_HEALTH_SHORT", MANA = "ITEM_MOD_MANA_SHORT",
    HEALTH_REGEN = "ITEM_MOD_HEALTH_REGEN_SHORT", MANA_REGEN = "ITEM_MOD_POWER_REGEN0_SHORT",
    SPELL_DAMAGE = "ITEM_MOD_SPELL_DAMAGE_DONE_SHORT", SPELL_HEALING = "ITEM_MOD_SPELL_HEALING_DONE_SHORT",
}
local PERCENT = { CRIT = true, SPELL_CRIT = true, DODGE = true, PARRY = true, BLOCK = true }

local function G(name) return rawget(_G, name) end
local function call(fn, ...)
    if DT.Stats and DT.Stats.call then return DT.Stats.call(fn, ...) end
    return nil
end

-- ---------------------------------------------------------------------------------------------
-- Reading the stats of an item from its tooltip
-- ---------------------------------------------------------------------------------------------
local function clean(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("\194\160", " "):gsub("\226\128\175", " ")
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function escape(text) return (text:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end

--- "1,234" -> 1234, "1.5" -> 1.5, "1,50" -> 1.5
local function parseNumber(text)
    if text:find("^%d+[,%.]%d%d%d$") then text = text:gsub("[,%.]", "") end
    return tonumber((text:gsub(",", ".")))
end

--- A game format string ("%c%s Strength", "%1$c%2$s %3$s", "%s Armor") as a Lua pattern, plus what each capture is
-- ("sign", "amount"). `name` stands for the %3$s of the stat line format. Nil for grammar we do not read.
local function patternOf(format, name)
    if type(format) ~= "string" or format == "" then return nil end
    local roles, parts, pos = {}, {}, 1
    while pos <= #format do
        local s, e, index, conv = format:find("^%%(%d*)%$?[%-%+ #0]*%d*%.?%d*([cdsfgxXiu])", pos)
        if s then
            if conv == "c" then
                roles[#roles + 1] = "sign"
                parts[#parts + 1] = "([%+%-])"
            elseif index == "3" and name then
                parts[#parts + 1] = escape(name)
            else
                roles[#roles + 1] = "amount"
                parts[#parts + 1] = "(%d[%d%.,]*)"
            end
            pos = e + 1
        elseif format:sub(pos, pos) == "%" and format:sub(pos + 1, pos + 1) == "%" then
            parts[#parts + 1] = "%%"
            pos = pos + 2
        elseif format:sub(pos, pos) == "|" then
            return nil
        else
            local stop = (format:find("[%%|]", pos + 1) or #format + 1) - 1
            parts[#parts + 1] = escape(format:sub(pos, stop))
            pos = stop + 1
        end
    end
    return "^" .. table.concat(parts) .. "$", roles
end

local readers          -- built when the client's strings exist
local function buildReaders()
    readers = {}
    local lineFormat = G("TOOLTIP_ITEM_STAT_FORMAT")
    if type(lineFormat) ~= "string" or not lineFormat:find("%%") then lineFormat = "%1$c%2$s %3$s" end
    local function add(key, format, name)
        local pattern, roles = patternOf(format, name)
        if pattern then readers[#readers + 1] = { key = key, pattern = pattern, roles = roles } end
    end
    for _, def in ipairs(ITEM_STATS) do
        local key = def[1]
        if def.primary then add(key, G("ITEM_MOD_" .. key), nil) end         -- "+10 Strength" as the game writes it
        local name = G("ITEM_MOD_" .. key .. "_SHORT")
        if type(name) == "string" and name ~= "" then
            add(key, lineFormat, name)                                        -- the short line (ItemStats.lua writes these)
            local upper = name:gsub("^%l", string.upper)
            if upper ~= name then add(key, lineFormat, upper) end
        end
    end
    add("ARMOR", G("ARMOR_TEMPLATE"), nil)                                    -- the armor line of the item
    local feral = G("ITEM_MOD_FERAL_ATTACK_POWER")                            -- "Increases attack power by %s in Cat, Bear ... forms only."
    local pattern, roles = patternOf(feral, nil)
    if pattern then readers[#readers + 1] = { key = "FERAL_ATTACK_POWER", pattern = pattern, roles = roles, sentence = true } end
end

--- Add one stat of a line to the sums.
local function addStat(items, key, sign, amount)
    local n = type(amount) == "number" and amount or parseNumber(amount)
    if not n then return end
    if sign == "-" then n = -n end
    items[key] = (items[key] or 0) + n
end

--- The stats of an item tooltip: { STRENGTH = 12, AGILITY = 5, ATTACK_POWER = 20, ARMOR = 120 ... }. `lines` is a list of
-- texts (the tooltip's lines). Lines the game wrote as sentences ("Equip: Increases attack power by 20.") are read too,
-- shortened or not. Nothing is guessed: a line that is none of these is not counted.
function Scaling.ReadStats(lines)
    if not readers then buildReaders() end
    local items = {}
    for _, raw in ipairs(lines) do
        if type(raw) == "string" and raw ~= "" and #raw < 400 then
            local text = clean(raw)
            local done = false
            local label = G("ITEM_SPELL_TRIGGER_ONEQUIP")
            local sentence = (type(label) == "string" and label ~= "" and text:sub(1, #label) == label) and clean(text:sub(#label + 1)) or text
            for _, r in ipairs(readers) do
                local a, b = (r.sentence and sentence or text):match(r.pattern)
                if a then
                    local sign, amount
                    if r.roles[1] == "sign" then sign, amount = a, b else amount, sign = a, nil end
                    addStat(items, r.key, sign or "+", amount)
                    done = true
                    break
                end
            end
            if not done and DT.ItemStats and DT.ItemStats.Read then
                local read = DT.ItemStats.Read(text)
                if read then
                    for _, s in ipairs(read) do
                        if not s.pct and s.key and ((s.key == "FERAL_ATTACK_POWER") or STAT_INDEX[s.key] or s.key == "ATTACK_POWER"
                            or s.key == "RANGED_ATTACK_POWER" or s.key == "DEFENSE_SKILL_RATING") then
                            addStat(items, s.key, s.sign or "+", s.amount)
                        end
                    end
                end
            end
        end
    end
    return items
end

--- Can anything be shown for this item and class? (cheap: no game calls; decides whether the "+" mark is worth showing)
function Scaling.Relevant(items, class)
    for key, amount in pairs(items) do
        if amount ~= 0 then
            if key == "INTELLECT" then
                if not NO_MANA[class] then return true end
            elseif key == "FERAL_ATTACK_POWER" then
                if class == "DRUID" then return true end
            elseif key == "ARMOR" then
                if class == "DRUID" or class == "PALADIN" then return true end
            else
                return true
            end
        end
    end
    return false
end

-- ---------------------------------------------------------------------------------------------
-- The player
-- ---------------------------------------------------------------------------------------------
--- Does the player know this spell (a passive such as Parry)? `default` when the client cannot say.
local function knows(spellID, default)
    for _, name in ipairs({ "IsPlayerSpell", "IsSpellKnown" }) do
        local fn = rawget(_G, name)
        if type(fn) == "function" then
            local ok, known = pcall(fn, spellID)
            if ok and not issecret(known) then return known and true or false end
        end
    end
    return default and true or false
end
-- Used only when the client cannot say whether a passive is known: the classes that have it.
local CAN_PARRY = { WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, SHAMAN = true }

local function currentForm()
    if DT.classToken ~= "DRUID" then return "BASE" end
    local index = call(GetShapeshiftForm) or 0
    if index > 0 then
        local id = select(4, call(GetShapeshiftFormInfo, index))
        if id and FORM_OF[id] then return FORM_OF[id] end
    end
    return "BASE"
end

--- Everything about the player the numbers need. Rebuilt when the game says the stats changed.
local contextVersion, context
function Scaling.Context()
    local base = DT.GetContext and DT.GetContext()
    if context and base and contextVersion == base.version then return context end
    local c = { class = DT.classToken, level = call(UnitLevel, "player") or 1, totals = {}, ranks = {}, buffs = {} }
    c.form = currentForm()
    for i = 1, 5 do
        local _, effective = call(UnitStat, "player", i)
        c.totals[i] = effective
    end
    local race = select(2, call(UnitRace, "player"))
    c.race = race
    c.ranks = DT.Stats and DT.Stats.TalentRanks and DT.Stats.TalentRanks() or {}
    -- the buffs that change a stat by a percentage
    local get = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if get and DT.scaling then
        for i = 1, 40 do
            local aura = call(get, "player", i, "HELPFUL")
            if not aura then break end
            local id = aura.spellId
            if not issecret(id) and DT.scaling.auras and DT.scaling.auras[id] then c.buffs[id] = true end
        end
    end
    -- the forms to work out: the humanoid one and every form the player knows (Scaling.forms decides)
    c.forms = { "BASE" }
    if c.class == "DRUID" then
        for _, form in ipairs(FORM_ORDER) do
            if form == c.form or knows(FORM_SPELL[form], true) then c.forms[#c.forms + 1] = form end
        end
    end
    context, contextVersion = c, base and base.version
    return c
end

--- Drop the remembered player (tests, and when options change).
function Scaling.Reset() context, contextVersion, readers = nil, nil, nil end

-- The multiplier of a stat in a form: talents (their rank), racial passives and buffs, all multiplicative; buffs of one
-- group (Blessing of Kings and its greater version ...) do not stack, the best one counts.
local function effectValue(def, rank)
    local v = def.v
    if #v == 1 then return v[1] end
    return v[rank or 0] or 0
end
local function appliesInForm(def, form)
    if not def.f then return true end
    for _, f in ipairs(def.f) do if f == form then return true end end
    return false
end
local function hasStat(def, key)
    for _, s in ipairs(def.s or {}) do if s == key then return true end end
    return false
end

--- Walk every talent / racial / buff effect that is active: fn(effect, value).
local function eachActive(c, fn)
    local data = DT.scaling
    if not data or (DT.db and DT.db.scalingBonuses == false) then return end
    for id, t in pairs(data.talents or {}) do
        local rank = c.ranks[id]
        if t.c == c.class and rank and rank > 0 then
            for _, e in ipairs(t.e) do fn(e, effectValue(e, rank), "talent", id) end
        end
    end
    for id, r in pairs(data.racials or {}) do
        if r.r == c.race then
            for _, e in ipairs(r.e) do fn(e, effectValue(e, 1), "racial", id) end
        end
    end
    local best = {}                                                  -- group -> the strongest buff effect of it
    for id in pairs(c.buffs) do
        local aura = data.auras[id]
        for _, e in ipairs(aura.e) do
            local v = effectValue(e, 1)
            local slot = aura.g .. ":" .. e.k .. ":" .. (type(e.s) == "table" and table.concat(e.s, ",") or tostring(e.s))
            if not best[slot] or v > best[slot].v then best[slot] = { e = e, v = v, id = id } end
        end
    end
    for _, b in pairs(best) do fn(b.e, b.v, "buff", b.id) end
end

--- The percentages (talents ...) that apply to `stat` ("STR" ...) in `form`: the multiplier, and the sources.
local function statMultiplier(c, stat, form, sources)
    local m = 1
    eachActive(c, function(e, v, kind, id)
        if e.k == "stat" and hasStat(e, stat) and appliesInForm(e, form) then
            m = m * (1 + v / 100)
            if sources then sources[#sources + 1] = { kind = kind, id = id } end
        end
    end)
    return m
end

--- The total of a plain percentage kind ("health", "mana", "armoritems") as a multiplier.
local function kindMultiplier(c, kind)
    local m = 1
    eachActive(c, function(e, v) if e.k == kind then m = m * (1 + v / 100) end end)
    return m
end

--- The sum of the percentages of a kind that read a given stat ("ap" from "INT" ...), as a fraction.
local function fromStat(c, kind, stat)
    local sum = 0
    eachActive(c, function(e, v) if e.k == kind and e.s == stat then sum = sum + v / 100 end end)
    return sum
end

-- ---------------------------------------------------------------------------------------------
-- What the game says about a stat
-- ---------------------------------------------------------------------------------------------
--- Chance in percent that `points` more of a stat add, from a game function f(stat, total) giving a fraction.
local function chanceFor(fnName, stat, points, c)
    local fn = rawget(_G, fnName)
    local total = c.totals[stat]
    if type(fn) ~= "function" or not total then return nil end
    local hi, lo = call(fn, stat, total + points), call(fn, stat, total)
    if type(hi) ~= "number" or type(lo) ~= "number" then return nil end
    return (hi - lo) * 100
end

local function dodgePerAgility(c)
    local fn, total = rawget(_G, "GetDodgeChanceFromAttribute"), c.totals[AGI]
    if type(fn) ~= "function" or not total or total <= 0 then return nil end
    local v = call(fn)
    if type(v) ~= "number" then return nil end
    return v * 100 / total
end

local function perPoint(fn, total)
    if type(fn) ~= "function" or not total or total <= 0 then return nil end
    return fn, total
end

--- { out of combat, while casting / in combat } per point of spirit, per 5 seconds, for health or mana.
local function regenPerSpirit(c, fnName, penalty)
    local fn, total = perPoint(rawget(_G, fnName), c.totals[SPI])
    if not fn then return nil end
    local a, b = call(fn)
    if type(a) ~= "number" then return nil end
    return a * 5 * (penalty or 1) / total, type(b) == "number" and b * 5 / total or nil
end

-- Asked of the game. Blizzard's hotfix of 2026-12-01 ("Stamina now provides 15 health per point (was 10) of Stamina above 20 points")
-- is why: the number moved with no new build. Data/Rules.lua (read from Blizzard's notes by tools/official_rules.py) is only the
-- answer when the game does not give one (the first 20 points of stamina give 1 health each; that break is not worked out, it
-- never applies to the stamina of gear on a leveled character).
local function healthPerStamina()
    local v = call(UnitHPPerStamina, "player")
    return type(v) == "number" and v > 0 and v or Rule("healthPerStamina")
end

-- ---------------------------------------------------------------------------------------------
-- The numbers
-- ---------------------------------------------------------------------------------------------
-- A result row: { stat = "STRENGTH", amount = 12, effects = { { key = "AP", per = { BASE = 24, CAT = 24 }, tag = nil } ... } }
-- `per` holds the value of the effect in each form worked out (non druids: BASE only).

local function add(effects, key, per, tag)
    local any = false
    for _, v in pairs(per) do if v and math.abs(v) > 1e-9 then any = true break end end
    if any then effects[#effects + 1] = { key = key, per = per, tag = tag } end
end

--- Work out every effect of `amount` points of a stat for each form.
local function statEffects(c, key, amount, forms)
    local stat = STAT_INDEX[key]
    local statKey = STAT_KEY[stat]
    local effects = {}
    local class = c.class
    local per = {}                                  -- effect key -> { form -> value }
    local function put(effect, form, value)
        per[effect] = per[effect] or {}
        per[effect][form] = (per[effect][form] or 0) + value
    end
    local casting
    for _, form in ipairs(forms) do
        local eff = amount * statMultiplier(c, statKey, form)
        if key == "STRENGTH" then
            put("AP", form, eff * (AP_PER_STR[class] or 1))
            if BLOCK_CLASS[class] then put("BLOCK_VALUE", form, eff / Rule("blockValuePerStrength")) end
        elseif key == "AGILITY" then
            local crit = chanceFor("GetCritChanceFromStat", AGI, eff, c)
            if crit then put("CRIT", form, crit) end
            local dodge = dodgePerAgility(c)
            if dodge then put("DODGE", form, dodge * eff) end
            put("ARMOR", form, eff * Rule("armorPerAgility"))
            local apPer = class == "DRUID" and (form == "CAT" and 1 or 0) or (AP_PER_AGI[class] or 0)
            if apPer > 0 then put("AP", form, eff * apPer) end
            local rap = RAP_PER_AGI[class]
            if rap then put("RAP", form, eff * rap) end
        elseif key == "STAMINA" then
            put("HEALTH", form, eff * healthPerStamina() * kindMultiplier(c, "health"))
        elseif key == "INTELLECT" then
            if not NO_MANA[class] then
                put("MANA", form, eff * Rule("manaPerIntellect") * kindMultiplier(c, "mana"))
                local crit = chanceFor("GetSpellCritChanceFromStat", INT, eff, c)
                if crit then put("SPELL_CRIT", form, crit) end
            end
        elseif key == "SPIRIT" then
            local hp = regenPerSpirit(c, "GetHealthRegenFromSpirit", Rule("standingRegenPenalty"))
            if hp then put("HEALTH_REGEN", form, eff * hp) end
            if not NO_MANA[class] then
                local mp, inCombat = regenPerSpirit(c, "GetManaRegenFromSpirit")
                if mp then put("MANA_REGEN", form, eff * mp) end
                if inCombat then casting = casting or {}; casting[form] = eff * inCombat end
            end
        end
        -- what the talents add from a stat: attack power, spell damage and healing, armor
        local points = eff
        if points ~= 0 then
            local a = fromStat(c, "ap", statKey)
            if a ~= 0 then put("AP", form, points * a) end
            a = fromStat(c, "rap", statKey)
            if a ~= 0 then put("RAP", form, points * a) end
            a = fromStat(c, "sd", statKey)
            if a ~= 0 then put("SPELL_DAMAGE", form, points * a) end
            a = fromStat(c, "sh", statKey)
            if a ~= 0 then put("SPELL_HEALING", form, points * a) end
            a = fromStat(c, "armorstat", statKey)
            if a ~= 0 then put("ARMOR", form, points * a) end
        end
    end
    for _, k in ipairs({ "AP", "RAP", "CRIT", "DODGE", "BLOCK_VALUE", "ARMOR", "HEALTH", "MANA", "SPELL_CRIT", "SPELL_DAMAGE",
                         "SPELL_HEALING", "HEALTH_REGEN", "MANA_REGEN" }) do
        if per[k] then add(effects, k, per[k]) end
    end
    if casting and G("MANA_REGEN_COMBAT") then add(effects, "MANA_REGEN", casting, "casting") end
    return effects
end

--- Attack power, defense and armor lines: what they are worth in each form.
local function otherEffects(c, key, amount, forms)
    local effects, per = {}, {}
    local class = c.class
    local function put(effect, form, value)
        per[effect] = per[effect] or {}
        per[effect][form] = value
    end
    for _, form in ipairs(forms) do
        if key == "ATTACK_POWER" then
            put("DPS", form, amount / Rule("attackPowerPerDps"))
        elseif key == "RANGED_ATTACK_POWER" then
            put("DPS", form, amount / Rule("attackPowerPerDps"))
        elseif key == "FERAL_ATTACK_POWER" then
            if FERAL_FORMS[form] then
                put("AP", form, amount)
                put("DPS", form, amount / Rule("attackPowerPerDps"))
            else
                put("AP", form, 0)
            end
        elseif key == "DEFENSE_SKILL_RATING" then
            local pct = amount * Rule("defensePerSkillPoint")
            put("DODGE", form, pct)
            if knows(3127, CAN_PARRY[class]) or knows(18848, class == "SHAMAN") then put("PARRY", form, pct) end   -- Parry (the Shaman's too)
            if knows(107, BLOCK_CLASS[class]) then put("BLOCK", form, pct) end                                      -- Block
        elseif key == "ARMOR" then
            local bonus = 0
            local formArmor = DT.scaling and DT.scaling.forms and DT.scaling.forms[FORM_SPELL[form] or 0]
            if formArmor then bonus = bonus + formArmor.armor / 100 end
            bonus = bonus + (kindMultiplier(c, "armoritems") - 1)
            put("ARMOR", form, amount * bonus)
        end
    end
    for _, k in ipairs({ "AP", "DPS", "DODGE", "PARRY", "BLOCK", "ARMOR" }) do
        if per[k] then add(effects, k, per[k]) end
    end
    return effects
end

--- The rows for an item: { { stat = "STRENGTH", amount = 12, effects = { ... } } ... } and the forms they were worked out for.
function Scaling.Compute(items, c, options)
    c = c or Scaling.Context()
    local forms = c.forms
    if options and options.currentOnly then forms = { c.form } end
    local rows = {}
    for _, key in ipairs(ORDER) do
        local amount = items[key]
        if amount and amount ~= 0 then
            local effects
            if STAT_INDEX[key] then effects = statEffects(c, key, amount, forms)
            else effects = otherEffects(c, key, amount, forms) end
            if #effects > 0 then rows[#rows + 1] = { stat = key, amount = amount, effects = effects } end
        end
    end
    return rows, forms
end

-- ---------------------------------------------------------------------------------------------
-- Words
-- ---------------------------------------------------------------------------------------------
local function oneDecimal(x)
    local s = string.format("%.1f", x):gsub("%.0$", "")
    if rawget(_G, "DECIMAL_SEPERATOR") == "," then return (s:gsub("%.", ",")) end
    return s
end
local function twoDecimals(x)
    local s = string.format("%.2f", x):gsub("0$", ""):gsub("%.0$", "")
    if rawget(_G, "DECIMAL_SEPERATOR") == "," then return (s:gsub("%.", ",")) end
    return s
end

--- The text of a number: whole above 10, one decimal above 1, two below; percentages one decimal from 1%.
local function amountText(v, pct)
    v = math.abs(v)
    if pct then return v >= 1 and oneDecimal(v) or twoDecimals(v) end
    if v >= 10 then return string.format("%d", floor(v + 0.5)) end
    if v >= 1 then return oneDecimal(v) end
    return twoDecimals(v)
end

local function nameOf(effectKey)
    local tag = EFFECT_NAME[effectKey]
    local name = tag and G(tag)
    if type(name) == "string" and name ~= "" then return name end
end

--- The client's name for a form (the name of its spell).
local function formName(form)
    local id = FORM_SPELL[form]
    local name = id and DT.Tooltip and DT.Tooltip.spellName and DT.Tooltip.spellName(id)
    if type(name) == "string" and name ~= "" then return name end
end

local function hexOfTheme(theme, group)
    if group == "heal" then return "|cff" .. theme.heal end
    return "|cff" .. (theme.stat[group] or theme.value)
end

--- The versions of an effect: the value in the humanoid form with no tag, then each other value with the forms that hold
-- it: { { value = 24 }, { value = 12, forms = { "BEAR", "CAT" } } }.
local function variants(per, forms)
    local out = {}
    if #forms == 1 then
        local v = per[forms[1]]
        if v and math.abs(v) > 1e-9 then out[1] = { value = v } end
        return out
    end
    local base = per.BASE or 0
    if math.abs(base) > 1e-9 then out[1] = { value = base } end
    local seen = {}
    for _, form in ipairs(forms) do
        if form ~= "BASE" then
            local v = per[form] or 0
            if math.abs(v - base) > 1e-9 and math.abs(v) > 1e-9 then
                local key = string.format("%.6f", v)
                local group = seen[key]
                if not group then group = { value = v, forms = {} }; seen[key] = group; out[#out + 1] = group end
                group.forms[#group.forms + 1] = form
            end
        end
    end
    return out
end

--- The lines for rows: a heading and one line per stat. Returns a list of strings (with colour codes).
function Scaling.Lines(rows, forms, c, db)
    c = c or Scaling.Context()
    local theme = DT.Sections.Theme(db and db.theme)
    local dim = "|cff" .. theme.dim
    local lines = {}
    -- heading: the class in its colour, and the form the player is in
    local className = select(1, call(UnitClass, "player")) or c.class
    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
    local heading = type(className) == "string" and className or tostring(c.class)
    local formLabel = c.form ~= "BASE" and formName(c.form)
    if formLabel then heading = heading .. " - " .. formLabel end
    local prefix = color and string.format("|cff%02x%02x%02x", color.r * 255, color.g * 255, color.b * 255) or ("|cff" .. theme.label)
    lines[1] = prefix .. heading .. "|r"
    for _, row in ipairs(rows) do
        local group = GROUP_OF[row.stat] or 1
        local statName = G(row.stat == "ARMOR" and "ARMOR" or ("ITEM_MOD_" .. row.stat .. "_SHORT"))
        if type(statName) == "string" and statName ~= "" then
            local left
            if row.stat == "ARMOR" then
                left = string.format("%d", floor(math.abs(row.amount) + 0.5)) .. " " .. statName
            else
                left = DT.ItemStats.Line(row.amount < 0 and "-" or "+", amountText(row.amount), statName)
            end
            local parts = {}
            for _, effect in ipairs(row.effects) do
                local name = nameOf(effect.key)
                if name then
                    local colour = hexOfTheme(theme, EFFECT_GROUP[effect.key] or group)
                    for _, variant in ipairs(variants(effect.per, forms)) do
                        local text = DT.ItemStats.Line(variant.value < 0 and "-" or "+", amountText(variant.value, PERCENT[effect.key]),
                            name, PERCENT[effect.key])
                        local tags = {}
                        if effect.tag == "casting" then tags[#tags + 1] = G("MANA_REGEN_COMBAT") end      -- (only built when the client has it)
                        for _, form in ipairs(variant.forms or {}) do
                            local fname = formName(form)
                            if fname then tags[#tags + 1] = fname end
                        end
                        local tail = #tags > 0 and (" " .. dim .. "(" .. table.concat(tags, ", ") .. ")|r") or ""
                        parts[#parts + 1] = colour .. text .. "|r" .. tail
                    end
                end
            end
            if #parts > 0 then
                lines[#lines + 1] = hexOfTheme(theme, group) .. left .. "|r " .. dim .. ":|r " .. table.concat(parts, dim .. ", |r")
            end
        end
    end
    if #lines == 1 then return nil end
    return lines
end

--- The lines of an item tooltip's stats for this player, or nil when there is nothing to show.
function Scaling.Describe(textLines)
    local db = DT.db
    local c = Scaling.Context()
    local items = Scaling.ReadStats(textLines)
    if not Scaling.Relevant(items, c.class) then return nil, items end
    -- the same item comes back on every hover: remember the lines until the stats, talents or options change
    local keys = {}
    for k, v in pairs(items) do keys[#keys + 1] = k .. "=" .. v end
    table.sort(keys)
    local key = "scale:" .. table.concat(keys, ",") .. ":" .. tostring(db and db.scalingForms) .. ":" .. tostring(DT.optVersion)
    local cache = DT.cache
    if cache and cache[key] ~= nil then return cache[key] or nil, items end
    local rows, forms = Scaling.Compute(items, c, { currentOnly = db and db.scalingForms == "current" })
    local lines = #rows > 0 and Scaling.Lines(rows, forms, c, db) or nil
    if cache then cache[key] = lines or false end
    return lines, items
end

-- ---------------------------------------------------------------------------------------------
-- In the tooltip
-- ---------------------------------------------------------------------------------------------
local PLUS = "|T" .. DT.PLUS_ICON .. ":12:12:0:0|t"

--- The lines of an item tooltip we may read (the game's own, after ItemStats.lua shortened them).
local function tooltipTexts(tt)
    local texts = {}
    if DT.Pretty and DT.Pretty.eachLine then
        DT.Pretty.eachLine(tt, function(_, _, text) texts[#texts + 1] = text end)
    end
    return texts
end

--- Put the scaling lines under an item, or the "+" mark when they exist and the detail key is not held.
-- Same flow as the spell breakdown (Tooltip.lua): a switched off kind still gets tidy lines of ours, and when another
-- tooltip addon draws the tooltip the lines go to the box of the addon's own (DetailBox.lua).
local function onItem(tt, data)
    local db = DT.db
    if not db or not db.enabled or not db.itemScaling then return end
    if not (tt == GameTooltip or tt == ItemRefTooltip) then return end         -- not the comparison tooltips
    local Tooltip, Types, box = DT.Tooltip, DT.Types, DT.DetailBox
    if not Tooltip or Tooltip.Appended(tt) then return end
    local id = data and data.id
    if issecret(id) or type(id) ~= "number" then return end
    if DT.Bypassed() then return end

    local cfg = Types.Cfg("item")
    local active = cfg and cfg.enabled
    if not active then Tooltip.ResetDecor(tt) end                    -- (the restyle did it when the kind is on)
    if box then box.Begin(tt) end
    local takenOver = box and box.TakenOver(tt, "item")
    local style = (active and not takenOver) and cfg or Types.Neutral()

    local texts = tooltipTexts(tt)
    local ok, all = pcall(Scaling.Describe, texts)
    if not ok then DT.ReportError("item scaling", all); return end
    if not all then return end

    local lines, more
    if DT.WantsDetails() then lines = all else more = true end
    local found = lines or more
    if box then
        if not box.InTooltip(tt, "item") then lines = nil end
        if takenOver then more = nil end
        if found then
            local fs = _G[tt:GetName() .. "TextLeft1"]
            local title = fs and fs.GetText and fs:GetText()
            if issecret(title) then title = nil end
            box.Watch(tt, "item", id, lines, { title = title, lines = function() return (Scaling.Describe(texts)) end })
        end
    end
    local plus = more and db.showPlus
    if not (lines or plus) then return end
    Tooltip.Track(tt)
    if lines then
        pcall(Tooltip.AddSeparator, tt, Types.Neutral())
        for _, l in ipairs(lines) do pcall(tt.AddLine, tt, l, 1, 1, 1, true) end
    end
    if plus then pcall(tt.AddDoubleLine, tt, " ", PLUS, 1, 1, 1, 1, 1, 1) end
    pcall(Tooltip.Finish, tt, style)
end

local installed = false
function Scaling.Install()
    if installed then return end
    local T = Enum and Enum.TooltipDataType
    if not (TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and T and T.Item) then return end
    installed = true
    TooltipDataProcessor.AddTooltipPostCall(T.Item, function(tt, data)
        local ok, err = pcall(onItem, tt, data)
        if not ok then DT.ReportError("item scaling", err) end
    end)
end

-- ---------------------------------------------------------------------------------------------
-- /btf scaling: what the game says per point of each stat, to check the numbers in the real client
-- ---------------------------------------------------------------------------------------------
function Scaling.Dump()
    local c = Scaling.Context()
    local L = DT.L
    local function f(v) return v ~= nil and string.format("%.3f", v) or L["unavailable"] end
    DT.Print(L["class %s  level %d  role %s"]:format(tostring(c.class), c.level, c.form))
    for i = 1, 5 do DT.Print(("%s: %s"):format(STAT_KEY[i], c.totals[i] and tostring(c.totals[i]) or L["unavailable"])) end
    DT.Print("crit/agi " .. f(chanceFor("GetCritChanceFromStat", AGI, 1, c)) .. "  dodge/agi " .. f(dodgePerAgility(c))
        .. "  spell crit/int " .. f(chanceFor("GetSpellCritChanceFromStat", INT, 1, c)))
    local hp, hpCombat = regenPerSpirit(c, "GetHealthRegenFromSpirit", Rule("standingRegenPenalty"))
    local mp, mpCombat = regenPerSpirit(c, "GetManaRegenFromSpirit")
    DT.Print("hp5/spi " .. f(hp) .. " (" .. f(hpCombat) .. ")  mp5/spi " .. f(mp) .. " (" .. f(mpCombat) .. ")  hp/sta " .. f(healthPerStamina()))
    local forms = table.concat(c.forms, ",")
    DT.Print("forms: " .. forms .. "  talents: " .. (function() local n = 0 for _ in pairs(c.ranks) do n = n + 1 end return n end)()
        .. "  data: " .. tostring(DT.scalingBuild))
end
