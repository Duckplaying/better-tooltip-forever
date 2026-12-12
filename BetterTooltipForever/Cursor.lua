-- Better Tooltip Forever: world objects (ore, herbs, signs, chests ...) get their tooltip at the mouse cursor.
--
-- The game puts the tooltip of what is under the mouse at its default anchor (bottom right). For an object it hangs
-- from a small frame that follows the cursor instead, and goes back to its own anchors as soon as the tooltip is
-- cleared or hidden. Only a default-anchored tooltip is moved: one an action button or a bag placed itself is left
-- alone, as is a tooltip while the bypass key is held.
local _, DT = ...
local Cursor = {}
DT.Cursor = Cursor

local OFFSET = 16
local tracker                     -- a 1 px frame that sits at the cursor; the tooltip hangs from it
local following = false
local defaultAnchored = false     -- GameTooltip_SetDefaultAnchor was the last thing that placed the tooltip
local saved                       -- the tooltip's own anchors, put back when it stops following
local placing = false             -- true while we move the tooltip, so our own SetPoint hook ignores it
local lastX, lastY, lastScale

local function savePoints(tt)
    local points = {}
    for i = 1, (tt:GetNumPoints() or 0) do
        local point, rel, relPoint, x, y = tt:GetPoint(i)
        if point then points[#points + 1] = { point, rel, relPoint, x, y } end
    end
    return #points > 0 and points or nil
end

--- Move the tracker to the cursor (only when the cursor moved).
local function moveTracker()
    local x, y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    if type(x) ~= "number" or type(y) ~= "number" or type(scale) ~= "number" or scale <= 0 then return false end
    if x == lastX and y == lastY and scale == lastScale then return true end
    lastX, lastY, lastScale = x, y, scale
    tracker:ClearAllPoints()
    tracker:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    return true
end

local function place()
    placing = true
    local ok = pcall(function()
        GameTooltip:ClearAllPoints()
        GameTooltip:SetPoint("BOTTOMLEFT", tracker, "BOTTOMLEFT", OFFSET, OFFSET)
    end)
    placing = false
    return ok
end

local function stop(restore)
    if not following then return end
    following = false
    lastX, lastY = nil, nil
    tracker:Hide()
    local points = saved
    saved = nil
    if not restore or not points then return end
    placing = true
    pcall(function()
        GameTooltip:ClearAllPoints()
        for _, p in ipairs(points) do GameTooltip:SetPoint(p[1], p[2], p[3], p[4], p[5]) end
    end)
    placing = false
end

function Cursor.Stop() stop(true) end

local function start()
    if following then return end
    saved = savePoints(GameTooltip)
    if not saved then return end
    following = true
    tracker:Show()
    if not (moveTracker() and place()) then Cursor.Stop() end
end

function Cursor.IsFollowing() return following end

local installed = false
function Cursor.Install()
    if installed then return end
    if not (hooksecurefunc and CreateFrame and GameTooltip and TooltipDataProcessor
            and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType) then return end
    installed = true
    tracker = CreateFrame("Frame", nil, UIParent)
    tracker:SetSize(1, 1)
    tracker:Hide()
    Cursor.tracker = tracker
    tracker:SetScript("OnUpdate", function() if following then moveTracker() end end)

    -- SetDefaultAnchor calls SetOwner first, so the flag is set after that reset.
    hooksecurefunc(GameTooltip, "SetOwner", function() defaultAnchored = false; stop(false) end)
    hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tt) if tt == GameTooltip then defaultAnchored = true end end)
    -- The game places a default tooltip again when it refreshes: undone at once.
    hooksecurefunc(GameTooltip, "SetPoint", function() if following and not placing then pcall(place) end end)
    GameTooltip:HookScript("OnTooltipCleared", Cursor.Stop)
    GameTooltip:HookScript("OnHide", Cursor.Stop)

    local T = Enum.TooltipDataType
    if T.Object then
        TooltipDataProcessor.AddTooltipPostCall(T.Object, function(tt)
            if tt ~= GameTooltip then return end
            local db = DT.db
            local cfg = DT.Types.Active("object")
            if not db or not db.enabled or not (cfg and cfg.atCursor) or not defaultAnchored then return end
            DT.Tooltip.Track(tt)
            if DT.Bypassed() then Cursor.Stop(); return end
            pcall(start)
        end)
    end
end
