-- Better Tooltip Forever: core. Namespace, saved variables, events and slash commands.
local ADDON, DT = ...
_G.BetterTooltipForever = DT

DT.name = ADDON
DT.spells = {}                       -- filled by Data/Spells_<CLASS>.lua (only the player's class)
DT.classToken = select(2, UnitClass("player"))
DT.version = "2.1.40"
DT.ICON = "Interface\\AddOns\\" .. ADDON .. "\\Media\\icon"     -- Media/icon.tga (made by tools/make_icon.py)
DT.PLUS_ICON = "Interface\\AddOns\\" .. ADDON .. "\\Media\\plus"  -- Media/plus.tga (made by tools/make_plus.py)

DT.SCHEMA = 2                        -- version of the saved settings (see migrate)

-- Settings that are not about one kind of tooltip. What each kind (spell, item, player ...) can be set up with is
-- db.types[kind]; its defaults are added by Types.lua.
DT.defaults = {
    enabled = true,
    -- The two modules can be switched off. The spell scaling breakdown is this one; the item stat summary is the
    -- items' own types.item.shortenStats (Types.lua), so there is a single switch for it however it is reached.
    spellScaling = true,
    -- The item stat scaling module (ItemScaling.lua): what an item's stats are worth to your class, under the item while
    -- the detail key is held. scalingForms: "all" (a druid sees every form it knows) | "current"; scalingBonuses: count
    -- talents, racial passives and buffs.
    itemScaling = true,
    scalingForms = "all",
    scalingBonuses = true,
    schema = DT.SCHEMA,
    role = "auto",                   -- auto | caster | healer | tank | melee | ranged | all (only /btf role sets it now)
    roleMigrated = true,             -- (the role used to be an option; see migrate)
    detailMod = "SHIFT",             -- SHIFT | CTRL | ALT. Hold it for the full breakdown.
    alwaysDetails = false,           -- true: the full breakdown is always shown, no key needed
    detailBox = "auto",              -- auto | always | never: the breakdown in the addon's own box (DetailBox.lua)
    showHint = false,                -- "Hold Shift for details" line under the description (off: description only)
    hintMigrated = true,             -- (the hint used to be on by default; see migrate)
    bypassMod = "ALT",               -- ALT | CTRL | SHIFT | NONE. Hold it to see the game's own tooltip.
    theme = "schools",
    themeMigrated = true,            -- (the default used to be "classic"; see migrate)
    instantHide = true,              -- the tooltip at the mouse vanishes at once instead of fading out
    sentenceLines = true,            -- spell descriptions: one sentence per line
    showPlus = true,                 -- a "+" at the bottom right while the breakdown exists but is hidden
    showSpellID = false,
    showSchool = true,               -- the spell's school in words, among the details
    nameTalents = true,
    types = {},                      -- filled by Types.lua
}

local function copyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            copyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

local DETAIL_KEYS = { SHIFT = true, CTRL = true, ALT = true }
-- Fonts used to be picked from four built-in names; now a font is its file path.
local OLD_FONTS = { frizqt = "Fonts\\FRIZQT__.TTF", arialn = "Fonts\\ARIALN.TTF", skurri = "Fonts\\SKURRI.TTF",
                    morpheus = "Fonts\\MORPHEUS.TTF" }

--- Settings written by an older version.
local function migrate(db)
    -- the "NONE" detail key became the alwaysDetails switch
    if db.detailMod == "NONE" then db.alwaysDetails = true end
    if not DETAIL_KEYS[db.detailMod] then db.detailMod = "SHIFT" end
    -- one text size became a title size and a description size (the title used to be 2 bigger)
    if db.fontSize ~= nil then
        local old = tonumber(db.fontSize) or 0
        if old > 0 then db.textSize, db.titleSize = old, old + 2 end
        db.fontSize = nil
    end
    if OLD_FONTS[db.font] then db.font = OLD_FONTS[db.font] end
    -- without the detail key only the description shows now: the hint starts off (once)
    if db.hintMigrated == nil then db.showHint, db.hintMigrated = false, true end
    -- the role is no longer an option: once, put whatever was saved back to "auto" (/btf role can still set it)
    if db.roleMigrated == nil then db.role, db.roleMigrated = "auto", true end
    -- the default theme is now the school colours: once, a save still on the old default moves to it. The old default
    -- was written into every save, so it cannot be told apart from a "classic" picked by hand; other themes stay.
    if db.themeMigrated == nil then
        if db.theme == "classic" then db.theme = "schools" end
        db.themeMigrated = true
    end
    DT.MigrateTypes(db)
end

-- Schema 2: the look (font, sizes, separator) and the restyle switches used to be one set for the whole addon; every kind
-- of tooltip has its own now. What was set carries over to the kinds that used it, the rest starts at the defaults.
local OLD_LOOK = { "font", "titleSize", "textSize", "separator", "separatorSize" }
local OLD_SWITCH = { spell = "spell", item = "item", player = "unit", npc = "npc", aura = "aura" }
local OBSOLETE = { "pretty", "font", "titleSize", "textSize", "separator", "separatorSize", "fontAll", "sections", "order",
                   "cursorObjects" }
function DT.MigrateTypes(db)
    if (tonumber(db.schema) or 1) >= 2 then return end
    if type(db.types) ~= "table" then db.types = {} end
    local old = type(db.pretty) == "table" and db.pretty or {}
    local function kind(id)
        if type(db.types[id]) ~= "table" then db.types[id] = {} end
        return db.types[id]
    end
    for _, id in ipairs({ "spell", "player", "npc" }) do         -- the only kinds that had a font, sizes and a separator
        for _, key in ipairs(OLD_LOOK) do
            if db[key] ~= nil then kind(id)[key] = db[key] end
        end
    end
    for id, key in pairs(OLD_SWITCH) do
        if old[key] ~= nil then kind(id).enabled = old[key] end
    end
    if old.itemStats ~= nil then kind("item").shortenStats = old.itemStats end
    if db.cursorObjects ~= nil then kind("object").atCursor = db.cursorObjects end
    for _, key in ipairs(OBSOLETE) do db[key] = nil end
    db.schema = 2
end

DT.optVersion = 1
--- Call after any option change: invalidates cached tooltip text.
function DT.Refresh()
    DT.optVersion = DT.optVersion + 1
    if DT.cache then wipe(DT.cache) end
end

function DT.Print(msg)
    print("|T" .. DT.ICON .. ":14:14:0:0|t |cff66ccffBetterTooltipForever|r " .. tostring(msg))
end

-- A failure inside a tooltip hook is shown once per distinct message instead of being swallowed silently.
local reported = {}
function DT.ReportError(where, err)
    err = tostring(err)
    local key = where .. err
    if reported[key] then return end
    reported[key] = true
    DT.Print("error (" .. where .. "): " .. err)
end

local L
local function P(key, ...)
    L = L or DT.L
    return DT.Print(select("#", ...) > 0 and string.format(L[key], ...) or L[key])
end

-- Is a modifier ("SHIFT" / "CTRL" / "ALT") currently pressed? "NONE" (bypassMod only) means "never".
function DT.ModDown(mod)
    if mod == "SHIFT" then return IsShiftKeyDown()
    elseif mod == "CTRL" then return IsControlKeyDown()
    elseif mod == "ALT" then return IsAltKeyDown() end
    return false
end

--- Set the detail key or the bypass key. The two must differ, so when they would collide the other
-- one moves to the next free key. Returns the name of the setting that was moved, if any.
function DT.SetModifier(which, key)
    local db = DT.db
    local other = (which == "detailMod") and "bypassMod" or "detailMod"
    db[which] = key
    if key ~= "NONE" and db[other] == key then
        local order = (which == "detailMod") and { "ALT", "CTRL", "SHIFT" } or { "SHIFT", "CTRL", "ALT" }
        for _, k in ipairs(order) do
            if k ~= key then db[other] = k; break end
        end
        return other
    end
end

function DT.WantsDetails()
    local db = DT.db
    return db.alwaysDetails or DT.ModDown(db.detailMod)
end

function DT.Bypassed()
    local m = DT.db.bypassMod
    return m ~= "NONE" and DT.ModDown(m)
end

local frame = CreateFrame("Frame")
DT.frame = frame
local handlers = {}

--- Register `fn(event, ...)` for a game event. Unknown event names are ignored instead of erroring,
-- so one client lacking an event never breaks the addon.
function DT.On(event, fn, unit)
    if not handlers[event] then
        handlers[event] = {}
        local ok
        if unit then ok = pcall(frame.RegisterUnitEvent, frame, event, unit)
        else ok = pcall(frame.RegisterEvent, frame, event) end
        if not ok then handlers[event] = nil; return false end
    end
    table.insert(handlers[event], fn)
    return true
end

frame:SetScript("OnEvent", function(_, event, ...)
    local list = handlers[event]
    if list then for i = 1, #list do list[i](event, ...) end end
end)

DT.On("ADDON_LOADED", function(_, name)
    if name ~= ADDON then return end
    if type(BetterTooltipForeverDB) ~= "table" then BetterTooltipForeverDB = {} end      -- a damaged save starts over
    -- first: it reads what an older version saved. A failure must not leave the addon without settings.
    local ok, err = pcall(migrate, BetterTooltipForeverDB)
    if not ok then DT.ReportError("settings", err) end
    copyDefaults(DT.defaults, BetterTooltipForeverDB)
    DT.db = BetterTooltipForeverDB
    if DT.db.bypassMod ~= "NONE" and not DETAIL_KEYS[DT.db.bypassMod] then DT.db.bypassMod = DT.defaults.bypassMod end
    DT.SetModifier("detailMod", DT.db.detailMod)
end)

--- Back to the default settings (the table stays the same, so everything holding DT.db keeps working).
function DT.ResetDefaults()
    local db = DT.db
    local types = db.types
    for k in pairs(db) do db[k] = nil end
    for _, cfg in pairs(type(types) == "table" and types or {}) do        -- the options pages hold these tables
        if type(cfg) == "table" then
            for k in pairs(cfg) do cfg[k] = nil end
        end
    end
    db.types = types
    copyDefaults(DT.defaults, db)
    DT.Refresh()
end

-- Each part hooks the game on its own: one that fails must not leave the others uninstalled.
DT.On("PLAYER_LOGIN", function()
    for _, name in ipairs({ "Tooltip", "Pretty", "ItemScaling", "Cursor", "Instant" }) do
        local part = DT[name == "ItemScaling" and "Scaling" or name]
        if part and part.Install then
            local ok, err = pcall(part.Install)
            if not ok then DT.ReportError(name, err) end
        end
    end
end)

-- ---------------------------------------------------------------------------------------------
-- Slash commands
-- ---------------------------------------------------------------------------------------------
local ROLES = { auto = true, caster = true, healer = true, tank = true, melee = true, ranged = true, all = true }

local function lookup(arg)
    local id = tonumber(arg)
    if id then return id end
    local needle = arg:lower()
    for sid in pairs(DT.spells) do
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(sid)
        if name and name:lower() == needle then return sid end
    end
end

-- What a command changed shows in the options page when it is open.
local function refreshUI()
    DT.Refresh()
    if DT.Options and DT.Options.RefreshWidgets then DT.Options.RefreshWidgets() end
end

local function printLines(lines)
    for _, l in ipairs(lines) do DT.Print(l) end
end

SLASH_BETTERTOOLTIPFOREVER1, SLASH_BETTERTOOLTIPFOREVER2 = "/btf", "/bettertooltipforever"
SlashCmdList.BETTERTOOLTIPFOREVER = function(msg)
    local cmd, rest = (msg or ""):match("^(%S*)%s*(.-)%s*$")
    cmd = cmd:lower()
    if cmd == "" or cmd == "options" or cmd == "config" then
        if DT.Options and DT.Options.Open then DT.Options.Open() end
    elseif DT.Options and DT.Options.IsPage(cmd) then      -- /btf item, /btf player ...: that page
        if DT.Options and DT.Options.Open then DT.Options.Open(cmd) end
    elseif cmd == "window" then
        if DT.Options and DT.Options.OpenWindow then DT.Options.OpenWindow() end
    elseif cmd == "reset" then
        DT.ResetDefaults(); refreshUI(); P("Better Tooltip Forever: %s", DT.L["Reset to defaults"])
    elseif cmd == "on" or cmd == "off" then
        DT.db.enabled = (cmd == "on"); refreshUI()
        P("Better Tooltip Forever: %s", DT.L[cmd == "on" and "enabled" or "disabled"])
    elseif cmd == "role" and ROLES[rest:lower()] then
        DT.db.role = rest:lower(); refreshUI()
        P("Better Tooltip Forever: %s", DT.L[DT.db.role])
    elseif cmd == "pretty" and (rest == "on" or rest == "off") then
        for _, cfg in pairs(DT.db.types) do
            if type(cfg) == "table" then cfg.enabled = (rest == "on") end
        end
        refreshUI()
        P("Better Tooltip Forever: %s", DT.L[rest == "on" and "enabled" or "disabled"])
    elseif cmd == "lookup" and rest ~= "" then
        local id = lookup(rest)
        if not id then return P("Unknown spell: %s", rest) end
        local lines = DT.Tooltip and DT.Tooltip.BuildLines(id, true)
        if not lines then return P("No data for spell %d", id) end
        printLines(lines)
    elseif cmd == "verify" and tonumber(rest) then
        DT.Verify(tonumber(rest))
    elseif cmd == "stats" then
        DT.DumpStats()
    elseif cmd == "scaling" then
        if DT.Scaling then DT.Scaling.Dump() end
    else
        P("Commands: /btf (options), /btf <page>, /btf on|off, /btf role <role>, /btf pretty on|off, /btf reset, /btf lookup <id|name>, /btf verify <id>, /btf stats, /btf scaling")
    end
end
