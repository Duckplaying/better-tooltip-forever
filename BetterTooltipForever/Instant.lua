-- Better Tooltip Forever: the tooltip at the mouse (a unit, an ore vein, a herb, a chest ...) goes away at once instead
-- of fading out.
--
-- The game hides it with a fade of its own when the cursor leaves what it described. That fade is started and run by the
-- game's engine, so calling it a function we could hook is not enough (the first attempt hooked GameTooltip:FadeOut and
-- the fade stayed). Three nets are cast instead, and any of them is enough:
--   1. GameTooltip:FadeOut() and the UI's own UIFrameFade helpers are turned into a Hide() when they target the tooltip.
--   2. While the tooltip is shown a tiny frame looks at its alpha every frame: an alpha that FALLS means a fade has
--      begun (an alpha another addon set once stays put and is left alone), and the tooltip is hidden on that very frame.
--   3. The alpha is put back to what it was, so the next tooltip is not born transparent.
-- Only the tooltip the game anchors by itself (GameTooltip_SetDefaultAnchor: what the mouse is over in the world and in
-- unit frames) is touched; the hint of an action button or a bag leaves the way it always did.
local _, DT = ...
local Instant = {}
DT.Instant = Instant

local watcher                     -- the frame whose OnUpdate watches the alpha (only runs while the tooltip is shown)
local worldTip = false            -- the tooltip is the default-anchored one
local baseAlpha, lastAlpha

function Instant.Enabled()
    local db = DT.db
    return db and db.enabled and db.instantHide and not DT.Bypassed()
end

-- An alpha nobody can see is never the one to put back: the next tooltip would be born invisible.
local function usable(alpha) return type(alpha) == "number" and alpha > 0.05 end

--- Is the mouse still on the unit this tooltip describes? Then nothing was left: whatever lowers the alpha is not
-- the fade of this tooltip (a fade left over from the one before, another addon), and hiding it would take away a
-- tooltip that is current. Walking through a crowd it is what makes one unit's tooltip show and the next one's not.
local function onUnit(tt)
    if not (UnitExists and UnitIsUnit and type(tt.GetUnit) == "function") then return false end
    local ok, _, unit = pcall(tt.GetUnit, tt)
    if not ok or type(unit) ~= "string" or (issecretvalue and issecretvalue(unit)) then return false end
    local ok2, same = pcall(function() return UnitExists(unit) and UnitIsUnit(unit, "mouseover") end)
    return ok2 and same == true
end

local function hideNow(tt)
    local alpha = usable(baseAlpha) and baseAlpha or 1
    pcall(tt.Hide, tt)
    if tt.SetAlpha then pcall(tt.SetAlpha, tt, alpha) end
end

local function check()
    local tt = GameTooltip
    if not worldTip or not Instant.Enabled() then return end
    local alpha = tt:GetAlpha()
    if type(alpha) ~= "number" then return end
    -- straight to nothing is no fade: another tooltip addon hid the game's tooltip to draw its own. Hiding it would
    -- take that one away too, and the alpha to put back stays the one from before.
    if alpha <= 0.001 and lastAlpha and lastAlpha - alpha > 0.5 then return end
    if lastAlpha and alpha < lastAlpha - 0.001 then
        if onUnit(tt) then
            pcall(tt.SetAlpha, tt, lastAlpha)             -- the unit under the mouse keeps its tooltip, whole
            return
        end
        hideNow(tt)                                       -- the engine began to fade it out
        return
    end
    if usable(alpha) then baseAlpha = alpha end
    lastAlpha = alpha
end

local function watch(on)
    if not watcher then return end
    if on then
        local alpha = GameTooltip:GetAlpha()
        baseAlpha = usable(alpha) and alpha or 1
        lastAlpha = type(alpha) == "number" and alpha or baseAlpha
        watcher:SetScript("OnUpdate", check)
    else
        watcher:SetScript("OnUpdate", nil)
        lastAlpha = nil
    end
end

local installed = false
function Instant.Install()
    if installed or not (hooksecurefunc and CreateFrame and GameTooltip) then return end
    installed = true
    watcher = CreateFrame("Frame")
    Instant.watcher = watcher

    -- SetDefaultAnchor calls SetOwner first, so the flag is set after that reset.
    hooksecurefunc(GameTooltip, "SetOwner", function() worldTip = false end)
    hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tt) if tt == GameTooltip then worldTip = true end end)

    -- net 1
    if GameTooltip.FadeOut then
        hooksecurefunc(GameTooltip, "FadeOut", function(self)
            if Instant.Enabled() and worldTip then hideNow(self) end
        end)
    end
    for _, name in ipairs({ "UIFrameFadeOut", "UIFrameFade" }) do
        if type(_G[name]) == "function" then
            hooksecurefunc(name, function(frame, fadeInfo)
                -- UIFrameFade serves the fade IN as well (its second argument says which way it goes)
                if type(fadeInfo) == "table" and fadeInfo.mode == "IN" then return end
                if frame == GameTooltip and worldTip and Instant.Enabled() then hideNow(frame) end
            end)
        end
    end

    -- net 2: the watcher runs only while the tooltip is on screen
    GameTooltip:HookScript("OnShow", function() watch(true) end)
    GameTooltip:HookScript("OnHide", function() watch(false) end)
    if GameTooltip:IsShown() then watch(true) end
end

--- Is the tooltip the default-anchored one (what Cursor.lua also needs to know)?
function Instant.IsWorldTooltip() return worldTip end
