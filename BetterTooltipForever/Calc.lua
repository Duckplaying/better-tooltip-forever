-- Better Tooltip Forever: pure calculation engine.
-- No WoW API calls in here: everything comes in through `ctx` so the maths can be unit tested
-- (see tests/). Spell data comes from DT.spells (generated from the Forever DB2 tables).
local _, DT = ...
local Calc = {}
DT.Calc = Calc

local band = bit and bit.band or function() return 0 end
local floor, max, min = math.floor, math.max, math.min

-- Spell effect / aura ids (same numbering as the DB2 SpellEffect table)
local EF_DAMAGE, EF_HEAL, EF_WEAPON_FLAT, EF_WEAPON_FLAT2, EF_WEAPON_PCT, EF_WEAPON_NORM, EF_TRIGGER =
    2, 10, 17, 58, 31, 121, 64
local AU_DOT, AU_HOT, AU_HOT_OBS, AU_LEECH, AU_ABSORB, AU_TRIGGER, AU_DUMMY = 3, 8, 20, 53, 69, 23, 226
local AU_MANA_SHIELD = 97
local EF_LEECH = 9                                       -- Death Coil: damage that also heals the caster
local AU_SHIELD = 15                                     -- damage shield: hurts whoever hits the target

-- SpellModOp values used by aura 107 (flat) / 108 (percent)
local OP = { DAMAGE = 0, DURATION = 1, EFFECT1 = 3, CRIT = 7, ALL = 8, CASTTIME = 10, COOLDOWN = 11,
             EFFECT2 = 12, CRITDMG = 15, DOT = 22, EFFECT3 = 23, COEF = 24 }
Calc.OP = OP
local EFFECT_OP = { [0] = OP.EFFECT1, [1] = OP.EFFECT2, [2] = OP.EFFECT3 }

local AREA_TARGETS = { [7] = true, [15] = true, [16] = true, [20] = true, [22] = true, [24] = true,
                       [28] = true, [30] = true, [31] = true, [33] = true, [54] = true, [132] = true }

Calc.SCHOOL_PHYSICAL = 1

local function round(x) return floor(x + 0.5) end
Calc.round = round

--- Does modifier `m` (mask of 4 words) apply to a spell with family mask `fm`?
local function maskMatches(m, fm)
    if not m or not fm then return false end
    for i = 1, 4 do
        local a, b = m[i] or 0, fm[i] or 0
        if a ~= 0 and b ~= 0 and band(a, b) ~= 0 then return true end
    end
    return false
end
Calc.maskMatches = maskMatches

--- Collect the active talent modifiers that touch `spell`, grouped by SpellModOp.
-- ctx.mods = { {id=spellID, au=107|108, op=n, v=value, m={mask}} ... }
-- `spell.xm`: talents the spell's own text multiplies it by although their class mask does not reach it (Prayer of Mending and
-- Twin Disciplines: "$twinD=$?s1225132[${$1225132m1/100+1)}]"); only their effect 1, the damage / healing %, counts.
local function matches(m, path)
    local byMask = false
    for _, spell in ipairs(path) do
        if spell.xm and m.op == OP.DAMAGE and m.au == 108 then
            for _, id in ipairs(spell.xm) do if id == m.id then return true, true end end
        end
        byMask = byMask or maskMatches(m.m, spell.fm)
    end
    return byMask, false
end

local function matchMods(path, ctx)
    local ops = {}
    for _, m in ipairs(ctx.mods or {}) do
        local matched, explicitFactor = matches(m, path)
        if matched then
            local o = ops[m.op]
            if not o then o = { flat = 0, pct = 0, factor = 1, src = {} }; ops[m.op] = o end
            if explicitFactor then o.factor = o.factor * (1 + m.v / 100)
            elseif m.au == 107 then o.flat = o.flat + m.v
            else o.pct = o.pct + m.v end
            o.src[#o.src + 1] = m.id
        end
    end
    return ops
end

local function applyOp(ops, op, value, usedSet)
    local o = ops[op]
    if not o then return value end
    if usedSet then for _, id in ipairs(o.src) do usedSet[id] = true end end
    return (value + o.flat) * (1 + o.pct / 100) * o.factor
end

--- Value of one effect for the player's level (TrinityCore CalcValue semantics).
local function baseValue(e, spell, level)
    local b = e.b or 0
    local pl = e.pl
    if pl and pl ~= 0 then
        local l = level or 1
        local ml = e.ml or spell.ml                      -- e.ml / e.bl: the number is a linked spell's, with its own levels
        if ml and ml > 0 and l > ml then l = ml end
        l = l - (e.bl or spell.bl or 0)
        if l < 0 then l = 0 end
        b = b + pl * l
    end
    return b
end
Calc.baseValue = baseValue

--- Highest school power for a school mask (multi school spells use the best bonus).
local function schoolPower(ctx, mask)
    if not ctx.spellPower then return nil end
    local best
    for bit_ = 1, 6 do          -- holy=2 fire=4 nature=8 frost=16 shadow=32 arcane=64
        local m = 2 ^ bit_
        if band(mask, m) ~= 0 then
            local p = ctx.spellPower[m]
            if p == nil then return nil end
            if not best or p > best then best = p end
        end
    end
    return best
end

local function classify(e)
    local ef, au = e.ef, e.au or 0
    if ef == EF_DAMAGE or ef == EF_LEECH then return "dmg" end
    if (ef == 6 or ef == 35) and au == AU_SHIELD then return "dmg" end          -- Thorns, Retribution Aura: damage per hit taken
    if ef == EF_HEAL then return "heal" end
    if ef == EF_WEAPON_PCT then return "wpct" end
    if ef == EF_WEAPON_FLAT or ef == EF_WEAPON_FLAT2 then return "wflat" end
    if ef == EF_WEAPON_NORM then return "wnorm" end
    if ef == EF_TRIGGER and e.tr then return "trigger" end
    if ef == 6 or ef == 27 or ef == 35 then          -- 35: an area aura on the party (Tranquility)
        if au == AU_DOT then return "dot" end
        if au == AU_HOT or au == AU_HOT_OBS then return "hot" end
        if au == AU_LEECH then return "leech" end
        if au == AU_ABSORB or au == AU_MANA_SHIELD then return "absorb" end
        if (au == AU_TRIGGER or au == AU_DUMMY) and e.tr then return "trigger" end
        if au == AU_DUMMY and e.lk == 1 then return "dot" end        -- ticks whose damage is read from a linked spell (Consecration)
    end
    return nil
end
Calc.classify = classify

-- Healing-done auras that also raise an absorb, by Blizzard's notes and not by any table: {aura spell = class mask of the
-- spells}. Power Infusion raises Power Word: Shield (hotfix of 2026-12-15).
local ABSORB_TOO = { [10060] = { 1, 0, 0, 0 } }

--- Multiplier of "% damage / healing done" auras for a school mask.
-- * The game's own physical multiplier (`ctx.physMult`, from UnitDamage) already holds every aura that raises Physical damage, and
--   it only holds the ones that work with what is worn. So for a physical spell such an aura is not applied a second time here;
--   the exception is Focused Fire (`pt`), which is a scripted bonus the game does not count.
-- * An aura that needs a worn item (`eq`: item class and subclass mask, from the client's SpellEquippedItems) works only while one
--   is worn. Unless it is on whenever the item is worn (`eg`: Two-Handed Weapon Specialization raising Holy damage, Bastion), it
--   only raises attacks that themselves need that kind of weapon (`spell.rq`): Ranged Weapon Specialization raises Arcane Shot, not
--   Explosive Trap; Wand Specialization raises Shoot, not Fireball.
local function doneMultiplier(ctx, kind, schoolMask, used, spell, physical)
    local m = 1
    for _, a in ipairs(ctx.mult or {}) do
        local applies
        if a.pt and not ctx.petActive then applies = false
        elseif a.au == 79 then applies = (kind ~= "heal" and kind ~= "hot" and kind ~= "absorb")
                                     and band(a.school or 127, schoolMask) ~= 0
                                     and not (physical and not a.pt)
        elseif a.au == 136 then
            applies = kind == "heal" or kind == "hot"
                      or (kind == "absorb" and ABSORB_TOO[a.id] ~= nil and spell ~= nil and maskMatches(ABSORB_TOO[a.id], spell.fm))
        end
        if applies and a.eq then
            local worn = ctx.equipped and ctx.equipped(a.eq.c, a.eq.s)
            applies = worn == true
            if applies and not a.eg then
                local rq = spell and spell.rq
                applies = rq ~= nil and rq.c == a.eq.c and band(rq.s, a.eq.s) ~= 0
            end
        end
        if applies then
            m = m * (1 + a.v / 100)
            if used then used[a.id] = true end
        end
    end
    return m
end

--- Analyse one spell for the current context. `live` (optional) holds facts the game told us about this
-- spell, which win over the stored data: { gcd = seconds }.
-- Returns nil when DT has no data. Otherwise:
--   { id, school, flags, castTime, cooldown, duration, channel, nextSwing, ranged,
--     comps = { comp... }, talents = {spellID...}, crit = {chance, mult} }
function Calc.analyze(spellID, ctx, live)
    local spell = DT.spells[spellID]
    if not spell or not spell.e then return nil end
    local path = { spell }
    local ops = matchMods(path, ctx)
    local used = {}
    local flags = spell.f or 0
    local res = {
        id = spellID, school = spell.sc or 0, flags = flags,
        channel = band(flags, 2) ~= 0, ranged = band(flags, 4) ~= 0, nextSwing = band(flags, 8) ~= 0,
        comps = {},
    }

    local ct = (spell.ct or 0)
    res.gcd = (live and live.gcd) or (spell.gc and spell.gc > 0 and spell.gc / 1000) or nil   -- data stores it only when not 1.5 s
    res.castTime = max(0, applyOp(ops, OP.CASTTIME, ct, used)) / 1000
    local cd = spell.cd or 0
    res.cooldown = cd > 0 and max(0, applyOp(ops, OP.COOLDOWN, cd, used)) / 1000 or 0
    local du = spell.du or 0
    if spell.dr then du = min(du + spell.dr * 5, spell.dm or (du + spell.dr * 5)) end     -- Rupture: shown at 5 combo points
    res.duration = du > 0 and applyOp(ops, OP.DURATION, du, used) / 1000 or 0
    res.dt = spell.dt

    local critOps = Calc.addEffects(res, spell, spell.e, ctx, ops, used, path)
    if #res.comps == 0 then return nil end

    -- crit
    local chance = critOps and ctx.critChance and ctx.critChance(res)
    if chance then
        chance = max(0, min(100, applyOp(critOps, OP.CRIT, chance, used)))
        local physical = res.school == Calc.SCHOOL_PHYSICAL or res.dt ~= nil   -- a melee or ranged attack of any school
        local mult = physical and 2.0 or 1.5
        local o = critOps[OP.CRITDMG]
        if o then
            for _, id in ipairs(o.src) do used[id] = true end
            mult = 1 + (mult - 1) * (1 + o.pct / 100)
        end
        res.crit = { chance = chance, mult = mult }
    end

    res.talents = {}
    for id in pairs(used) do res.talents[#res.talents + 1] = id end
    table.sort(res.talents)
    return res
end

--- One swing of the weapon in one hand: `parts` is what the spell's weapon effects add up to.
local function weaponComp(res, spell, ctx, ops, used, parts, offhand)
    local flat = parts.inside * parts.pct / 100 + parts.outside      -- "(weapon + 28) x 250%" is shown as "250% + 70"
    local comp = { kind = "weapon", school = spell.sc or res.school, normalized = parts.normalized, pct = parts.pct, flat = flat,
                   perStack = parts.perStack, onHit = parts.perStack,    -- Lacerate: this much per stack already on the target; no total / DPS / crit
                   offhand = offhand }
    local w
    if ctx.weapon then w = ctx.weapon(res.ranged, offhand) end
    comp.available = (w ~= nil)
    local bonus = 0
    if parts.sp ~= 0 and comp.school ~= Calc.SCHOOL_PHYSICAL then     -- Holy Strike, Seal of Command: Holy damage with a coefficient
        comp.spCoef, comp.apCoef, comp.powerKind = parts.sp, 0, "dmg"
        comp.power = schoolPower(ctx, comp.school)
        if comp.power == nil then comp.available = false end
        bonus = (comp.power or 0) * parts.sp
        comp.spBonus = bonus
    end
    if w then
        local ap = w.ap or 0
        local speed = parts.normalized and (w.normSpeed or w.speed) or w.baseSpeed or w.speed     -- haste does not change a hit
        local apTerm = (ap + (parts.xap or 0)) / DT.Rule("attackPowerPerDps") * (speed or 0) * (w.apMult or 1)     -- off hand: half
        local mult = w.pct or ctx.physMult or 1
        local mn = applyOp(ops, OP.DAMAGE, (w.min + apTerm) * parts.pct / 100 + flat, used) * mult + bonus
        local mx = applyOp(ops, OP.DAMAGE, (w.max + apTerm) * parts.pct / 100 + flat, used) * mult + bonus
        comp.min, comp.max, comp.avg = mn, mx, (mn + mx) / 2
        comp.apTerm, comp.speed, comp.weaponMin, comp.weaponMax = apTerm, speed, w.min, w.max
        if res.nextSwing then
            comp.extra = comp.avg - ((w.min + w.max) / 2 + ap / DT.Rule("attackPowerPerDps") * (w.baseSpeed or w.speed)) * mult
        end
        comp.apKind = res.ranged and "rap" or "ap"
        comp.ap = ap
        if (parts.hits or 1) > 1 then                  -- Windfury Weapon: two extra attacks
            comp.channelHits, comp.hits = true, parts.hits
            comp.minAll, comp.maxAll, comp.totalAll = mn * parts.hits, mx * parts.hits, comp.avg * parts.hits
        end
    end
    res.comps[#res.comps + 1] = comp
    return comp
end

local function sumWeapon(res, effects, spell, ctx, ops, used)
    local parts = { pct = nil, inside = 0, outside = 0, sp = 0, normalized = false, perStack = false }
    local have = false
    for _, e in ipairs(effects) do
        local k = classify(e)
        if k == "wpct" or k == "wflat" or k == "wnorm" then
            have = true
            local raw = baseValue(e, spell, ctx.level)
            if e.dg and ctx.daggerMain and ctx.daggerMain() then raw = e.dg end     -- Ghostly Strike, Hemorrhage
            local value = applyOp(ops, OP.ALL, raw, used)
            value = applyOp(ops, EFFECT_OP[e.ix or 0], value, used)
            if e.xap then                              -- Windfury: a whole swing with this much more attack power
                parts.xap, parts.pct, parts.hits, parts.onHit = value, 100, e.xn, true
            elseif k == "wpct" then
                parts.pct = (parts.pct or 0) + value
                parts.perStack = parts.perStack or e.st == 1
                parts.onHit = parts.onHit or e.oh == 1
                if e.sp and e.sp ~= 1 then parts.sp = parts.sp + e.sp end
            else
                if e.fx then parts.inside = parts.inside + value else parts.outside = parts.outside + value end
                if e.sp and e.sp ~= 1 then parts.sp = parts.sp + e.sp end
                parts.normalized = parts.normalized or k == "wnorm"
            end
        end
    end
    if not have then return end
    parts.pct = parts.pct or 100
    local first = weaponComp(res, spell, ctx, ops, used, parts, spell.wh == 2)        -- Shank, Mutilate's second blow
    if parts.onHit then first.onHit, first.proc = true, true end                      -- Seal of Command: a proc, its damage is shown
    if spell.wh == 3 and ctx.weapon and ctx.weapon(false, true) then                  -- Whirlwind, while dual wielding
        weaponComp(res, spell, ctx, ops, used, parts, true)
    end
    return first
end

function Calc.CanCrit(c)
    return c and c.available and c.avg and not (c.periodic or c.onHit or c.cap or c.event or c.noCrit or c.from or c.kind == "absorb")
end

function Calc.addEffects(res, spell, effects, ctx, ops, used, path)
    local weapon = sumWeapon(res, effects, spell, ctx, ops, used)
    local critOps = Calc.CanCrit(weapon) and ops
    for _, e in ipairs(effects) do
        local kind = classify(e)
        if kind == "trigger" and e.jd == 1 then        -- a seal's Judgement: a cast of its own, with its own talents
            local sub = DT.spells[e.tr]
            if sub and sub.e then
                res.from, res.baseScale, res.stunned = e.tr, e.jm, e.stun == 1
                Calc.addEffects(res, sub, sub.e, ctx, matchMods({ sub }, ctx), used, { sub })
                res.from, res.baseScale, res.stunned = nil, nil, nil
            end
        elseif kind == "trigger" then
            local sub = DT.spells[e.tr]
            if sub and sub.e and #path < 3 then
                local before = #res.comps
                -- ticks of the parent drive how often the triggered spell lands
                local ticks
                if (e.pe or 0) > 0 and res.duration > 0 then ticks = max(1, round(res.duration / (e.pe / 1000))) end
                path[#path + 1] = sub
                local childCrit = Calc.addEffects(res, sub, sub.e, ctx, matchMods(path, ctx), used, path)
                path[#path] = nil
                critOps = critOps or childCrit
                for i = before + 1, #res.comps do
                    local c = res.comps[i]
                    if ticks and c.kind ~= "weapon" and not c.periodic then
                        -- direct damage of a triggered spell fired every tick = a channel
                        c.perHit = c.avg and c.avg or c.tick
                        c.hits, c.hitPeriod = ticks, (e.pe or 0) / 1000
                        c.channelHits = true
                        if c.avg then
                            c.totalAll = c.avg * ticks
                            c.minAll, c.maxAll = c.min * ticks, c.max * ticks
                        end
                    end
                end
            end
        elseif kind == "dmg" or kind == "heal" or kind == "dot" or kind == "hot" or kind == "absorb" or kind == "leech" then
            local comp = Calc.effectComp(res, spell, e, kind, ctx, ops, used)
            if comp then
                res.comps[#res.comps + 1] = comp
                if not critOps and Calc.CanCrit(comp) then critOps = ops end
            end
        end
    end
    return critOps
end

function Calc.effectComp(res, spell, e, kind, ctx, ops, used)
    local school = spell.sc or res.school or 0
    local periodic = (kind == "dot" or kind == "hot" or kind == "leech")
    local healKind = (kind == "heal" or kind == "hot" or kind == "absorb")
    local physical = school == Calc.SCHOOL_PHYSICAL
    local ix = e.ix or 0

    local base = baseValue(e, spell, ctx.level) * (res.baseScale or 1)
    local noWeapon
    if e.ws then                                             -- Flametongue: this much times the main hand's speed
        local w
        if ctx.weapon then w = ctx.weapon(false) end
        noWeapon = w == nil
        base = base * e.ws * (w and (w.baseSpeed or w.speed) or 0)
    end
    local width = (e.v or 0) * base
    base = applyOp(ops, OP.ALL, base, used)
    if EFFECT_OP[ix] then base = applyOp(ops, EFFECT_OP[ix], base, used) end

    local comp = { kind = kind, periodic = periodic, school = school, base = base, ix = ix,
                   channel = res.channel, area = (e.rd or 0) > 0 and AREA_TARGETS[e.tg or 0] or false,
                   radius = e.rd, chain = (e.ch or 0) > 1 and e.ch or nil, chainAmp = e.ca }

    -- combo point finishers
    local cpStep = e.cp
    -- coefficients
    local sp = (not physical) and (e.sp or 0) or 0
    local apc = e.ap or 0
    if e.apd and ctx.defensive then apc = e.apd end     -- Revenge: a smaller share while in Defensive Stance
    local apcp = e.apcp or 0               -- attack power share per combo point (Ferocious Bite, Rip); `apcap` = combo points that count
    local coefMod = ops[OP.COEF]
    if coefMod then
        for _, id in ipairs(coefMod.src) do used[id] = true end
        sp = sp * (1 + coefMod.pct / 100)
        apc = apc * (1 + coefMod.pct / 100)
        apcp = apcp * (1 + coefMod.pct / 100)
    end
    comp.spCoef, comp.apCoef, comp.apCpCoef = sp, apc, apcp
    comp.estimate = (e.est == 1)           -- the share is a community estimate, not something Blizzard published
    comp.noScaling = (sp == 0 and apc == 0 and apcp == 0)
    -- Physical effects without an AP coefficient in the data: the game does scale many of them
    -- (e.g. Eviscerate) but the table has no number. Say so instead of inventing one.
    comp.unknownCoef = physical and apc == 0 and apcp == 0 and (kind == "dmg" or kind == "dot" or kind == "leech")
    -- healing and holy shields follow the bonus healing; any other school's absorb (Frost Ward: "$SPFR*0.1") follows that
    -- school's spell power
    local usesHealing = healKind and not (kind == "absorb" and school ~= 2 and school ~= 0)
    comp.powerKind = usesHealing and "heal" or "dmg"
    local viaRanged = res.ranged or e.rp == 1          -- e.rp: the spell text says "ranged attack power" (Summon Hawk)
    comp.apKind = viaRanged and "rap" or "ap"
    comp.cap = (e.cap == 1)                             -- Death Mark: the most the stored damage can be, not damage per cast
    comp.stored = e.sr                                  -- ... and the share of the damage dealt that is stored, per combo point
    comp.event = (e.ev == 1)                            -- Prayer of Mending: the heal comes when the target takes damage, once per jump
    if e.hp then                                        -- Templar's Bulwark: a share of maximum health
        base = e.hp * (ctx.maxHealth or 0)
        comp.base, comp.noScaling = base, false
    elseif e.wdps then                                  -- Hammer of the Righteous: times the main hand's damage per second
        local w
        if ctx.weapon then w = ctx.weapon(false) end
        local apTerm = w and (w.ap or 0) / DT.Rule("attackPowerPerDps") * (w.baseSpeed or w.speed) or 0
        local per = applyOp(ops, OP.ALL, e.wdps, used)
        local speed = w and (w.baseSpeed or w.speed)
        base = w and per * ((w.min + w.max) / 2 + apTerm) / speed or 0
        width = w and per * (w.max - w.min) / speed or 0
        comp.base, comp.noScaling = base, false
    end
    comp.onHit = (e.au == AU_SHIELD) or e.oh == 1       -- damage shield / weapon poison: no cast, no DPS, no crit, dealt when something is hit

    local power
    if sp ~= 0 then
        if usesHealing then power = ctx.healing else power = schoolPower(ctx, school ~= 0 and school or 126) end
    end
    local ap
    if apc ~= 0 or apcp ~= 0 then
        if viaRanged then ap = ctx.rangedAP else ap = ctx.meleeAP end
    end
    comp.available = (sp == 0 or power ~= nil) and ((apc == 0 and apcp == 0) or ap ~= nil)
    if noWeapon or (e.hp and not ctx.maxHealth) or (e.wdps and not (ctx.weapon and ctx.weapon(false))) then comp.available = false end
    comp.from, comp.stunned, comp.rage, comp.perRage = res.from, res.stunned, e.rage, e.pr == 1
    local bonusSP = (power or 0) * sp
    if e.mm and sp ~= 0 then                            -- Arcane Wrath: a share of maximum mana counts as spell damage
        if ctx.maxMana then bonusSP = bonusSP + e.mm * ctx.maxMana * sp else comp.available = false end
    end
    local bonusAP = (ap or 0) * apc
    local function apAt(n)                 -- the per combo point part at n combo points (only up to `apcap` count)
        local counted = e.apcap and min(n, e.apcap) or n
        return (ap or 0) * apcp * counted
    end
    comp.power, comp.ap, comp.spBonus, comp.apBonus = power, ap, bonusSP, bonusAP

    local opDmg = periodic and OP.DOT or OP.DAMAGE
    local mult = doneMultiplier(ctx, kind, school ~= 0 and school or 126, used, spell, physical)
    local o = ops[opDmg]
    if o then
        for _, id in ipairs(o.src) do used[id] = true end
        mult = mult * (1 + o.pct / 100) * o.factor
    end
    if physical then mult = mult * (ctx.physMult or 1) end
    if comp.cap then                                    -- "(... ) x (1 + $mcrit / 100)": the cap grows with the melee crit chance
        mult = 1 + (ctx.meleeCrit or 0) / 100
        if ctx.meleeCrit == nil then comp.available = false end
    end
    if e.hp then mult = 1 end                           -- "equal to ... maximum health": nothing raises it
    comp.noCrit = e.hp ~= nil
    comp.mult = mult
    comp.per10 = (sp ~= 0) and (10 * sp * mult) or nil

    local function totals(b, extra)
        local avg = (b + bonusSP + bonusAP + (extra or 0)) * mult
        local half = width / 2 * mult
        return avg - half, avg + half, avg
    end

    if periodic or kind == "absorb" then
        local period = (e.pe or 0) / 1000
        local duration = res.duration
        if periodic and spell ~= DT.spells[res.id] and (spell.du or 0) > 0 then    -- Pounce: the bleed's own time, not the stun's
            duration = applyOp(ops, OP.DURATION, spell.du, used) / 1000
        end
        comp.duration = periodic and duration or nil
        local ticks
        if periodic and period > 0 and duration > 0 then ticks = max(1, round(duration / period)) + (e.ip == 1 and 1 or 0) end
        if kind == "absorb" then
            comp.min, comp.max, comp.avg = totals(base)
            comp.periodic = false
        else
            comp.tick = (base + bonusSP + bonusAP) * mult
            if cpStep and cpStep ~= 0 and ticks then       -- Rip: every combo point adds to each tick; shown at 5, listed for 1-5
                comp.combo = {}
                for n = 1, 5 do
                    local t = (base + cpStep * n + bonusSP + bonusAP + apAt(n)) * mult
                    local count = ticks
                    if spell.dr then                       -- Rupture: every combo point also makes it last longer
                        local ms = min(spell.du + spell.dr * n, spell.dm or (spell.du + spell.dr * n))
                        count = max(1, round(applyOp(ops, OP.DURATION, ms, used) / 1000 / period))
                    end
                    comp.combo[n] = { min = t * count, max = t * count, avg = t * count, tick = t, ticks = count }
                end
                comp.cpStep = cpStep
                comp.tick = comp.combo[5].tick
            end
            comp.ticks, comp.period = ticks, period
            comp.total = ticks and comp.tick * ticks or nil
            comp.perTickBase = base
        end
    elseif cpStep and cpStep ~= 0 then
        comp.combo = {}
        for n = 1, 5 do
            local b = base + cpStep * n
            local mn, mx, av = totals(b, apAt(n))
            comp.combo[n] = { min = mn, max = mx, avg = av }
        end
        comp.cpStep = cpStep
        comp.min, comp.max, comp.avg = comp.combo[5].min, comp.combo[5].max, comp.combo[5].avg
    else
        comp.min, comp.max, comp.avg = totals(base)
    end
    comp.baseMin, comp.baseMax = base - width / 2, base + width / 2

    -- a channel of identical hits written in the data (Penance: 3 hits over its 2 seconds)
    if e.nh and e.nh > 1 and comp.avg and not periodic then
        comp.hits, comp.hitPeriod = e.nh, (e.ph or 1000) / 1000
        comp.hitSpan = (e.nh - 1) * comp.hitPeriod                       -- first hit at once, last one at the end
        comp.perHit, comp.channelHits = comp.avg, true
        comp.totalAll = comp.avg * e.nh
        comp.minAll, comp.maxAll = comp.min * e.nh, comp.max * e.nh
    end

    -- chain: each jump multiplies by the amplitude
    if comp.chain and comp.avg then
        local amp = e.ca or 1
        local sumAvg, sumMin, sumMax, f = 0, 0, 0, 1
        for _ = 1, comp.chain do
            sumAvg, sumMin, sumMax = sumAvg + comp.avg * f, sumMin + comp.min * f, sumMax + comp.max * f
            f = f * amp
        end
        comp.chainAvg, comp.chainMin, comp.chainMax = sumAvg, sumMin, sumMax
    end
    return comp
end

--- Damage / healing per second for a result. Returns value, basis ("duration"|"cooldown"|"cast"|"swing"|"channel"), seconds
function Calc.perSecond(res, comp, ctx)
    if comp.event then return nil end
    local duration = comp.duration or res.duration
    if comp.periodic and comp.total and duration > 0 then
        return comp.total / duration, "duration", duration
    end
    local avg = comp.avg
    if not avg then return nil end
    if res.id == 75 and comp.kind == "weapon" then     -- Auto Shot repeats at the live ranged attack speed
        if comp.speed and comp.speed > 0 then return avg / comp.speed, "swing", comp.speed end
        return nil
    end
    if comp.channelHits and comp.hits and comp.hitPeriod then
        local span = comp.hitSpan or comp.hits * comp.hitPeriod
        return comp.totalAll / span, "channel", span
    end
    if res.nextSwing then
        local w = ctx.weapon and ctx.weapon(false)
        if w and w.speed and w.speed > 0 then return comp.extra and comp.extra / w.speed or nil, "swing", w.speed end
        return nil
    end
    local gcd = res.gcd or ctx.gcd or 1.5          -- the spell's own global cooldown (energy users: 1.0), else the default
    local t = max(res.castTime or 0, gcd)
    if res.cooldown and res.cooldown > t then return avg / res.cooldown, "cooldown", res.cooldown end
    if comp.kind == "weapon" and comp.speed and (res.castTime or 0) == 0 and res.cooldown == 0 then
        return avg / max(gcd, 1), "cast", max(gcd, 1)
    end
    return avg / t, "cast", t
end
