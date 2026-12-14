-- Better Tooltip Forever: reads the player's stats, talents and auras from the game into the plain
-- `ctx` table that Calc.lua works with. This is the only module (besides the UI ones) that
-- touches the WoW API. Anything that is missing or "secret" (hidden from addons in combat) is
-- left nil, and Calc then reports the dependent numbers as unavailable instead of guessing.
local _, DT = ...
local Stats = {}
DT.Stats = Stats

local issecret = issecretvalue or function() return false end

--- Call an API function and return its first results, or nil if it errored / returned a secret
-- value. Written without a temporary table: this runs dozens of times per context rebuild.
local function call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f, g = pcall(fn, ...)
    if not ok then return nil end
    if issecret(a) or issecret(b) or issecret(c) or issecret(d) or issecret(e) or issecret(f) or issecret(g) then
        return nil
    end
    return a, b, c, d, e, f, g
end
Stats.call = call

local SCHOOL_BITS = { 2, 4, 8, 16, 32, 64 }        -- holy fire nature frost shadow arcane
local SCHOOL_INDEX = { [2] = 2, [4] = 3, [8] = 4, [16] = 5, [32] = 6, [64] = 7 }   -- GetSpellBonusDamage index

local ctx, dirty, talentsDirty = nil, true, true
local talentCache

-- Only flags. These run from hot events (UNIT_AURA, UNIT_STATS ...), so they do no work; the cache
-- of built lines is dropped by GetContext() the next time a tooltip actually needs the numbers.
function Stats.Invalidate() dirty = true end
function Stats.InvalidateTalents() talentsDirty = true; dirty = true end

-- ---------------------------------------------------------------------------------------------
-- Talents (Forever uses the modern C_ClassTalents / C_Traits system)
-- ---------------------------------------------------------------------------------------------
local function addModifiers(dest, spellID, data, rank)
    for _, m in ipairs(data.mod) do
        local v = (m.rk and m.rk[rank]) or m.v
        if m.au == 107 or m.au == 108 then
            dest.mods[#dest.mods + 1] = { id = spellID, au = m.au, op = m.op, v = v, m = m.m }
        elseif m.au == 79 or m.au == 136 then
            dest.mult[#dest.mult + 1] = { id = spellID, au = m.au, school = m.op, v = v, pt = m.pt, eq = m.eq, eg = m.eg }
        elseif m.au == 122 then                          -- off-hand damage (Dual Wield Specialization)
            dest.offhand = (dest.offhand or 0) + v
        end
    end
end

local function readTalents()
    talentCache = { mods = {}, mult = {}, ranks = {}, all = {} }
    local CT, CTr = C_ClassTalents, C_Traits
    if not (CT and CTr and CT.GetActiveConfigID) then return end
    local configID = call(CT.GetActiveConfigID)
    if not configID then return end
    local info = call(CTr.GetConfigInfo, configID)
    if type(info) ~= "table" or not info.treeIDs then return end
    for _, treeID in ipairs(info.treeIDs) do
        local nodes = call(CTr.GetTreeNodes, treeID)
        for _, nodeID in ipairs(nodes or {}) do
            local node = call(CTr.GetNodeInfo, configID, nodeID)
            local rank = node and node.activeRank
            local entry = node and node.activeEntry
            if rank and rank > 0 and entry and entry.entryID then
                local einfo = call(CTr.GetEntryInfo, configID, entry.entryID)
                local def = einfo and einfo.definitionID and call(CTr.GetDefinitionInfo, einfo.definitionID)
                local spellID = def and def.spellID
                if spellID and not issecret(spellID) then talentCache.all[spellID] = rank end     -- every learned talent (ItemScaling.lua)
                local data = spellID and DT.spells[spellID]
                if data and data.mod then
                    talentCache.ranks[spellID] = rank
                    if bit.band(data.f or 0, 1) ~= 0 then
                        addModifiers(talentCache, spellID, data, rank)
                    end
                end
            end
        end
    end
end

--- The rank of every talent the player has learned, by the talent's spell id (not only the ones that change a spell).
function Stats.TalentRanks()
    DT.GetContext()                                  -- reads the talents again when they changed
    return talentCache and talentCache.all or {}
end

--- Buffs that change how much damage/healing you do (Shadowform, Arcane Power ...).
local function readAuras(c)
    local get = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if not get then return end
    for i = 1, 40 do
        local aura = call(get, "player", i, "HELPFUL")
        if not aura then break end
        local sid = aura.spellId
        local data = not issecret(sid) and DT.spells[sid]
        if data and data.mod then
            local rank = talentCache.ranks[sid]
            -- A learned passive is already in the talent cache. An activated talent lasts only as long as its aura.
            if not rank or bit.band(data.f or 0, 1) == 0 then
                addModifiers(c, sid, data, rank)
            end
        end
    end
end

-- A shapeshift form whose damage bonus is on a hidden passive of its own: {form spell = passive spell}. The client's
-- buff is the form spell, which carries no such modifier (Moonkin Form, hotfix of 2026-11-25: +10% Arcane and Nature
-- damage on "Moonkin Form (Passive)"). The talent must not carry it either: it holds only while shapeshifted.
local FORM_PASSIVES = { [24858] = 24905 }

local function readForm(list)
    local form = call(GetShapeshiftForm) or 0
    local formSpell = form > 0 and select(4, call(GetShapeshiftFormInfo, form)) or nil
    local sid = formSpell and FORM_PASSIVES[formSpell]
    local data = sid and DT.spells[sid]
    if not (data and data.mod) then return end
    for _, a in ipairs(list) do if a.id == sid then return end end     -- the game listed the passive as a buff itself
    for _, m in ipairs(data.mod) do
        if m.au == 79 or m.au == 136 then
            list[#list + 1] = { id = sid, au = m.au, school = m.op, v = m.v }
        end
    end
end

--- The spell's own global cooldown in seconds, asked of the game (1.0 for energy users, 1.5 for most).
-- nil when the game does not say; Calc then uses the value stored in the data, then 1.5.
function Stats.SpellGCD(spellID)
    local fn = GetSpellBaseCooldown or (C_Spell and C_Spell.GetSpellBaseCooldown)
    local _, gcdMs = call(fn, spellID)
    if type(gcdMs) == "number" and gcdMs > 0 then return gcdMs / 1000 end
end

-- ---------------------------------------------------------------------------------------------
-- Weapon data
-- ---------------------------------------------------------------------------------------------
local function normalisedSpeed(ranged, offhand)
    if ranged then return 2.8 end
    local itemID = call(GetInventoryItemID, "player", offhand and 17 or 16)
    if not itemID then return 2.4 end
    local info = C_Item and C_Item.GetItemInfoInstant
    local _, _, _, equipLoc, _, classID, subClassID = call(info, itemID)
    if equipLoc == "INVTYPE_2HWEAPON" then return 3.3 end
    if classID == 2 and subClassID == 15 then return 1.7 end       -- dagger
    return 2.4
end

--- The speed printed on the equipped weapon. UnitAttackSpeed has haste in it, which changes how often a weapon hits and not
-- what a hit does. nil when the game does not say, or in a druid's form (its attacks have the form's own speed).
local function itemSpeed(slot)
    local _, class = call(UnitClass, "player")
    if class == "DRUID" and (call(GetShapeshiftForm) or 0) > 0 then
        local power = call(UnitPowerType, "player")
        if power == 3 then return 1.0 end                -- Cat Form
        if power == 1 then return 2.5 end                -- Bear Form
    end
    local data = call(C_TooltipInfo and C_TooltipInfo.GetInventoryItem, "player", slot)
    if type(data) ~= "table" then return end
    for _, line in ipairs(data.lines or {}) do
        local text = line.rightText
        if not issecret(text) and text then
            local whole, part = tostring(text):match("(%d+)[%.,](%d%d)")
            if whole then return tonumber(whole .. "." .. part) end
        end
    end
end

local function buildWeapon(c, ranged, offhand)
    local ap = c.meleeAP
    if ranged then ap = c.rangedAP end
    if not ap then return nil end
    local speed, mn, mx, pct
    local apMult = 1
    if offhand then
        if ranged then return nil end
        local _, s = call(UnitAttackSpeed, "player")      -- nil without a weapon in the off hand
        local _, _, lo, hi, _, _, p = call(UnitDamage, "player")
        speed, mn, mx, pct = s, lo, hi, p
        apMult = 0.5 * (1 + (c.offhand or 0) / 100)    -- the off hand hits for half, more with talents; lo / hi include it
    elseif ranged then
        local s, lo, hi, _, _, p = call(UnitRangedDamage, "player")
        speed, mn, mx, pct = s, lo, hi, p
    else
        speed = call(UnitAttackSpeed, "player")
        local lo, hi, _, _, _, _, p = call(UnitDamage, "player")
        mn, mx, pct = lo, hi, p
    end
    if not (speed and mn and mx) or speed <= 0 then return nil end
    pct = (pct and pct > 0) and pct or 1
    local baseSpeed = itemSpeed(ranged and 18 or (offhand and 17 or 16)) or speed
    local apTerm = ap / DT.Rule("attackPowerPerDps") * baseSpeed * apMult
    -- UnitDamage already includes AP and the damage-done multiplier: take both back out
    local rawMin, rawMax = mn / pct - apTerm, mx / pct - apTerm
    if rawMin < 0 then rawMin = 0 end
    if rawMax < rawMin then rawMax = rawMin end
    return { min = rawMin, max = rawMax, speed = speed, baseSpeed = baseSpeed, normSpeed = normalisedSpeed(ranged, offhand), ap = ap, pct = pct,
             apMult = apMult }
end

-- ---------------------------------------------------------------------------------------------
-- Context
-- ---------------------------------------------------------------------------------------------
local function build()
    if talentsDirty then readTalents(); talentsDirty = false end
    local c = { version = (ctx and ctx.version or 0) + 1 }
    c.level = call(UnitLevel, "player") or 1

    c.spellPower = {}
    for _, bit_ in ipairs(SCHOOL_BITS) do
        c.spellPower[bit_] = call(GetSpellBonusDamage, SCHOOL_INDEX[bit_])
    end
    c.healing = call(GetSpellBonusHealing)

    local function totalAP(fn)
        local base, pos, neg = call(fn, "player")
        if not base then return nil end
        return base + (pos or 0) + (neg or 0)
    end
    c.meleeAP = totalAP(UnitAttackPower)
    c.rangedAP = totalAP(UnitRangedAttackPower)

    c.meleeCrit = call(GetCritChance)
    c.rangedCrit = call(GetRangedCritChance)
    c.spellCrit = {}
    for _, bit_ in ipairs(SCHOOL_BITS) do c.spellCrit[bit_] = call(GetSpellCritChance, SCHOOL_INDEX[bit_]) end

    local _, _, _, _, _, _, pct = call(UnitDamage, "player")
    c.physMult = (pct and pct > 0) and pct or 1

    -- Default global cooldown. Each spell's own value is asked of the game (Stats.SpellGCD), with the
    -- value stored in the data as a fallback. (Spell 61304, which this used to read, does not exist in
    -- Forever's data.)
    c.gcd = 1.5

    -- Is an item of this class and subclass mask worn (main hand, off hand, ranged)? The client's SpellEquippedItems table says what a
    -- talent or an attack needs (Two-Handed Weapon Specialization: a two-handed weapon; Auto Shot: a bow, gun or crossbow).
    local wornCache = {}
    c.equipped = function(itemClass, mask)
        local key = itemClass .. ":" .. mask
        if wornCache[key] == nil then
            local found = false
            local info = C_Item and C_Item.GetItemInfoInstant
            for _, slot in ipairs({ 16, 17, 18 }) do
                local itemID = call(GetInventoryItemID, "player", slot)
                if itemID then
                    local _, _, _, _, _, classID, subClassID = call(info, itemID)
                    if classID == itemClass and subClassID and bit.band(mask, bit.lshift(1, subClassID)) ~= 0 then
                        found = true
                        break
                    end
                end
            end
            wornCache[key] = found
        end
        return wornCache[key]
    end

    c.defensive = DT.classToken == "WARRIOR" and call(GetShapeshiftForm) == 2          -- Defensive Stance
    c.petActive = call(UnitExists, "pet") == true          -- Focused Fire: its bonus needs the pet
    c.mods, c.mult = {}, {}
    for _, m in ipairs(talentCache.mods) do c.mods[#c.mods + 1] = m end
    for _, m in ipairs(talentCache.mult) do c.mult[#c.mult + 1] = m end
    c.offhand = talentCache.offhand or 0                  -- % more off-hand damage
    readAuras(c)
    readForm(c.mult)

    c.maxHealth = call(UnitHealthMax, "player")           -- Templar's Bulwark
    c.maxMana = call(UnitPowerMax, "player", 0)           -- Arcane Wrath
    c.daggerMain = function()                             -- Ghostly Strike, Hemorrhage
        local itemID = call(GetInventoryItemID, "player", 16)
        if not itemID then return false end
        local _, _, _, _, _, classID, subClassID = call(C_Item and C_Item.GetItemInfoInstant, itemID)
        return classID == 2 and subClassID == 15
    end

    local weaponCache = {}
    c.weapon = function(ranged, offhand)
        local key = offhand and "o" or ranged and "r" or "m"
        if weaponCache[key] == nil then weaponCache[key] = buildWeapon(c, ranged, offhand) or false end
        return weaponCache[key] or nil
    end

    c.critChance = function(res)
        if res.school == 1 or res.dt then                  -- res.dt: Arcane Shot, Holy Strike ... are attacks, not spells
            if res.ranged or res.dt == 3 then return c.rangedCrit end
            return c.meleeCrit
        end
        local best
        for _, bit_ in ipairs(SCHOOL_BITS) do
            if bit.band(res.school, bit_) ~= 0 then
                local v = c.spellCrit[bit_]
                if v == nil then return nil end
                if not best or v < best then best = v end
            end
        end
        return best
    end

    return c
end

--- Current stats context (rebuilt lazily after the game says something changed).
function DT.GetContext()
    if dirty or not ctx then
        ctx = build()
        dirty = false
        if DT.cache then wipe(DT.cache) end
    end
    return ctx
end

-- ---------------------------------------------------------------------------------------------
-- Role
-- ---------------------------------------------------------------------------------------------
--- Resolve the configured role. "auto" follows class and shapeshift form.
function DT.ResolveRole()
    local role = DT.db.role
    if role ~= "auto" then return role end
    local class = DT.classToken
    local form = call(GetShapeshiftForm) or 0
    if class == "MAGE" or class == "WARLOCK" then return "caster"
    elseif class == "PRIEST" or class == "PALADIN" then return "healer"
    elseif class == "SHAMAN" then return "caster"
    elseif class == "HUNTER" then return "ranged"
    elseif class == "ROGUE" then return "melee"
    elseif class == "WARRIOR" then return (form == 2) and "tank" or "melee"      -- 2 = defensive stance
    elseif class == "DRUID" then
        local id = form > 0 and select(4, call(GetShapeshiftFormInfo, form)) or nil
        if id == 5487 or id == 9634 then return "tank" end                                    -- bear
        if id == 768 then return "melee" end                                    -- cat
        if id == 24858 then return "caster" end                                 -- moonkin
        return "healer"
    end
    return "all"
end

-- ---------------------------------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------------------------------
for _, ev in ipairs({ "PLAYER_LEVEL_UP", "PLAYER_EQUIPMENT_CHANGED", "SPELL_POWER_CHANGED",
                      "COMBAT_RATING_UPDATE", "UPDATE_SHAPESHIFT_FORM", "PLAYER_DAMAGE_DONE_MODS",
                      "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do
    DT.On(ev, Stats.Invalidate)
end
for _, ev in ipairs({ "UNIT_STATS", "UNIT_AURA", "UNIT_ATTACK_POWER", "UNIT_RANGED_ATTACK_POWER",
                      "UNIT_SPELL_HASTE", "UNIT_PET", "UNIT_DAMAGE", "UNIT_RANGEDDAMAGE", "UNIT_ATTACK_SPEED",
                      "UNIT_MAXHEALTH", "UNIT_MAXPOWER" }) do
    DT.On(ev, Stats.Invalidate, "player")
end
for _, ev in ipairs({ "TRAIT_CONFIG_UPDATED", "TRAIT_CONFIG_LIST_UPDATED", "ACTIVE_COMBAT_CONFIG_CHANGED",
                      "TRAIT_NODE_CHANGED", "PLAYER_TALENT_UPDATE", "SPELLS_CHANGED" }) do
    DT.On(ev, Stats.InvalidateTalents)
end

-- ---------------------------------------------------------------------------------------------
-- Diagnostics (slash commands)
-- ---------------------------------------------------------------------------------------------
function DT.DumpStats()
    local c = DT.GetContext()
    local L = DT.L
    local function f(v) return v ~= nil and string.format("%.1f", v) or L["unavailable"] end
    DT.Print(L["Better Tooltip Forever %s, spell data from game build %s"]:format(DT.version or "?", DT.dataBuild or "?"))
    DT.Print(L["class %s  level %d  role %s"]:format(call(UnitClass, "player") or DT.classToken, c.level, L[DT.ResolveRole()]))
    DT.Print(L["healing %s  melee AP %s  ranged AP %s  physical mult %.2f"]:format(f(c.healing), f(c.meleeAP), f(c.rangedAP), c.physMult))
    for _, bit_ in ipairs(SCHOOL_BITS) do
        DT.Print(L["school %d: spell power %s  crit %s"]:format(bit_, f(c.spellPower[bit_]), f(c.spellCrit[bit_])))
    end
    DT.Print(L["talent modifiers: %d   damage/healing multipliers: %d"]:format(#c.mods, #c.mult))
end

--- Print our numbers for a spell next to the game's own description so a player can check them.
function DT.Verify(spellID)
    local c = DT.GetContext()
    local res = DT.Calc.analyze(spellID, c)
    if not res then return DT.Print(DT.L["No data for spell %d"]:format(spellID)) end
    local desc = C_Spell and C_Spell.GetSpellDescription and call(C_Spell.GetSpellDescription, spellID)
    DT.Print(DT.L["Game description: %s"]:format(desc or DT.L["unavailable"]))
    for i, comp in ipairs(res.comps) do
        local parts = {}
        for _, k in ipairs({ "base", "baseMin", "baseMax", "spCoef", "apCoef", "min", "max", "avg", "tick", "ticks", "total" }) do
            if comp[k] ~= nil then parts[#parts + 1] = k .. "=" .. string.format("%.2f", comp[k]) end
        end
        DT.Print(("[%d] %s  %s"):format(i, comp.kind, table.concat(parts, " ")))
    end
end
