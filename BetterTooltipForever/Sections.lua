-- Better Tooltip Forever: turns an analysis (Calc.analyze) into the lines shown in the tooltip.
-- Pure text building: no frames, no game API (spell names / costs are injected via `opts`).
local _, DT = ...
local Sections = {}
DT.Sections = Sections

local floor = math.floor
local function round(x) return floor(x + 0.5) end

-- ---------------------------------------------------------------------------------------------
-- School colours, keyed by the school's bit mask. SCHOOL_COLORS belongs to the "schools" theme, which colours every
-- damage number by its school. PLAIN_SCHOOL_COLORS is what the other themes use for a spell's name and the school
-- lines of items; their damage numbers have the theme's own colours.
-- ---------------------------------------------------------------------------------------------
Sections.SCHOOL_COLORS = {
    [1]  = { 0.80, 0.62, 0.42 },      -- physical: tan
    [2]  = { 1.00, 0.90, 0.25 },      -- holy: yellow
    [4]  = { 1.00, 0.28, 0.20 },      -- fire: red
    [8]  = { 0.30, 0.90, 0.30 },      -- nature: green
    [16] = { 0.40, 0.80, 1.00 },      -- frost: light blue
    [32] = { 0.67, 0.43, 1.00 },      -- shadow: purple
    [64] = { 1.00, 0.52, 0.88 },      -- arcane: pink
}
Sections.PLAIN_SCHOOL_COLORS = {
    [1] = { 0.90, 0.80, 0.50 }, [2] = { 1.00, 0.90, 0.50 }, [4] = { 1.00, 0.50, 0.25 },
    [8] = { 0.30, 1.00, 0.30 }, [16] = { 0.50, 1.00, 1.00 }, [32] = { 0.65, 0.55, 1.00 },
    [64] = { 1.00, 0.50, 1.00 },
}

--- The colour of a school mask in `palette` (default: the "schools" theme's), or nil when the mask names none. A
-- spell of two schools takes the lower bit: Frostfire is shown as Fire.
function Sections.SchoolColor(mask, palette)
    mask = mask or 0
    local b = 1
    for _ = 1, 7 do                                  -- 1 2 4 8 16 32 64
        if bit.band(mask, b) ~= 0 then return (palette or Sections.SCHOOL_COLORS)[b] end
        b = b * 2
    end
end

-- The names of the schools are the client's own (SPELL_SCHOOL<n>_CAP, see Locales/enUS.lua), keyed by the school's bit.
local SCHOOL_KEYS = { [1] = "Physical", [2] = "Holy", [4] = "Fire", [8] = "Nature", [16] = "Frost", [32] = "Shadow", [64] = "Arcane" }

--- The names of the schools in a mask, each in its own colour of `palette`, joined by " / " (Frostfire: "Fire / Frost"),
-- or nil when the mask names no school.
function Sections.SchoolText(mask, palette, dim)
    mask = tonumber(mask) or 0
    local names = {}
    local b = 1
    for _ = 1, 7 do
        if bit.band(mask, b) ~= 0 then
            local c = (palette or Sections.SCHOOL_COLORS)[b]
            local name = DT.L[SCHOOL_KEYS[b]]
            names[#names + 1] = c and string.format("|cff%02x%02x%02x%s|r", c[1] * 255, c[2] * 255, c[3] * 255, name) or name
        end
        b = b * 2
    end
    if #names == 0 then return nil end
    return table.concat(names, "|cff" .. (dim or "9d9d9d") .. " / |r")
end

-- ---------------------------------------------------------------------------------------------
-- Themes. One set of colours (hex, no "#") that every tooltip kind shares:
--   label / value / dim / warn   the words of the breakdown lines
--   dmg / heal / coef / crit     the numbers in them
--   num                          the numbers in a spell's description
--   stat                         the four groups of an item's stat lines: attributes, spell, defence, attack
--   schools (optional)           a school palette: damage is then coloured by school (dmg is for a school not known)
-- ---------------------------------------------------------------------------------------------
Sections.THEMES = {
    schools  = { name = "School colours", label = "ffd100", value = "ffffff", dim = "9d9d9d", warn = "ff7070",
                 dmg = "cc9e6b", heal = "4cff4c", coef = "69ccf0", crit = "ffff66", num = "ffd100",
                 stat = { "ffed8c", "73bfff", "ccb273", "ff9447" }, schools = Sections.SCHOOL_COLORS },
    classic  = { name = "Classic",       label = "ffd100", value = "ffffff", dim = "9d9d9d", warn = "ff7070",
                 dmg = "ff8040", heal = "4cff4c", coef = "69ccf0", crit = "ffff66", num = "ffd100",
                 stat = { "ffed8c", "73bfff", "ccb273", "ff9447" } },
    pastel   = { name = "Pastel",        label = "f5d77e", value = "f2f2f2", dim = "a8a8b8", warn = "ff9a9a",
                 dmg = "ffb38a", heal = "9ef0b0", coef = "a9d6ff", crit = "fff0a0", num = "f5d77e",
                 stat = { "f7e9a8", "a9d6ff", "d8c9a0", "ffc59a" } },
    mono     = { name = "Monochrome",    label = "d0d0d0", value = "ffffff", dim = "808080", warn = "ffffff",
                 dmg = "ffffff", heal = "ffffff", coef = "c0c0c0", crit = "ffffff", num = "ffffff",
                 stat = { "e0e0e0", "c0c0c0", "a8a8a8", "d0d0d0" } },
    contrast = { name = "High contrast", label = "ffff00", value = "ffffff", dim = "c0c0c0", warn = "ff3030",
                 dmg = "ff6000", heal = "00ff00", coef = "00e5ff", crit = "ffff00", num = "ffff00",
                 stat = { "ffff00", "00e5ff", "ffd080", "ff8000" } },
    ocean    = { name = "Ocean",         label = "5fd3e6", value = "ffffff", dim = "8aa4b0", warn = "ff8a80",
                 dmg = "ff9f6b", heal = "5be3b0", coef = "6ab7ff", crit = "ffe66d", num = "7fe0f0",
                 stat = { "9fe8ff", "6ab7ff", "8fb8c9", "ffb07a" } },
    forest   = { name = "Forest",        label = "b5d86b", value = "f4f7ec", dim = "9aa88c", warn = "ff8f6b",
                 dmg = "e8a057", heal = "6fe07a", coef = "8fd3a8", crit = "f2e56b", num = "c9e87a",
                 stat = { "d9ec9a", "8fd3c8", "b9b58a", "e8a96a" } },
    ember    = { name = "Ember",         label = "ffb04d", value = "fff4e6", dim = "b09a88", warn = "ff5a4d",
                 dmg = "ff7a3d", heal = "a6e86b", coef = "ffc980", crit = "ffe14d", num = "ff9f4d",
                 stat = { "ffd27a", "ffb08a", "d9a066", "ff7a3d" } },
    royal    = { name = "Royal",         label = "c8a2ff", value = "ffffff", dim = "a99cc0", warn = "ff7a9c",
                 dmg = "ff9a6b", heal = "8be8b0", coef = "9db7ff", crit = "ffd86b", num = "e0c068",
                 stat = { "e6d28a", "b69cff", "c4aa7a", "ff9a8a" } },
    sunset   = { name = "Sunset",        label = "ff9ec4", value = "fff6f0", dim = "bba3ad", warn = "ff6b6b",
                 dmg = "ffa05a", heal = "9be8a8", coef = "ffc07a", crit = "ffe48a", num = "ffb48a",
                 stat = { "ffd0a0", "ff9ec4", "d9a8a0", "ff8a6a" } },
    frost    = { name = "Frost",         label = "a9e4ff", value = "f5fbff", dim = "93a8b8", warn = "ff9aa8",
                 dmg = "ffb08a", heal = "9ef0d0", coef = "8fd0ff", crit = "f0f8a0", num = "c4f0ff",
                 stat = { "d8f4ff", "8fd0ff", "aab8c4", "ffc0a0" } },
    sepia    = { name = "Sepia",         label = "d9b87a", value = "f3ead8", dim = "a89878", warn = "e0806a",
                 dmg = "e09a5a", heal = "a8c878", coef = "c8b890", crit = "f0d890", num = "e8c27a",
                 stat = { "ecd9a0", "c8b890", "bfa878", "e0a060" } },
    neon     = { name = "Neon",          label = "ff2bd6", value = "ffffff", dim = "9a8fb8", warn = "ff3355",
                 dmg = "ff7a1a", heal = "22ff88", coef = "22e6ff", crit = "fff01a", num = "22e6ff",
                 stat = { "fff01a", "22e6ff", "ff2bd6", "ff7a1a" } },
    -- the Okabe-Ito palette: told apart by people who cannot tell red from green
    colorblind = { name = "Colour-blind friendly", label = "f0e442", value = "ffffff", dim = "b0b0b0", warn = "d55e00",
                   dmg = "d55e00", heal = "56b4e9", coef = "cc79a7", crit = "f0e442", num = "f0e442",
                   stat = { "f0e442", "56b4e9", "009e73", "e69f00" } },
}
Sections.THEME_ORDER = { "schools", "classic", "pastel", "mono", "contrast", "ocean", "forest", "ember", "royal", "sunset", "frost",
                         "sepia", "neon", "colorblind" }

--- The theme a saved choice names (the classic one for a name we do not know).
function Sections.Theme(id) return Sections.THEMES[id] or Sections.THEMES.classic end

--- The school palette a theme uses for spell names and the school lines of items.
function Sections.Palette(id) return Sections.Theme(id).schools or Sections.PLAIN_SCHOOL_COLORS end

-- ---------------------------------------------------------------------------------------------
-- Roles decide which sections exist; the player's own switches then narrow it down.
-- ---------------------------------------------------------------------------------------------
Sections.ORDER = { "base", "per10", "total", "tick", "dps", "crit", "efficiency", "attack" }   -- the order of the lines
Sections.ROLE_SECTIONS = {
    caster = { base = true, per10 = true, total = true, tick = true, dps = true, crit = true, efficiency = true },
    healer = { base = true, per10 = true, total = true, tick = true, dps = true, crit = true, efficiency = true },
    tank   = { base = true, total = true, tick = true, dps = true, crit = true, attack = true },
    melee  = { base = true, total = true, tick = true, dps = true, crit = true, efficiency = true, attack = true },
    ranged = { base = true, total = true, tick = true, dps = true, crit = true, efficiency = true, attack = true },
    all    = { base = true, per10 = true, total = true, tick = true, dps = true, crit = true, efficiency = true, attack = true },
}
-- Without the detail key (compact) no section is shown: the tooltip is the game's description only.

-- ---------------------------------------------------------------------------------------------
-- Formatting helpers
-- ---------------------------------------------------------------------------------------------
local function amount(x) return string.format("%d", round(x)) end
local function oneDecimal(x)
    local s = string.format("%.1f", x):gsub("%.0$", "")
    if _G.DECIMAL_SEPERATOR == "," then return (s:gsub("%.", ",")) end
    return s
end
local function pct(x) return oneDecimal(x * 100) .. "%" end
local function range(lo, hi)
    local a, b = round(lo), round(hi)
    if a == b then return tostring(a) end
    return a .. "-" .. b
end
Sections.fmt = { amount = amount, oneDecimal = oneDecimal, pct = pct, range = range }

local function paint(theme, key, text) return "|cff" .. theme[key] .. text .. "|r" end

--- A damage amount: in the colour of its school with a theme that has school colours, otherwise (or when the school
-- is not known) in the theme's damage colour.
local function damage(theme, school, text)
    local c = theme.schools and Sections.SchoolColor(school, theme.schools)
    if not c then return paint(theme, "dmg", text) end
    return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) .. text .. "|r"
end

local function powerLabel(L, comp)
    local s = comp.spCoef ~= 0 and (comp.powerKind == "heal" and L["of Spell Healing"] or L["of Spell Damage"]) or nil
    local a = (comp.apCoef ~= 0 or (comp.apCpCoef or 0) ~= 0) and (comp.apKind == "rap" and L["of Ranged Attack Power"] or L["of Attack Power"]) or nil
    return s, a
end

local function isHeal(comp) return comp.kind == "heal" or comp.kind == "hot" or comp.kind == "absorb" end

--- An amount of a component: healing in the theme's healing colour, damage in its school's.
local function tint(theme, comp, text)
    if isHeal(comp) then return paint(theme, "heal", text) end
    return damage(theme, comp.school, text)
end

--- " (Off Hand)" for a blow of the off hand, " (Main Hand)" for the other one of a spell that swings both, and the name of
-- the Judgement for what a seal's Judgement does. The words are the game's own.
local function handLabel(res, c)
    if c.from then
        local name = res.spellName and res.spellName(c.from) or ("#" .. c.from)
        if c.stunned then name = name .. ", " .. (_G.LOSS_OF_CONTROL_DISPLAY_STUN or "Stunned") end
        return " (" .. name .. ")"
    end
    if c.kind ~= "weapon" then return "" end
    if c.offhand then return " (" .. (_G.INVTYPE_WEAPONOFFHAND or "Off Hand") .. ")" end
    for _, other in ipairs(res.comps) do
        if other.offhand then return " (" .. (_G.INVTYPE_WEAPONMAINHAND or "Main Hand") .. ")" end
    end
    return ""
end

-- ---------------------------------------------------------------------------------------------
-- Section builders. Each takes (res, ctx, opts, L, T) and returns a list of strings.
-- ---------------------------------------------------------------------------------------------
local builders = {}

function builders.base(res, ctx, opts, L, T)
    local out = {}
    for _, c in ipairs(res.comps) do
        local label
        if c.kind == "weapon" then label = L["Weapon Damage"]
        elseif c.kind == "heal" then label = L["Base Healing"]
        elseif c.kind == "hot" then label = L["Base Healing per Tick"]
        elseif c.kind == "absorb" then label = L["Base Absorb"]
        elseif c.periodic then label = L["Base Damage per Tick"]
        elseif c.cap then label = L["Damage cap"]
        elseif c.onHit then label = L["Base Damage per Hit"]
        else label = L["Base Damage"] end

        local value
        if c.kind == "weapon" then
            value = string.format("%d%%", round(c.pct))
            if c.flat and c.flat ~= 0 then value = value .. " + " .. amount(c.flat) end
            if T.schools then value = tint(T, c, value) end           -- (the other themes leave it white)
            if c.spCoef then
                value = value .. " + " .. paint(T, "coef", pct(c.spCoef) .. " " .. L["of Spell Damage"])
                if c.available then value = value .. paint(T, "dim", " (+" .. amount(c.spBonus) .. ")") end
            end
            if c.perStack then value = value .. " " .. paint(T, "dim", L["per existing stack"]) end
        else
            if c.periodic then value = amount(c.base) else value = range(c.baseMin, c.baseMax) end
            value = tint(T, c, value)
            if c.perRage then value = value .. paint(T, "dim", " \195\151 " .. (_G.RAGE or "Rage")) end
            if c.rage then value = value .. " + " .. tint(T, c, amount(c.rage)) .. paint(T, "dim", " \195\151 " .. (_G.RAGE or "Rage")) end
            if c.cpStep then value = value .. paint(T, "dim", " + " .. amount(c.cpStep) .. " " .. L["per combo point"]) end
            local sLbl, aLbl = powerLabel(L, c)
            if sLbl then
                value = value .. " + " .. paint(T, "coef", pct(c.spCoef) .. " " .. sLbl)
                if c.available and c.power then value = value .. paint(T, "dim", " (+" .. amount(c.spBonus) .. ")") end
            end
            if aLbl then
                local perCp = (c.apCpCoef or 0) ~= 0
                value = value .. " + " .. paint(T, "coef", pct(perCp and c.apCpCoef or c.apCoef) .. " " .. aLbl
                    .. (perCp and (" " .. L["per combo point"]) or ""))
                if c.available and c.ap and not perCp then value = value .. paint(T, "dim", " (+" .. amount(c.apBonus) .. ")") end
            end
            if c.stored then value = value .. paint(T, "dim", " (" .. string.format(L["%d%% of the damage stored per combo point"], c.stored) .. ")") end
            if c.unknownCoef then
                value = value .. " " .. paint(T, "warn", "(" .. L["Coefficient unknown"] .. ")")
            elseif c.estimate then
                value = value .. " " .. paint(T, "warn", "(" .. L["community estimate"] .. ")")
            elseif c.noScaling then
                value = value .. " " .. paint(T, "dim", "(" .. L["does not scale"] .. ")")
            end
            if c.periodic and c.period and c.period > 0 then
                value = value .. paint(T, "dim", ", " .. string.format(L["every %s sec"], oneDecimal(c.period)))
            end
        end
        out[#out + 1] = paint(T, "label", label .. handLabel(res, c) .. ":") .. " " .. value
    end
    return out
end

function builders.per10(res, ctx, opts, L, T)
    local out = {}
    for _, c in ipairs(res.comps) do
        if c.per10 and c.available and not c.from then
            local heal = c.powerKind == "heal"
            local label = heal and L["Per 10 Spell Healing"] or L["Per 10 Spell Damage"]
            local value
            if c.periodic and c.ticks then
                value = string.format(L["+%s per tick (+%s in total)"], oneDecimal(c.per10), oneDecimal(c.per10 * c.ticks))
            else
                value = string.format(heal and L["+%s healing"] or L["+%s damage"], oneDecimal(c.per10))
            end
            out[#out + 1] = paint(T, "label", label .. ":") .. " " .. tint(T, c, value)
        end
    end
    return out
end

function builders.total(res, ctx, opts, L, T)
    local out = {}
    for _, c in ipairs(res.comps) do
        if c.available and (not c.onHit or c.proc) then
            local label, value = c.event and L["Per jump"] or L["Total"], nil
            if c.combo then
                local parts = {}
                for n = 1, 5 do parts[#parts + 1] = n .. ": " .. tint(T, c, range(c.combo[n].min, c.combo[n].max)) end
                label = L["Combo points"]
                value = table.concat(parts, "  ")
            elseif c.channelHits and c.minAll then
                label = L["Total"] .. " (" .. string.format(L["%d hits"], c.hits) .. ")"
                value = tint(T, c, range(c.minAll, c.maxAll)) .. " " .. paint(T, "dim", "(" .. L["avg"] .. " " .. amount(c.totalAll) .. ")")
            elseif c.periodic then
                local duration = c.duration or res.duration
                if c.total and duration > 0 then
                    label = string.format(L["Total over %s sec"], oneDecimal(duration))
                    value = tint(T, c, amount(c.total))
                end
            elseif c.kind == "absorb" then
                value = tint(T, c, amount(c.avg))
            elseif c.avg then
                value = tint(T, c, range(c.min, c.max))
                if round(c.min) ~= round(c.max) then value = value .. " " .. paint(T, "dim", "(" .. L["avg"] .. " " .. amount(c.avg) .. ")") end
                if c.chainAvg then
                    value = value .. paint(T, "dim", ", " .. string.format(L["%d targets"], c.chain) .. ": ") .. tint(T, c, amount(c.chainAvg))
                end
            end
            if value then out[#out + 1] = paint(T, "label", label .. handLabel(res, c) .. ":") .. " " .. value end
        end
    end
    if opts.nameTalents and res.talents and #res.talents > 0 and #out > 0 and opts.spellName then
        local names = {}
        for _, id in ipairs(res.talents) do names[#names + 1] = opts.spellName(id) or ("#" .. id) end
        out[#out + 1] = paint(T, "dim", L["Talents"] .. ": " .. table.concat(names, ", "))
    end
    return out
end

function builders.tick(res, ctx, opts, L, T)
    local out = {}
    for _, c in ipairs(res.comps) do
        if c.available then
            if c.periodic and c.tick and c.period and c.period > 0 then
                local extra = c.ticks and (", " .. string.format(L["%d ticks"], c.ticks)) or ""
                out[#out + 1] = paint(T, "label", L["Per Tick"] .. ":") .. " " .. tint(T, c, amount(c.tick))
                    .. paint(T, "dim", " " .. string.format(L["every %s sec"], oneDecimal(c.period)) .. extra)
            elseif c.channelHits and c.avg and c.hitPeriod then
                out[#out + 1] = paint(T, "label", L["per hit"]:gsub("^%l", string.upper) .. ":") .. " " .. tint(T, c, range(c.min, c.max))
                    .. paint(T, "dim", " " .. string.format(L["every %s sec"], oneDecimal(c.hitPeriod)))
            end
        end
    end
    return out
end

function builders.dps(res, ctx, opts, L, T)
    local out = {}
    for _, c in ipairs(res.comps) do
        if c.available and not c.onHit and not c.cap and not c.event and not c.from and (c.avg or c.total) then
            local v, basis, secs = DT.Calc.perSecond(res, c, ctx)
            if v then
                local heal = c.powerKind == "heal"
                local why
                if basis == "duration" then why = string.format(L["over %s sec duration"], oneDecimal(secs))
                elseif basis == "cooldown" then why = string.format(L["over %s sec cooldown"], oneDecimal(secs))
                elseif basis == "channel" then why = string.format(L["over %s sec channel"], oneDecimal(secs))
                elseif basis == "swing" then why = string.format(L["per %s sec swing"], oneDecimal(secs))
                else why = string.format(L["over %s sec cast"], oneDecimal(secs)) end
                out[#out + 1] = paint(T, "label", (heal and L["HPS"] or L["DPS"]) .. handLabel(res, c) .. ":") .. " "
                    .. tint(T, c, oneDecimal(v)) .. " " .. paint(T, "dim", "(" .. why .. ")")
            end
        end
    end
    return out
end

function builders.crit(res, ctx, opts, L, T)
    local out = {}
    if not res.crit then return out end
    for _, c in ipairs(res.comps) do
        if DT.Calc.CanCrit(c) then
            local m = res.crit.mult
            local hand = handLabel(res, c)
            out[#out + 1] = paint(T, "label", L["Crit"] .. hand .. ":") .. " " .. paint(T, "crit", oneDecimal(res.crit.chance) .. "%")
                .. " " .. L["for"] .. " " .. tint(T, c, range(c.min * m, c.max * m))
                .. paint(T, "dim", " (x" .. oneDecimal(m) .. ")")
            if hand == "" then break end                  -- one line, or one for each hand
        end
    end
    return out
end

function builders.efficiency(res, ctx, opts, L, T)
    local out = {}
    local cost = opts.cost
    if not cost then return out end
    local dmg, heal = 0, 0
    local dmgComp                    -- the first damage component: its school colours the damage per mana
    for _, c in ipairs(res.comps) do
        if c.available and not c.onHit and not c.cap and not c.event and not c.from then
            local per = (c.total or c.chainAvg or c.totalAll or c.avg)
            if per then
                if isHeal(c) then heal = heal + per else dmg = dmg + per; dmgComp = dmgComp or c end
            end
        end
    end
    local function line(total, comp, perMana, perEnergy)
        if total <= 0 then return end
        if cost.mana and cost.mana > 0 then
            out[#out + 1] = paint(T, "label", L["Efficiency"] .. ":") .. " " .. tint(T, comp, oneDecimal(total / cost.mana)) .. " " .. perMana
        elseif cost.energy and cost.energy > 0 and perEnergy then
            out[#out + 1] = paint(T, "label", L["Efficiency"] .. ":") .. " " .. tint(T, comp, oneDecimal(total / cost.energy)) .. " " .. perEnergy
        end
    end
    line(dmg, dmgComp, L["damage per mana"], L["damage per energy"])
    line(heal, { kind = "heal" }, L["healing per mana"], nil)
    return out
end

function builders.attack(res, ctx, opts, L, T)
    local out = {}
    for _, c in ipairs(res.comps) do
        if c.kind == "weapon" and c.available ~= false and c.avg then
            local line = paint(T, "label", L["Attack"] .. handLabel(res, c) .. ":") .. " " .. L["weapon"] .. " " .. tint(T, c, range(c.weaponMin, c.weaponMax))
                .. " + " .. paint(T, "coef", oneDecimal(c.apTerm)) .. " " .. L[c.apKind == "rap" and "of Ranged Attack Power" or "of Attack Power"]
                .. paint(T, "dim", ", " .. L["speed"] .. " " .. oneDecimal(c.speed or 0))
            out[#out + 1] = line
            if res.nextSwing and c.extra then
                out[#out + 1] = paint(T, "label", L["Extra over a normal swing"] .. ":") .. " " .. tint(T, c, "+" .. amount(c.extra))
            end
        end
    end
    return out
end

-- ---------------------------------------------------------------------------------------------
-- Public API
-- ---------------------------------------------------------------------------------------------
--- Which sections are visible: the ones the role has, in the fixed order (DT.SECTION_ORDER).
function Sections.visible(_, role, compact)
    local roleSet = Sections.ROLE_SECTIONS[role] or Sections.ROLE_SECTIONS.all
    local out = {}
    if compact then return out end
    for _, id in ipairs(Sections.ORDER) do
        if roleSet[id] then out[#out + 1] = id end
    end
    return out
end

--- Build the tooltip lines for one analysis.
-- opts: { db=, role=, compact=bool, cost={mana=,energy=}, spellName=fn(id) }
-- Returns a flat list of strings.
function Sections.build(res, ctx, opts)
    local L = DT.L
    local T = Sections.Theme(opts.db.theme)
    opts.nameTalents = opts.db.nameTalents
    res.spellName = opts.spellName
    local lines = {}
    for _, id in ipairs(Sections.visible(opts.db, opts.role, opts.compact)) do
        for _, l in ipairs(builders[id](res, ctx, opts, L, T)) do lines[#lines + 1] = l end
    end
    if opts.compact and opts.hint then
        lines[#lines + 1] = paint(T, "dim", string.format(L["Hold %s for details"], opts.hint))
    end
    return lines
end
