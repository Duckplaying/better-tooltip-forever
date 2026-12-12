-- Better Tooltip Forever: the fonts the player can choose from.
--
-- A font is stored as the path of its file ("Fonts\\FRIZQT__.TTF"), or "default" for the game's own. The list is
-- every font the game itself uses (the font objects it defines, which includes the ones its translations need)
-- plus every font registered in LibSharedMedia-3.0 by any addon, when that library is loaded. Each file is tried
-- on a hidden font string first, so the list never offers a font that would draw nothing.
local _, DT = ...
local Fonts = {}
DT.Fonts = Fonts

-- Friendly names for the files the game ships; every other font is named after its file.
local KNOWN = {
    ["frizqt__"] = "Friz Quadrata", ["arialn"] = "Arial Narrow", ["skurri"] = "Skurri", ["morpheus"] = "Morpheus",
    ["2002"] = "2002", ["2002b"] = "2002 Bold", ["arhei"] = "AR Heiti", ["arkai_c"] = "AR Kaiti", ["arkai_t"] = "AR Kaiti Thin",
    ["bhei00m"] = "Heiti Medium", ["bhei01b"] = "Heiti Bold", ["bkai00m"] = "Kaiti Medium", ["blei00d"] = "Lei Bold",
    ["nimrodmt"] = "Nimrod", ["frizqt___cyr"] = "Friz Quadrata Cyrillic", ["arialn_cyr"] = "Arial Narrow Cyrillic",
}
-- The files every client has: offered even if the game defines no font object that uses them.
local BUILT_IN = { "Fonts\\FRIZQT__.TTF", "Fonts\\ARIALN.TTF", "Fonts\\SKURRI.TTF", "Fonts\\MORPHEUS.TTF" }

local function key(path) return (path:lower():gsub("/", "\\")) end

--- "Fonts\\ARKai_T.TTF" -> "AR Kaiti Thin"; an unknown file -> "Some Name" from "Some_Name.ttf".
function Fonts.Name(path)
    if path == "default" or type(path) ~= "string" then return nil end
    local file = path:match("([^\\/]+)$") or path
    local stem = file:gsub("%.[%w]+$", "")
    local known = KNOWN[stem:lower()]
    if known then return known end
    return (stem:gsub("[_%-]+", " "):gsub("%s+$", ""))
end

local probe
--- Can the game load this font file? (SetFont reports it; a missing file would otherwise draw nothing.)
local function loadable(path)
    if not probe then
        local parent = _G.UIParent
        if not (parent and parent.CreateFontString) then return true end
        probe = parent:CreateFontString(nil, "OVERLAY")
    end
    local ok, result = pcall(probe.SetFont, probe, path, 12, "")
    return ok and result ~= false
end

local list
local function collect()
    local found, seen = {}, {}
    local function add(path, name)
        if type(path) ~= "string" or path == "" then return end
        local k = key(path)
        if seen[k] then
            if name and not seen[k].named then seen[k].name, seen[k].named = name, true end    -- a registered name beats a file name
            return
        end
        if not loadable(path) then return end
        seen[k] = { path = path, name = name or Fonts.Name(path), named = name ~= nil }
        found[#found + 1] = seen[k]
    end

    for _, path in ipairs(BUILT_IN) do add(path) end

    -- every font object the game defines ("GameFontNormal", "SystemFont_Med1" ...): the files they use
    if type(_G.GetFonts) == "function" then
        local ok, names = pcall(_G.GetFonts)
        if ok and type(names) == "table" then
            for _, name in ipairs(names) do
                local object = _G[name]
                if type(object) == "table" and object.GetFont then
                    local fine, path = pcall(object.GetFont, object)
                    if fine then add(path) end
                end
            end
        end
    end

    -- LibSharedMedia: the media registry addons share
    local lsm = _G.LibStub and _G.LibStub("LibSharedMedia-3.0", true)
    if lsm and lsm.HashTable then
        local ok, hash = pcall(lsm.HashTable, lsm, "font")
        if ok and type(hash) == "table" then
            for name, path in pairs(hash) do add(path, name) end
        end
    end

    table.sort(found, function(a, b)
        local x, y = a.name:lower(), b.name:lower()
        if x ~= y then return x < y end
        return a.path < b.path
    end)
    return found
end

--- Every usable font as { { path, name }, ... }, sorted by name. Built once; pass true to look again (e.g. after
-- an addon registered more fonts).
function Fonts.List(refresh)
    if not list or refresh then list = collect() end
    return list
end

--- The file to use for a saved choice, or nil for the game's own font.
function Fonts.Path(id)
    if type(id) ~= "string" or id == "" or id == "default" then return nil end
    return id
end
