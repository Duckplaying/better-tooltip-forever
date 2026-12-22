-- Better Tooltip Forever: options. They live in a window of their own (/btf, or the button that Esc > Options > AddOns >
-- Better Tooltip Forever shows, or the addon compartment): the game's settings only carry that button.
--
--   left   a list: "General", "Modules" (every switch that turns a part of the addon on or off, in one table), then one
--          entry per KIND OF TOOLTIP (spells, items, players ...)
--   right  the page of the entry picked: a live example first, then that kind's options (font,
--          title size, text size, separator ...), each group under its own heading. A page taller than the panel scrolls
--          with the mouse wheel.
--
-- Cheap by design: at login only an empty launcher panel is registered. Widgets are made the first time a page is shown, and
-- nothing here runs while a tooltip is displayed.
--
-- Layout: every widget returns the height it used, and a page lays its widgets out one under the other with a running
-- `y`. Long labels wrap inside the page's width instead of running into what follows.
local _, DT = ...
local Options = {}
DT.Options = Options

local ROW_H = 24
local GAP = 8                              -- space between two widgets
local SIDE_W = 150                         -- width of the list on the left
local PAGE_W = 396                         -- width of a page (its labels wrap inside it)
local SLIDER_W = 200
local PREVIEW_W, PREVIEW_H = 330, 170    -- the example box has a fixed size, so the page below it never moves
local widgets, previews = {}, {}           -- every widget's refresh(); every live example
local panelFrame, windowFrame             -- the built panel (inside the window), the options window (if opened)

local function L(key) return DT.L[key] end

-- ---------------------------------------------------------------------------------------------
-- Live example
-- ---------------------------------------------------------------------------------------------
--- Pick a representative spell for the player's class: highest rank castable at their level that
--- has a spell power coefficient (casters) or a weapon component (melee).
function Options.PickExample()
    local level = UnitLevel and UnitLevel("player") or 60
    local best, bestLevel
    for id, s in pairs(DT.spells) do
        if s.e and not s.pet and (s.f or 0) % 2 == 0 and (s.sl or 0) <= level then
            local scaling = false
            for _, e in ipairs(s.e) do
                if (e.ef == 2 or e.ef == 10) and (e.sp or 0) > 0 and (s.sc or 0) ~= 1 then scaling = true end
                if e.ef == 121 or e.ef == 17 or e.ef == 31 then scaling = true end
            end
            if scaling then
                local l = s.sl or 0
                if not best or l > bestLevel or (l == bestLevel and id < best) then best, bestLevel = id, l end
            end
        end
    end
    if not best then
        for id, s in pairs(DT.spells) do if s.e and (not best or id < best) then best = id end end
    end
    return best
end

local DEMO = { power = 120, healing = 150, ap = 600, crit = 7 }
local SCHOOLS = { 2, 4, 8, 16, 32, 64 }

local function demoContext()
    local real = DT.GetContext()
    local c = {}
    for k, v in pairs(real) do c[k] = v end
    c.spellPower, c.spellCrit = {}, {}
    for _, m in ipairs(SCHOOLS) do c.spellPower[m] = DEMO.power; c.spellCrit[m] = DEMO.crit end
    c.healing, c.meleeAP, c.rangedAP = DEMO.healing, DEMO.ap, DEMO.ap
    c.meleeCrit, c.rangedCrit = DEMO.crit, DEMO.crit
    c.critChance = function() return DEMO.crit end
    c.physMult = 1
    c.weapon = function(ranged)
        return { min = 45, max = 75, speed = 2.6, normSpeed = ranged and 2.8 or 2.4, ap = DEMO.ap }
    end
    return c
end

--- What the example of each kind says: a title and a few lines ({ text, colour } where the colour is a hex string, or
-- a theme key written "theme:stat1"). The words are the addon's own, translated, never data from the game.
local SAMPLES = {
    item = { title = { "Sample Sword", "1eff00" }, lines = { { "Binds when picked up", "ffffff" }, { "One-Hand Sword", "ffffff" },
        { "+8 Stamina", "stat1" }, { "+12 Spell Damage", "stat2", short = true }, { "Requires level 40", "ffffff" } } },
    player = { title = { "Player Name", "40c7eb" }, lines = { { "<Guild Name>", "8cd9ff" }, { "Level 40 Human Mage", "ffd100" }, { "PvP", "ffffff" } } },
    npc = { title = { "Creature Name", "ff4d4d" }, lines = { { "<Trainer>", "ffffff" }, { "Level 40 (Elite)", "ff8040" } } },
    aura = { title = { "Buff Name", "ffffff" }, lines = { { "Magic", "3399ff" }, { "Increases your Stamina by 30.", "ffd100" },
        { "5 min remaining", "ffffff" } } },
    object = { title = { "Copper Vein", "ffffff" }, lines = { { "Mining", "ffffff" }, { "Requires Mining (1)", "ff4d4d" } } },
    currency = { title = { "Sample Currency", "ffffff" }, lines = { { "Earned by completing sample activities.", "ffd100" },
        { "Total: 1,200", "ffffff" } } },
    quest = { title = { "Sample Quest", "ffd100" }, lines = { { "Slay 10 wolves.", "ffffff" }, { "Wolves slain: 4/10", "ffffff" } } },
    collection = { title = { "Sample Mount", "ffffff" }, lines = { { "Summons and dismisses a rideable mount.", "ffd100" },
        { "Collected", "40ff40" } } },
    other = { title = { "Button tooltip", "ffffff" }, lines = { { "A short description of what it does.", "ffd100" } } },
}

--- A tooltip-looking box that shows the player's current settings applied to an example.
local function makePreview(parent, x, y, width, kind)
    local p = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    p:SetPoint("TOPLEFT", x, y)
    p:SetWidth(width)
    p:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                    tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
    p:SetBackdropColor(0, 0, 0, 0.9)
    p.lines, p.width, p.kind = {}, width, kind
    p.rules = {}                         -- the separator textures (see Tooltip.PaintRule)
    previews[#previews + 1] = p
    return p
end

local function previewLine(p, i)
    if not p.lines[i] then
        local fs = p:CreateFontString(nil, "OVERLAY", "GameTooltipText")
        fs:SetJustifyH("LEFT")
        fs:SetWidth(p.width - 20)
        p.lines[i] = fs
    end
    return p.lines[i]
end

--- The kind's font and size on a line of the example, the way the real tooltip gets them: the first line has the title
-- size, every other line the text size.
local function setPreviewFont(fs, isTitle, cfg)
    local path = DT.Fonts.Path(cfg.font)
    local size = tonumber(isTitle and cfg.titleSize or cfg.textSize) or 0
    if path or size > 0 then
        local dpath, dsize = "Fonts\\FRIZQT__.TTF", 12
        if GameTooltipText and GameTooltipText.GetFont then
            local ok, a, b = pcall(GameTooltipText.GetFont, GameTooltipText)
            if ok and a then dpath, dsize = a, b end
        end
        if fs:SetFont(path or dpath, size > 0 and size or dsize, "") == false then fs:SetFont(dpath, size > 0 and size or dsize, "") end
    else
        fs:SetFontObject("GameTooltipText")
    end
end

local function colourCode(spec, theme)
    local stat = type(spec) == "string" and spec:match("^stat(%d)$")
    if stat then return "|cff" .. theme.stat[tonumber(stat)] .. "%s|r" end
    return "|cff" .. spec .. "%s|r"
end

--- The spell example: the breakdown of a real spell of the player's class with made-up stats.
local function spellExample()
    local id = Options.exampleID or Options.PickExample()
    Options.exampleID = id
    local lines = {}
    if not DT.db.spellScaling then
        local dim = DT.Sections.Theme(DT.db.theme).dim
        lines[1] = "|cff" .. dim .. L("The spell scaling module is off.") .. "|r"
    elseif id then
        local ctx = demoContext()
        local res = DT.Calc.analyze(id, ctx)
        if res then
            lines = DT.Sections.build(res, ctx, {
                db = DT.db, role = (DT.db.role == "auto") and DT.ResolveRole() or DT.db.role,
                compact = false, cost = { mana = 100, energy = 40 }, spellName = DT.Tooltip.spellName,
            })
        end
    end
    return { id and DT.Tooltip.spellName(id) or "Better Tooltip Forever", "ffffff" }, lines
end

--- The item example: a made-up item of the stats that scale, worked out for the player's class, form and talents with the
-- numbers the game gives (nothing is shown for what the game does not say).
local function itemExample()
    local title = { "Sample Sword", "1eff00" }
    if not DT.db.itemScaling then
        local dim = DT.Sections.Theme(DT.db.theme).dim
        return title, { "|cff" .. dim .. L("The item scaling module is off.") .. "|r" }
    end
    local items = { STRENGTH = 12, AGILITY = 10, STAMINA = 15, INTELLECT = 8, SPIRIT = 6 }
    local ok, lines = pcall(function()
        local c = DT.Scaling.Context()
        local rows, forms = DT.Scaling.Compute(items, c, { currentOnly = DT.db.scalingForms == "current" })
        return DT.Scaling.Lines(rows, forms, c, DT.db)
    end)
    return title, ok and lines or {}
end

function Options.RefreshPreview(p)
    if not (p and p:IsVisible()) then return end
    local T = DT.Tooltip
    local theme = DT.Sections.Theme(DT.db.theme)
    local kind = p.kind
    local cfg = DT.db.types[kind == "general" and "spell" or (kind == "itemdetails" and "item" or kind)]
    local title, lines
    if kind == "spell" or kind == "general" then
        title, lines = spellExample()
    elseif kind == "itemdetails" then
        title, lines = itemExample()
    else
        local sample = SAMPLES[kind] or SAMPLES.other
        title, lines = sample.title, {}
        for _, l in ipairs(sample.lines) do
            local colour = l[2]
            if l.short and cfg.shortenStats and cfg.shortenColors == "game" then colour = "00ff00" end
            lines[#lines + 1] = string.format(colourCode(colour, theme), L(l[1]))
        end
    end
    local y = -10
    local ruleAfter                     -- the separator goes under the title, like in the real tooltip
    local n, full = 0, false
    local function put(text, isTitle)
        if full then return end
        local fs = previewLine(p, n + 1)
        setPreviewFont(fs, isTitle, cfg)
        fs:SetText(text)
        local height = fs:GetStringHeight()
        if not isTitle and y - height < -(PREVIEW_H - 8) then full = true; fs:Hide(); return end   -- the box is full
        n = n + 1
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", p, "TOPLEFT", 10, y)
        fs:Show()
        y = y - height - 3
        if isTitle then ruleAfter = y end
    end
    put(string.format(colourCode(title[2], theme), L(title[1])), true)

    -- the separator under the title: its gap and its rule, as the player set them (kinds that cannot have one show none)
    local def, style
    if kind ~= "itemdetails" and (kind == "general" or DT.Types.BY_ID[kind].separator) then
        style = T.StyleName(cfg.separator)
        def = style and T.SEPARATORS[style]
    end
    T.HideRules(p.rules)
    if def then
        local scale = T.SeparatorScale(cfg)
        local gap = math.max(2, math.floor(def.gap * scale + 0.5) - 2)
        if #def.parts > 0 then
            T.PaintRule(p, p.rules, 1, style, scale, 10, 10, 2 - ruleAfter + gap / 2)
        end
        y = y - gap
    end
    for _, l in ipairs(lines) do put(l) end
    for i = n + 1, #p.lines do p.lines[i]:Hide() end
    p:SetHeight(PREVIEW_H)
end

-- ---------------------------------------------------------------------------------------------
-- Widgets (plain frames only: no template that a client version could have renamed)
-- ---------------------------------------------------------------------------------------------
function Options.RefreshWidgets()
    for _, w in ipairs(widgets) do w() end
    for _, p in ipairs(previews) do Options.RefreshPreview(p) end
end

--- Call after any setting changed.
local function changed()
    DT.Refresh()
    Options.RefreshWidgets()
end

local GOLD, GREY = { 1, 0.82, 0 }, { 0.5, 0.5, 0.5 }

--- A text. With `width` it wraps inside that width. Returns the text and the height it uses.
local function label(parent, text, x, y, template, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontNormal")
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetJustifyH("LEFT")
    if width then fs:SetWidth(width) end
    fs:SetText(text)
    local h = fs:GetStringHeight()
    if not h or h < 12 then h = 12 end
    return fs, h
end

local function paragraph(parent, text, x, y, width)
    return label(parent, text, x, y, "GameFontHighlightSmall", width)
end

--- A heading with a thin rule under it. Returns the height it uses.
local function heading(parent, text, x, y, width)
    local fs, h = label(parent, text, x, y, "GameFontNormal", width)
    local rule = parent:CreateTexture(nil, "ARTWORK")
    rule:SetColorTexture(1, 1, 1, 0.14)
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", x, y - h - 3)
    rule:SetPoint("TOPRIGHT", parent, "TOPLEFT", x + width, y - h - 3)
    return fs, h + 12
end

--- Returns the checkbox and the height it uses. Its text wraps inside `width` (default: a page).
-- `enabled` (optional) is re-checked on every refresh.
local function checkbox(parent, text, get, set, x, y, width, enabled)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", x, y)
    cb:SetSize(24, 24)
    local fs = cb.Text or cb.text or _G[(cb:GetName() or "") .. "Text"]
    if not fs then
        fs = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        fs:SetPoint("LEFT", cb, "RIGHT", 2, 0)
    end
    fs:SetWidth((width or PAGE_W) - 34)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    local h = fs:GetStringHeight() or 12
    cb:SetScript("OnClick", function(self) set(self:GetChecked() and true or false); changed() end)
    widgets[#widgets + 1] = function()
        cb:SetChecked(get())
        local on = (not enabled) or enabled()
        if cb.SetEnabled then cb:SetEnabled(on) end
        if fs.SetTextColor then if on then fs:SetTextColor(GOLD[1], GOLD[2], GOLD[3]) else fs:SetTextColor(GREY[1], GREY[2], GREY[3]) end end
    end
    cb:SetChecked(get())
    return cb, math.max(ROW_H + 2, h + 8)
end

local function button(parent, text, onClick, x, y, width)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT", x, y)
    b:SetSize(width or 200, 24)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

-- One shared pop-up list for every dropdown (a full-screen invisible button behind it catches the click that
-- dismisses it). A long list (all the fonts) shows MENU_ROWS rows and scrolls with the mouse wheel.
local MENU_ROWS = 14
local menu, catcher
local function closeMenu() if menu then menu:Hide() end end

local function paintMenu()
    local choices, h = menu.choices, ROW_H - 4
    local total = #choices
    local visible = math.min(total, MENU_ROWS)
    menu.offset = math.max(0, math.min(total - visible, menu.offset))
    for row = 1, visible do
        local c = choices[menu.offset + row]
        local b = menu.items[row]
        if not b then
            b = CreateFrame("Button", nil, menu)
            b:SetHeight(h)
            b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            b.text:SetPoint("LEFT", 8, 0)
            b.text:SetPoint("RIGHT", -8, 0)
            b.text:SetJustifyH("LEFT")
            local hl = b:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints()
            hl:SetColorTexture(1, 1, 1, 0.15)
            b:SetScript("OnClick", function(self)
                local pick = menu.onPick
                closeMenu()
                if pick then pick(self.value) end
            end)
            menu.items[row] = b
        end
        b.value = c[1]
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", menu, "TOPLEFT", 6, -6 - (row - 1) * h)
        b:SetWidth(menu.width - 12 - (total > visible and 8 or 0))
        if c[3] then pcall(b.text.SetFont, b.text, c[3], 12, "") else b.text:SetFontObject("GameFontHighlight") end
        b.text:SetText(c[2])
        if c[1] == menu.current then b.text:SetTextColor(1, 0.82, 0) else b.text:SetTextColor(1, 1, 1) end
        b:Show()
    end
    for row = visible + 1, #menu.items do menu.items[row]:Hide() end
    if total > visible then                                  -- a thin bar on the right shows where the list is
        local track = visible * h
        local thumbH = math.max(14, track * visible / total)
        local free = track - thumbH
        menu.thumb:ClearAllPoints()
        menu.thumb:SetSize(4, thumbH)
        menu.thumb:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -5, -6 - free * menu.offset / (total - visible))
        menu.thumb:Show()
    else
        menu.thumb:Hide()
    end
end

local function openMenu(anchor, choices, current, width, onPick)
    if not menu then
        catcher = CreateFrame("Button", nil, UIParent)
        catcher:SetAllPoints(UIParent)
        catcher:SetFrameStrata("FULLSCREEN_DIALOG")
        catcher:SetFrameLevel(1)
        catcher:SetScript("OnClick", closeMenu)
        catcher:Hide()
        menu = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        menu:SetFrameLevel(10)
        menu:EnableMouse(true)
        menu:EnableMouseWheel(true)
        menu:SetClampedToScreen(true)
        menu:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                           tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
        menu:SetBackdropColor(0, 0, 0, 0.96)
        menu:SetScript("OnHide", function() catcher:Hide() end)
        menu:SetScript("OnMouseWheel", function(self, delta)
            self.offset = self.offset - delta * 3
            paintMenu()
        end)
        menu.thumb = menu:CreateTexture(nil, "OVERLAY")
        menu.thumb:SetColorTexture(1, 0.82, 0, 0.7)
        menu:Hide()
        menu.items = {}
    end
    menu.owner, menu.choices, menu.current, menu.width, menu.onPick = anchor, choices, current, width, onPick
    local total, visible = #choices, math.min(#choices, MENU_ROWS)
    menu.offset = 0
    for i, c in ipairs(choices) do                           -- start with the current choice in view
        if c[1] == current then menu.offset = math.max(0, i - math.ceil(visible / 2)) end
    end
    menu:SetSize(width, visible * (ROW_H - 4) + 12)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    paintMenu()
    catcher:Show()
    menu:Show()
    return total
end

--- Label + button that opens a list. choices = { {value, text[, fontPath]} ... } or a function giving that list
-- when it is needed. `enabled` (optional) is re-checked on every refresh. Returns the button and the height used.
local function dropdown(parent, text, choices, get, set, x, y, width, enabled, labelWidth)
    width = width or 240
    local title, titleH = label(parent, text, x, y, nil, labelWidth or PAGE_W)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT", x, y - titleH - 4)
    b:SetSize(width, 22)
    local function list() return type(choices) == "function" and choices() or choices end
    local function paint()
        local cur, shown = get(), nil
        for _, c in ipairs(list()) do if c[1] == cur then shown = c[2] end end
        b:SetText(shown or (DT.Fonts and DT.Fonts.Name(cur)) or tostring(cur))
        local on = (not enabled) or enabled()
        if on then b:Enable(); title:SetTextColor(1, 0.82, 0) else b:Disable(); title:SetTextColor(0.5, 0.5, 0.5) end
    end
    b:SetScript("OnClick", function()
        if menu and menu:IsShown() and menu.owner == b then return closeMenu() end
        openMenu(b, list(), get(), width, function(v) set(v); changed() end)
    end)
    b:SetScript("OnHide", closeMenu)
    widgets[#widgets + 1] = paint
    paint()
    return b, titleH + 4 + 22
end

--- Horizontal slider with a value readout. `format(v)` turns the number into text; `step` (default 1) is how far
-- one notch moves it. Returns the slider and the height used.
local function slider(parent, text, minV, maxV, get, set, x, y, width, format, step, enabled)
    step = step or 1
    local title, titleH = label(parent, text, x, y, nil, PAGE_W)
    local s = CreateFrame("Slider", nil, parent)
    s:SetPoint("TOPLEFT", x, y - titleH - 10)
    s:SetSize(width, 16)
    s:SetOrientation("HORIZONTAL")
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(step)
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
    local bar = s:CreateTexture(nil, "BACKGROUND")
    bar:SetColorTexture(1, 1, 1, 0.18)
    bar:SetHeight(4)
    bar:SetPoint("LEFT", s, "LEFT", 0, 0)
    bar:SetPoint("RIGHT", s, "RIGHT", 0, 0)
    local thumb = s:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(1, 0.82, 0, 1)
    thumb:SetSize(8, 18)
    s:SetThumbTexture(thumb)
    local readout = s:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    readout:SetPoint("LEFT", s, "RIGHT", 12, 0)
    local silent = false
    s:SetScript("OnValueChanged", function(_, v)
        if silent then return end
        v = math.floor(v / step + 0.5) * step
        set(v)
        readout:SetText(format(v))
        changed()
    end)
    widgets[#widgets + 1] = function()
        silent = true
        s:SetValue(get())
        silent = false
        readout:SetText(format(get()))
        local on = (not enabled) or enabled()
        s:EnableMouse(on)
        if on then title:SetTextColor(1, 0.82, 0) else title:SetTextColor(0.5, 0.5, 0.5) end
    end
    silent = true; s:SetValue(get()); silent = false
    readout:SetText(format(get()))
    return s, titleH + 10 + 18
end

-- ---------------------------------------------------------------------------------------------
-- Pages
-- ---------------------------------------------------------------------------------------------
local function keyChoices(withNever)
    local c = { { "SHIFT", L("Shift") }, { "CTRL", L("Ctrl") }, { "ALT", L("Alt") } }
    if withNever then c[#c + 1] = { "NONE", L("Never") } end
    return c
end

local function fontChoices()
    local choices = { { "default", L("Default") } }
    for _, f in ipairs(DT.Fonts.List()) do choices[#choices + 1] = { f.path, f.name, f.path } end
    return choices
end

local function separatorChoices()
    local names = { line = "Line", thick = "Thick line", double = "Double line", fade = "Fading line",
                    gold = "Gold line", space = "Space", none = "None" }
    local choices = {}
    for _, id in ipairs(DT.Tooltip.SEPARATOR_ORDER) do choices[#choices + 1] = { id, L(names[id]) } end
    return choices
end

local function themeChoices()
    local S, out = DT.Sections, {}
    for _, id in ipairs(S.THEME_ORDER) do
        local t = S.THEMES[id]
        out[#out + 1] = { id, "|cff" .. t.label .. L(t.name) .. "|r" }       -- each name in its own colour
    end
    return out
end

local function boxChoices()
    return { { "auto", L("Auto") }, { "always", L("Always") }, { "never", L("Never") } }
end

local function sizeFormat(v) return v <= 7 and L("Default") or tostring(v) end

local LOOK_KEYS = { "font", "titleSize", "textSize", "separator", "separatorSize" }

--- Every control that two or more pages share, laid out under `y`. Returns the y below the last one.
local function lookControls(page, kind, y)
    local cfg = DT.db.types[kind.id]
    local on = function() return cfg.enabled end
    local _, h
    local function put(hh) y = y - hh - GAP end

    _, h = heading(page, L("Text"), 0, y, PAGE_W); put(h)
    _, h = dropdown(page, L("Font"), fontChoices, function() return cfg.font end, function(v) cfg.font = v end,
        0, y, 260, on); put(h)
    _, h = slider(page, L("Title size"), 7, 28, function() local s = tonumber(cfg.titleSize) or 0; return s == 0 and 7 or s end,
        function(v) cfg.titleSize = (v <= 7) and 0 or v end, 0, y, SLIDER_W, sizeFormat, 1, on); put(h)
    _, h = slider(page, L("Text size"), 7, 24, function() local s = tonumber(cfg.textSize) or 0; return s == 0 and 7 or s end,
        function(v) cfg.textSize = (v <= 7) and 0 or v end, 0, y, SLIDER_W, sizeFormat, 1, on); put(h)

    if kind.separator then
        _, h = heading(page, L("Separator under the title"), 0, y, PAGE_W); put(h)
        _, h = dropdown(page, L("Style"), separatorChoices, function() return cfg.separator end,
            function(v) cfg.separator = v end, 0, y, 260, on); put(h)
        _, h = slider(page, L("Size"), 25, 300, function() return tonumber(cfg.separatorSize) or 100 end,
            function(v) cfg.separatorSize = v end, 0, y, SLIDER_W, function(v) return v .. "%" end, 25,
            function() return cfg.enabled and cfg.separator ~= "none" end); put(h)
    end
    return y
end

local function shortColourChoices()
    return { { "addon", L("Addon colours") }, { "game", L("Game's original colour (green)") } }
end

--- The options that only one kind has.
local function extraControls(page, kind, y)
    local db = DT.db
    local cfg = db.types[kind.id]
    local on = function() return cfg.enabled end
    local _, h
    local function put(hh) y = y - hh - GAP end

    if kind.id == "spell" then
        _, h = heading(page, L("Description"), 0, y, PAGE_W); put(h)
        _, h = checkbox(page, L("One sentence per line"), function() return db.sentenceLines end,
            function(v) db.sentenceLines = v end, -4, y, nil, on); put(h)
    elseif kind.id == "item" then
        _, h = heading(page, L("Stats"), 0, y, PAGE_W); put(h)
        _, h = dropdown(page, L("Colour of shortened lines"), shortColourChoices,
            function() return cfg.shortenColors end, function(v) cfg.shortenColors = v end, 0, y, 260,
            function() return cfg.enabled and cfg.shortenStats end); put(h)
    elseif kind.id == "object" then
        _, h = heading(page, L("Position"), 0, y, PAGE_W); put(h)
        _, h = checkbox(page, L("Show next to the mouse cursor"), function() return cfg.atCursor end,
            function(v) cfg.atCursor = v; if DT.Cursor and not v then DT.Cursor.Stop() end end, -4, y, nil, on); put(h)
    elseif kind.id == "aura" then
        _, h = paragraph(page, L("Details of your own buffs use the spell detail settings."), 0, y, PAGE_W)
        y = y - h - GAP
    end
    return y
end

local function resetKind(kind)
    local fresh = DT.Types.DefaultsFor(kind.id)
    local cfg = DT.db.types[kind.id]
    for k in pairs(cfg) do cfg[k] = nil end
    for k, v in pairs(fresh) do cfg[k] = v end
    changed()
end

local function copyLook(kind)
    local src = DT.db.types[kind.id]
    for _, other in ipairs(DT.Types.LIST) do
        local dst = DT.db.types[other.id]
        if other.id ~= kind.id then
            for _, key in ipairs(LOOK_KEYS) do
                local isSeparator = key == "separator" or key == "separatorSize"
                if not isSeparator or (other.separator and kind.separator) then dst[key] = src[key] end   -- a rule only between kinds that can have one
            end
        end
    end
    changed()
end

--- The page of one kind of tooltip. Returns its height.
local function buildKindPage(page, kind)
    local y = -4
    local _, h
    local function put(hh) y = y - hh - GAP end

    _, h = label(page, L(kind.name), 0, y, "GameFontNormalLarge", PAGE_W); put(h)
    _, h = paragraph(page, L(kind.about), 0, y, PAGE_W); put(h)

    local _, eh = label(page, L("Example"), 0, y)
    makePreview(page, 0, y - eh - 4, PREVIEW_W, kind.id)
    y = y - eh - 4 - PREVIEW_H - GAP

    y = lookControls(page, kind, y)
    y = extraControls(page, kind, y)

    y = y - 6
    button(page, L("Reset these options"), function() resetKind(kind) end, 0, y, 170)
    button(page, L("Use this look everywhere"), function() copyLook(kind) end, 180, y, 210)
    y = y - 24 - GAP
    return -y
end

--- The breakdown of a spell (what the detail key shows): its own page, under Spells.
local function buildDetails(page)
    local db = DT.db
    local function scaling() return db.spellScaling end
    local y = -4
    local _, h
    local function put(hh) y = y - hh - GAP end

    _, h = label(page, L("Spell details"), 0, y, "GameFontNormalLarge", PAGE_W); put(h)
    _, h = paragraph(page, L("The numbers behind a spell: total, DPS, coefficient, crit and more, from the game's own data."), 0, y, PAGE_W)
    put(h)
    local _, eh = label(page, L("Example"), 0, y)
    makePreview(page, 0, y - eh - 4, PREVIEW_W, "spell")
    y = y - eh - 4 - PREVIEW_H - GAP

    _, h = heading(page, L("When to show them"), 0, y, PAGE_W); put(h)
    _, h = dropdown(page, L("Show details while holding"), keyChoices(false),
        function() return db.detailMod end, function(v) DT.SetModifier("detailMod", v) end, 0, y, 240,
        function() return db.spellScaling and not db.alwaysDetails end); put(h)
    _, h = checkbox(page, L("Always show details (no key needed)"), function() return db.alwaysDetails end,
        function(v) db.alwaysDetails = v end, -4, y, nil, scaling); put(h)
    _, h = dropdown(page, L("Separate details box"), boxChoices,
        function() return db.detailBox end, function(v) db.detailBox = v end, 0, y, 260, scaling); put(h)
    _, h = paragraph(page, L("A box beside the tooltip for the details. Auto: only when another tooltip addon hides them."),
        0, y, PAGE_W)
    put(h)
    _, h = checkbox(page, L("Show a \"+\" icon when details are available"), function() return db.showPlus end,
        function(v) db.showPlus = v end, -4, y, nil, scaling); put(h)
    _, h = checkbox(page, L("Show the \"Hold key for details\" hint"), function() return db.showHint end,
        function(v) db.showHint = v end, -4, y, nil, scaling); put(h)

    _, h = heading(page, L("What to show"), 0, y, PAGE_W); put(h)
    _, h = checkbox(page, L("Name talents that raise a value"), function() return db.nameTalents end,
        function(v) db.nameTalents = v end, -4, y, nil, scaling); put(h)
    _, h = checkbox(page, L("Show the spell school"), function() return db.showSchool end,
        function(v) db.showSchool = v end, -4, y, nil, scaling); put(h)
    _, h = checkbox(page, L("Show the spell ID"), function() return db.showSpellID end,
        function(v) db.showSpellID = v end, -4, y); put(h)
    return -y
end

--- What the detail key shows under an item (ItemScaling.lua): its own page, under Items.
local function buildItemDetails(page)
    local db = DT.db
    local function scaling() return db.itemScaling end
    local y = -4
    local _, h
    local function put(hh) y = y - hh - GAP end

    _, h = label(page, L("Item details"), 0, y, "GameFontNormalLarge", PAGE_W); put(h)
    _, h = paragraph(page, L("What an item's stats are worth to your class: attack power, critical strike, health, mana and more."),
        0, y, PAGE_W)
    put(h)
    _, h = paragraph(page, L("Shown under an item while the detail key chosen in Spell details is held."), 0, y, PAGE_W)
    put(h)
    local _, eh = label(page, L("Example"), 0, y)
    makePreview(page, 0, y - eh - 4, PREVIEW_W, "itemdetails")
    y = y - eh - 4 - PREVIEW_H - GAP

    _, h = heading(page, L("What to show"), 0, y, PAGE_W); put(h)
    _, h = checkbox(page, L("Count talents, racial traits and buffs"), function() return db.scalingBonuses end,
        function(v) db.scalingBonuses = v end, -4, y, nil, scaling); put(h)
    _, h = checkbox(page, L("Show every form the druid knows"), function() return db.scalingForms ~= "current" end,
        function(v) db.scalingForms = v and "all" or "current" end, -4, y, nil, scaling); put(h)
    return -y
end

--- The modules page: every switch that turns a part of the addon on or off, in one table (a row per module: its name and
-- what it does on the left, its checkbox on the right). Nothing else in the options turns a module off.
local COL_W = 70                                  -- the width of the checkbox column

local function moduleRow(page, id, name, about, get, set, y, shade, enabled)
    local textW = PAGE_W - COL_W - 16
    local fs = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("TOPLEFT", 8, y - 6)
    fs:SetJustifyH("LEFT")
    fs:SetWidth(textW)
    fs:SetText(name)
    local h = math.max(12, fs:GetStringHeight() or 12)
    if about and about ~= "" then
        local d = page:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        d:SetPoint("TOPLEFT", 8, y - 6 - h - 2)
        d:SetJustifyH("LEFT")
        d:SetWidth(textW)
        d:SetText("|cff9d9d9d" .. about .. "|r")
        h = h + 2 + math.max(12, d:GetStringHeight() or 12)
    end
    local rowH = math.max(ROW_H + 8, h + 12)
    if shade then
        local bg = page:CreateTexture(nil, "BACKGROUND")
        bg:SetColorTexture(1, 1, 1, 0.05)
        bg:SetPoint("TOPLEFT", 0, y)
        bg:SetSize(PAGE_W, rowH)
    end
    local cb = checkbox(page, "", get, set, PAGE_W - COL_W / 2 - 12, y - (rowH - 24) / 2, nil, enabled)
    cb.module = id
    return rowH
end

local function buildModules(page)
    local db = DT.db
    local y = -4
    local _, h
    local function put(hh) y = y - hh - GAP end

    _, h = label(page, L("Modules"), 0, y, "GameFontNormalLarge", PAGE_W); put(h)

    -- the header of the table
    local on = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    on:SetPoint("TOPRIGHT", page, "TOPLEFT", PAGE_W - 8, y)
    on:SetWidth(COL_W)
    on:SetJustifyH("CENTER")
    local word = L("Enabled")
    on:SetText(word)
    local rule = page:CreateTexture(nil, "ARTWORK")
    rule:SetColorTexture(1, 1, 1, 0.14)
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", 0, y - 18)
    rule:SetPoint("TOPRIGHT", page, "TOPLEFT", PAGE_W, y - 18)
    y = y - 22

    local item = db.types.item
    local rows = {
        { "addon", L("Better Tooltip Forever"), nil, function() return db.enabled end, function(v) db.enabled = v end },
        { "itemSummary", L("Item stat summary"), L("Long bonus sentences become short stat lines, like +30 Shadow Damage."),
          function() return item.shortenStats end, function(v) item.shortenStats = v end, function() return item.enabled end },
        { "spellScaling", L("Spell scaling breakdown"), L("The numbers added under spells and abilities: coefficients, totals, DPS, crit and more."),
          function() return db.spellScaling end, function(v) db.spellScaling = v end },
        { "itemScaling", L("Item stat scaling"), L("What an item's stats are worth to your class: attack power, critical strike, health, mana and more."),
          function() return db.itemScaling end, function(v) db.itemScaling = v end },
    }
    for _, k in ipairs(DT.Types.LIST) do                      -- every kind of tooltip is a module too: its restyle switch
        local cfg = db.types[k.id]
        rows[#rows + 1] = { k.id, L(k.name), L(k.about), function() return cfg.enabled end, function(v) cfg.enabled = v end }
    end
    for i, r in ipairs(rows) do
        local rowH = moduleRow(page, r[1], r[2], r[3], r[4], r[5], y, i % 2 == 1, r[6])
        y = y - rowH
    end
    return -y + 8
end

local function buildGeneral(page)
    local db = DT.db
    local y = -4
    local _, h
    local function put(hh) y = y - hh - GAP end

    _, h = label(page, L("General"), 0, y, "GameFontNormalLarge", PAGE_W); put(h)
    _, h = paragraph(page, L("Every kind of tooltip in the game has its own page on the left: spells, items, players, creatures and more."), 0, y, PAGE_W)
    put(h)

    _, h = heading(page, L("Colour theme"), 0, y, PAGE_W); put(h)
    _, h = dropdown(page, L("Text theme"), themeChoices, function() return db.theme end,
        function(v) db.theme = v end, 0, y, 260); put(h)
    local _, eh = label(page, L("Example"), 0, y)
    makePreview(page, 0, y - eh - 4, PREVIEW_W, "general")
    y = y - eh - 4 - PREVIEW_H - GAP

    _, h = heading(page, L("Behaviour"), 0, y, PAGE_W); put(h)
    _, h = dropdown(page, L("Show the game's own tooltip while holding"), keyChoices(true),
        function() return db.bypassMod end, function(v) DT.SetModifier("bypassMod", v) end, 0, y, 240); put(h)
    _, h = checkbox(page, L("Hide the tooltip at the mouse at once (no fade out)"), function() return db.instantHide end,
        function(v) db.instantHide = v end, -4, y); put(h)

    y = y - 6
    button(page, L("Reset everything to defaults"), function() DT.ResetDefaults(); Options.RefreshWidgets() end, 0, y, 240)
    y = y - 24 - GAP
    _, h = paragraph(page, "v" .. DT.version .. "  -  " .. L("data from build") .. " " .. (DT.dataBuild or "?"), 0, y, PAGE_W)
    y = y - h
    return -y
end

-- ---------------------------------------------------------------------------------------------
-- The panel: header, list on the left, scrolling page on the right
-- ---------------------------------------------------------------------------------------------
local ENTRIES                                  -- { id = "general" | kind id, label = key }
local function entries()
    if ENTRIES then return ENTRIES end
    ENTRIES = { { id = "general", label = "General" }, { id = "modules", label = "Modules" } }
    for _, k in ipairs(DT.Types.LIST) do
        ENTRIES[#ENTRIES + 1] = { id = k.id, label = k.short, kind = k }
        if k.id == "spell" then ENTRIES[#ENTRIES + 1] = { id = "details", label = "Spell details", sub = true } end
        if k.id == "item" then ENTRIES[#ENTRIES + 1] = { id = "itemdetails", label = "Item details", sub = true } end
    end
    return ENTRIES
end

local function newEntry(parent, entry, y, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(SIDE_W, ROW_H)
    b:SetPoint("TOPLEFT", 0, y)
    b:SetNormalFontObject("GameFontHighlight")
    b:SetText(L(entry.label))
    local fs = b.GetFontString and b:GetFontString()
    if fs then
        fs:SetJustifyH("LEFT")
        fs:ClearAllPoints()
        fs:SetPoint("LEFT", b, "LEFT", entry.sub and 26 or 12, 0)          -- a sub page is indented under its kind
    end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
    local bar = b:CreateTexture(nil, "OVERLAY")
    bar:SetColorTexture(1, 0.82, 0, 1)
    bar:SetSize(3, ROW_H - 8)
    bar:SetPoint("LEFT", b, "LEFT", 2, 0)
    bar:Hide()
    b.bar = bar
    b:SetScript("OnClick", function() onClick(entry.id) end)
    return b
end

--- Is `id` a page of the panel ("general", "modules", "details", "itemdetails" or the id of a kind of tooltip)?
function Options.IsPage(id)
    return id == "general" or id == "modules" or id == "details" or id == "itemdetails" or (id ~= nil and DT.Types.BY_ID[id] ~= nil)
end

--- Build the whole panel inside `frame`. `frame` fills the settings area (or the standalone window).
local function buildPanel(frame)
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(DT.ICON)
    icon:SetSize(32, 32)
    icon:SetPoint("TOPLEFT", 14, -12)
    label(frame, L("Better Tooltip Forever"), 54, -12, "GameFontNormalLarge")
    label(frame, "|cff808080v" .. DT.version .. "|r", 54, -34, "GameFontHighlightSmall")

    -- the list on the left
    local side = CreateFrame("Frame", nil, frame)
    side:SetPoint("TOPLEFT", 12, -56)
    side:SetSize(SIDE_W, 12 * ROW_H + 30)
    local sideButtons = {}
    local y = 0
    local all = entries()

    -- the page on the right: a viewport that clips, and the content that slides inside it
    local view = CreateFrame("Frame", nil, frame)
    view:SetPoint("TOPLEFT", side, "TOPRIGHT", 14, 0)
    view:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 12)
    if view.SetClipsChildren then view:SetClipsChildren(true) end
    view:EnableMouseWheel(true)
    local content = CreateFrame("Frame", nil, view)
    content:SetPoint("TOPLEFT", view, "TOPLEFT", 0, 0)
    content:SetSize(PAGE_W + 8, 10)
    local thumb = view:CreateTexture(nil, "OVERLAY")
    thumb:SetColorTexture(1, 0.82, 0, 0.55)
    thumb:SetWidth(4)
    thumb:Hide()

    local pages, scroll = {}, 0
    local function viewHeight()
        local h = view.GetHeight and view:GetHeight() or 0
        return (type(h) == "number" and h > 50) and h or 400
    end
    local function applyScroll()
        local max = math.max(0, (content.pageHeight or 0) - viewHeight())
        scroll = math.max(0, math.min(max, scroll))
        content:ClearAllPoints()
        content:SetPoint("TOPLEFT", view, "TOPLEFT", 0, scroll)
        if max > 0 then
            local track = viewHeight()
            local th = math.max(20, track * track / (content.pageHeight or track))
            thumb:ClearAllPoints()
            thumb:SetSize(4, th)
            thumb:SetPoint("TOPRIGHT", view, "TOPRIGHT", 0, -(track - th) * scroll / max)
            thumb:Show()
        else
            thumb:Hide()
        end
    end
    view:SetScript("OnMouseWheel", function(_, delta)
        if menu and menu:IsShown() then closeMenu() end
        scroll = scroll - delta * 40
        applyScroll()
    end)

    local function paintList()
        for _, b in ipairs(sideButtons) do
            local e = b.entry
            local selected = e.id == frame.__dtPage
            local cfg = e.kind and DT.db.types[e.kind.id]
            local font = selected and "GameFontNormal" or ((cfg and not cfg.enabled) and "GameFontDisable" or "GameFontHighlight")
            b:SetNormalFontObject(font)
            if b.bar then if selected then b.bar:Show() else b.bar:Hide() end end
        end
    end

    local function select(id)
        closeMenu()
        panelFrame = frame
        Options.selected, frame.__dtPage = id, id
        for pid, page in pairs(pages) do if pid == id then page:Show() else page:Hide() end end
        local page = pages[id]
        if not page then
            page = CreateFrame("Frame", nil, content)
            page:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
            page:SetWidth(PAGE_W)
            pages[id] = page
            local height
            if id == "general" then height = buildGeneral(page)
            elseif id == "modules" then height = buildModules(page)
            elseif id == "details" then height = buildDetails(page)
            elseif id == "itemdetails" then height = buildItemDetails(page)
            else height = buildKindPage(page, DT.Types.BY_ID[id]) end
            page:SetHeight(height)
            page.pageHeight = height
        end
        page:Show()
        content.pageHeight = page.pageHeight
        content:SetHeight(page.pageHeight)
        scroll = 0
        applyScroll()
        Options.RefreshWidgets()
        paintList()
    end
    frame.__dtSelect = select

    for i, entry in ipairs(all) do
        local b = newEntry(side, entry, y, select)
        b.entry = entry
        sideButtons[#sideButtons + 1] = b
        y = y - ROW_H
        if i == 1 then                                      -- a small heading over the kinds
            local fs = side:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            fs:SetPoint("TOPLEFT", 12, y - 8)
            fs:SetText("|cff808080" .. L("Tooltips") .. "|r")
            y = y - 28
        end
    end
    widgets[#widgets + 1] = paintList
    view:SetScript("OnSizeChanged", applyScroll)
    if not Options.IsPage(Options.selected) then Options.selected = "general" end
    select(Options.selected)
end

local function showPanel(frame)
    if not DT.db then return end
    panelFrame = frame
    if not frame.__dtBuilt then
        buildPanel(frame)
        frame.__dtBuilt = true
    elseif frame.__dtPage ~= Options.selected then
        frame.__dtSelect(Options.selected)
    else
        Options.RefreshWidgets()
    end
end

function Options.Select(id)
    if Options.IsPage(id) then
        Options.selected = id
        if panelFrame then panelFrame.__dtSelect(id) end
    end
end

-- ---------------------------------------------------------------------------------------------
-- The options window (its own window: /btf, the button in Esc > Options > AddOns, the addon compartment)
-- ---------------------------------------------------------------------------------------------
--- Close the game's own settings window (and the Esc menu) when ours opens, so they do not stay behind it.
-- Not in combat: closing a protected panel from addon code would taint it.
local function closeGameSettings()
    if InCombatLockdown and InCombatLockdown() then return end
    pcall(function()
        if SettingsPanel and SettingsPanel:IsShown() then
            if HideUIPanel then HideUIPanel(SettingsPanel) else SettingsPanel:Hide() end
        end
        if GameMenuFrame and GameMenuFrame:IsShown() then
            if HideUIPanel then HideUIPanel(GameMenuFrame) else GameMenuFrame:Hide() end
        end
    end)
end

local function buildWindow()
    local f = CreateFrame("Frame", "BetterTooltipForeverOptions", UIParent, "BackdropTemplate")
    f:SetSize(740, 580)
    f:SetPoint("CENTER")
    f:SetFrameStrata("FULLSCREEN_DIALOG")                                  -- above the game's settings, when opened from there
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
                    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32,
                    insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    -- the dialog texture lets the game show through: a solid layer under it makes the window opaque
    local solid = f:CreateTexture(nil, "BACKGROUND", nil, -8)
    solid:SetPoint("TOPLEFT", 11, -12)
    solid:SetPoint("BOTTOMRIGHT", -12, 11)
    solid:SetColorTexture(0.06, 0.06, 0.08, 1)
    f:Hide()
    table.insert(UISpecialFrames, "BetterTooltipForeverOptions")           -- Esc closes it
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -6, -6)

    local inner = CreateFrame("Frame", nil, f)
    inner:SetPoint("TOPLEFT", 10, -8)
    inner:SetPoint("BOTTOMRIGHT", -10, 8)
    f.inner = inner
    f:SetScript("OnShow", function() closeGameSettings(); showPanel(inner) end)
    return f
end

--- Show the options window, or hide it when it is already open (/btf window).
function Options.OpenWindow()
    if not DT.db then return end
    if not windowFrame then windowFrame = buildWindow() end
    if windowFrame:IsShown() then windowFrame:Hide() else windowFrame:Show() end
end

--- Open the options window (on `page`: "general", "modules", "details", "itemdetails" or the id of a kind of tooltip).
-- An open window stays open and goes to that page.
function Options.Open(page)
    if not DT.db then return end
    if Options.IsPage(page) then Options.selected = page end
    if not windowFrame then windowFrame = buildWindow() end
    if windowFrame:IsShown() then showPanel(windowFrame.inner) else windowFrame:Show() end
    if windowFrame.Raise then windowFrame:Raise() end
end

-- ---------------------------------------------------------------------------------------------
-- Registration with the game's settings (Esc > Options > AddOns): only the way in. The options themselves are in the window.
-- ---------------------------------------------------------------------------------------------
--- What the game's settings show for the addon: its name, its version and the button that opens the window.
local function buildLauncher(panel)
    local icon = panel:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(DT.ICON)
    icon:SetSize(32, 32)
    icon:SetPoint("TOPLEFT", 14, -14)
    label(panel, L("Better Tooltip Forever"), 54, -14, "GameFontNormalLarge")
    label(panel, "|cff808080v" .. DT.version .. "|r", 54, -36, "GameFontHighlightSmall")
    button(panel, L("Open options"), function() Options.Open() end, 16, -64, 220)
end

DT.On("PLAYER_LOGIN", function()
    pcall(function()
        if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
        local panel = CreateFrame("Frame")
        panel.name = "Better Tooltip Forever"
        panel:SetScript("OnShow", function(self)
            if DT.db and not self.__dtBuilt then self.__dtBuilt = true; buildLauncher(self) end
        end)
        panel.OnRefresh = function() Options.RefreshWidgets() end
        panel.OnCommit = function() end
        panel.OnDefault = function() DT.ResetDefaults(); Options.RefreshWidgets() end
        Options.category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(Options.category)
        Options.panel = panel
    end)
end)

-- The addon compartment (the menu of the minimap button, in clients that have one): see ## AddonCompartmentFunc in the .toc
function BetterTooltipForever_OnAddonCompartmentClick() Options.Open() end
