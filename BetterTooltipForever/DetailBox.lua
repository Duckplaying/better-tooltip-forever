-- Better Tooltip Forever: the spell breakdown in a box of the addon's own, for when the game's tooltip cannot show it.
--
-- Another tooltip addon "on top" can take the breakdown away in ways no hook order prevents: it makes the game's
-- tooltip transparent (or moves it off the screen) and draws one of its own, it clears the lines and writes them
-- again, or it hides the tooltip. The box is a plain frame, not a GameTooltip: no tooltip post-call or skin reaches
-- it. While a spell is hovered the addon looks whether what it wrote can still be seen; while the detail key is held
-- and it cannot, the same lines are shown in the box.
--
-- db.detailBox: "auto" (only when the tooltip does not show them) | "always" (never inside the tooltip) |
-- "never" (only inside the tooltip, as before).
--
-- A tooltip found out of sight is "taken over": until it is seen again the addon writes nothing into it (an addon
-- drawing its own would copy our lines into its copy, in whole or in part, beside the box).
--
-- Cheap: the watching frame runs only while a tooltip with a breakdown is being hovered.
local _, DT = ...
local Box = {}
DT.DetailBox = Box

local issecret = issecretvalue or function() return false end

local DELAY = 0.1                 -- seconds something must stay wrong: one frame of a tooltip being redrawn is not it
local MAX_WIDTH, PAD, SPACING, GAP = 320, 10, 2, 8

local state                       -- the hovered spell: { tt, id, kind, owner, written, cleared, bad, flip }
local previous                    -- the one being replaced while its tooltip is filled again
local takenOver = setmetatable({}, { __mode = "k" })      -- tooltip -> { [kind] = true }
local watched = setmetatable({}, { __mode = "k" })        -- tooltips whose OnTooltipCleared we listen to
local ticker, frame

local function mode()
    return DT.db and DT.db.detailBox or "auto"
end

--- Has another addon taken this tooltip's place for this kind (spell / aura)?
function Box.TakenOver(tt, kind)
    if mode() ~= "auto" then return false end
    local t = takenOver[tt]
    return t and t[kind] or false
end

--- Does the breakdown go inside the tooltip?
function Box.InTooltip(tt, kind)
    return mode() ~= "always" and not Box.TakenOver(tt, kind)
end

local function hideBox()
    Box.shown = false
    Box.content = nil
    if frame then frame:Hide() end
end

local function drop()
    state, previous = nil, nil
    hideBox()
    if ticker then ticker:Hide() end
end

--- The tooltip is being given new content.
function Box.Begin(tt)
    if state and state.tt == tt then previous, state = state, nil end
end

--- The tooltip now shows spell (or item) `id`, which has a breakdown. `written`: the lines put inside it (nil: none).
-- `source` (items): { title = the name shown on the first line, lines = function giving the lines }; a spell has none.
function Box.Watch(tt, kind, id, written, source)
    if mode() == "never" or not ticker then return end
    if not watched[tt] and type(tt.HookScript) == "function" then
        watched[tt] = true
        tt:HookScript("OnTooltipCleared", function(self)
            if state and state.tt == self then state.cleared = true end
        end)
    end
    local st = { tt = tt, kind = kind, id = id, written = written, bad = 0, flip = 0, source = source }
    st.owner = type(tt.GetOwner) == "function" and tt:GetOwner() or nil
    -- the game fills a hovered action button's tooltip again several times a second: that must not restart the count
    if previous and previous.tt == tt and previous.id == id then st.bad, st.flip = previous.bad, previous.flip end
    state, previous = st, nil
    ticker:Show()
end

-- ---------------------------------------------------------------------------------------------
-- What can be seen
-- ---------------------------------------------------------------------------------------------
local function number(f, method)
    if type(f) ~= "table" or type(f[method]) ~= "function" then return nil end
    local ok, v = pcall(f[method], f)
    if ok and not issecret(v) and type(v) == "number" then return v end
end

--- Shown, but nobody can see it: transparent, inside something hidden, or moved off the screen.
local function outOfSight(tt)
    if type(tt.IsVisible) == "function" and tt:IsVisible() == false then return true end
    local alpha = number(tt, "GetEffectiveAlpha") or number(tt, "GetAlpha")
    if alpha and alpha < 0.05 then return true end
    local right, top = number(tt, "GetRight"), number(tt, "GetTop")
    return (right ~= nil and right < 0) or (top ~= nil and top < 0)
end

local function plain(text)
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

--- Are all the lines we wrote still in the tooltip?
local function stillWritten(st)
    if not st.written then return false end
    local tt = st.tt
    local name = tt:GetName()
    if not name then return false end
    local there = {}
    for i = 1, tt:NumLines() do
        local fs = _G[name .. "TextLeft" .. i]
        if fs and fs.GetText and not (fs.IsShown and fs:IsShown() == false) then
            local text = fs:GetText()
            if not issecret(text) and type(text) == "string" then there[plain(text)] = true end
        end
    end
    for _, line in ipairs(st.written) do
        if not there[plain(line)] then return false end
    end
    return true
end

--- The owner when it is something the mouse can be over (a button, a unit frame), not the screen itself.
local function pointable(owner)
    if not owner or owner == UIParent or owner == _G.WorldFrame or type(owner.IsMouseOver) ~= "function" then return nil end
    return owner
end

local function hovered(owner)
    if type(owner.IsVisible) == "function" and owner:IsVisible() == false then return false end
    return owner:IsMouseOver() and true or false
end

--- Is the spell still being looked at?
local function alive(st)
    local tt = st.tt
    local owner = pointable(st.owner)
    if not tt:IsShown() then
        -- another addon may keep the game's tooltip hidden: the button under the mouse says the hover goes on
        return owner ~= nil and hovered(owner)
    end
    if type(tt.GetOwner) == "function" and tt:GetOwner() ~= st.owner then return false end
    if st.cleared then
        local data = type(tt.GetTooltipData) == "function" and tt:GetTooltipData()
        if data then return not issecret(data.id) and data.id == st.id end      -- the game put something else in it
        return owner ~= nil and hovered(owner)                                  -- written again as plain text
    end
    if owner and outOfSight(tt) then return hovered(owner) end
    return true
end

-- ---------------------------------------------------------------------------------------------
-- The box
-- ---------------------------------------------------------------------------------------------
local function build()
    frame = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    frame:SetFrameStrata("TOOLTIP")
    frame:SetFrameLevel(9000)                 -- above whatever another addon draws where the tooltip was
    frame:SetClampedToScreen(true)
    frame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                        tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
    frame:SetBackdropColor(0, 0, 0, 0.95)
    frame.lines = {}
    frame:Hide()
end

local function setFont(fs, size)
    local cfg = DT.Types.Active("spell")
    local path = cfg and DT.Fonts and DT.Fonts.Path(cfg.font)
    size = tonumber(size) or 0
    fs:SetFontObject("GameTooltipText")
    if not path and size <= 0 then return end
    local base, baseSize, flags = fs:GetFont()
    if type(base) ~= "string" then return end
    if fs:SetFont(path or base, size > 0 and size or baseSize, flags) == false then
        fs:SetFont(base, size > 0 and size or baseSize, flags)
    end
end

--- Write the lines into the box and size it around them.
local function layout(texts)
    local cfg = DT.Types.Active("spell")
    local width = 0
    for i, text in ipairs(texts) do
        local fs = frame.lines[i]
        if not fs then
            fs = frame:CreateFontString(nil, "OVERLAY", "GameTooltipText")
            fs:SetJustifyH("LEFT")
            frame.lines[i] = fs
        end
        setFont(fs, cfg and (i == 1 and cfg.titleSize or cfg.textSize))
        fs:SetWidth(0)                         -- (no width: the string's own)
        fs:SetText(text)
        width = math.max(width, number(fs, "GetStringWidth") or MAX_WIDTH)
    end
    width = math.min(math.ceil(width), MAX_WIDTH)
    local y = PAD
    for i = 1, #texts do
        local fs = frame.lines[i]
        fs:SetWidth(width)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -y)
        fs:Show()
        y = y + (number(fs, "GetStringHeight") or 12) + SPACING
    end
    for i = #texts + 1, #frame.lines do frame.lines[i]:Hide() end
    frame:SetSize(width + 2 * PAD, y - SPACING + PAD)
end

--- Beside the tooltip (or, when that is hidden or off the screen, beside the button it belongs to), on the side
-- with more room.
local function place(st)
    local tt = st.tt
    local right = number(tt, "GetRight")
    local usable = tt:IsShown() and not (right and right < 0)
    local target = usable and tt or pointable(st.owner)
    frame:ClearAllPoints()
    if not target then
        frame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -360, 120)
        return
    end
    local x, screen = number(target, "GetCenter"), number(UIParent, "GetWidth")
    local scale, ours = number(target, "GetEffectiveScale"), number(UIParent, "GetEffectiveScale")
    if x and scale and ours and ours > 0 then x = x * scale / ours end
    if x and screen and x < screen / 2 then
        frame:SetPoint("TOPLEFT", target, "TOPRIGHT", GAP, 0)
    else
        frame:SetPoint("TOPRIGHT", target, "TOPLEFT", -GAP, 0)
    end
end

--- What the box says for a spell: its name and the breakdown (nil when there is none to show).
local function textsFor(st)
    if st.source then                                                            -- an item: its lines come from the item scaling
        local ok, lines = pcall(st.source.lines)
        if not ok then DT.ReportError("detail box", lines); return nil end
        if not lines then return nil end
        local texts = { st.source.title or "Better Tooltip Forever" }
        for _, l in ipairs(lines) do texts[#texts + 1] = l end
        return texts
    end
    local ok, lines = pcall(DT.Tooltip.BuildLines, st.id)
    if not ok then DT.ReportError("detail box", lines); return nil end
    if not lines then return nil end
    local texts = { DT.Tooltip.spellName(st.id) or "Better Tooltip Forever" }
    for _, l in ipairs(lines) do texts[#texts + 1] = l end
    if DT.db.showSpellID then
        texts[#texts + 1] = "|cff" .. DT.Sections.Theme(DT.db.theme).dim .. DT.L["Spell ID"] .. ": " .. st.id .. "|r"
    end
    return texts
end

local function showBox(st)
    local texts = textsFor(st)
    if not texts then hideBox(); return end
    local key = table.concat(texts, "\n") .. DT.optVersion .. tostring(st.tt) .. tostring(st.owner)
    if not frame then build() end
    if Box.shown and Box.key == key then return end
    local ok, err = pcall(function()
        layout(texts)
        place(st)
        frame:Show()
    end)
    if not ok then DT.ReportError("detail box", err); return end
    Box.shown, Box.key, Box.content = true, key, texts
end

local function tick(_, elapsed)
    local st = state
    local db = DT.db
    if not st or not db or not db.enabled or mode() == "never" or DT.Bypassed() or not alive(st) then drop(); return end
    local tt = st.tt
    local shown = tt:IsShown()
    local unseen = shown and outOfSight(tt)

    if mode() == "auto" and shown then
        -- another addon took the tooltip's place (or gave it back): fill it again, with or without our lines
        if unseen ~= Box.TakenOver(tt, st.kind) then
            st.flip = st.flip + elapsed
            if st.flip >= DELAY then
                st.flip = 0
                takenOver[tt] = takenOver[tt] or {}
                takenOver[tt][st.kind] = unseen
                DT.Tooltip.Refresh(tt)
                return
            end
        else
            st.flip = 0
        end
    end

    if not DT.WantsDetails() then st.bad = 0; hideBox(); return end
    if shown and not unseen and stillWritten(st) then st.bad = 0; hideBox(); return end
    st.bad = st.bad + elapsed
    -- no waiting when it is known that the breakdown is not in the tooltip
    if st.bad >= DELAY or not Box.InTooltip(tt, st.kind) then showBox(st) end
end

function Box.Install()
    if ticker or not CreateFrame then return end
    ticker = CreateFrame("Frame")
    ticker:Hide()
    ticker:SetScript("OnUpdate", function(self, elapsed)
        local ok, err = pcall(tick, self, elapsed)
        if not ok then drop(); DT.ReportError("detail box", err) end
    end)
    Box.ticker = ticker
end
