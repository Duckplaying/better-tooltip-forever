-- Better Tooltip Forever: the kinds of tooltip the addon knows. Every tooltip the game shows belongs to exactly one
-- kind, and every kind has its own settings (db.types[kind]): restyle on / off, font, title size, text size and the
-- separator under the title, plus the few extras that only make sense for that kind.
--
-- A tooltip is sorted into its kind by what the game says it is about (Enum.TooltipDataType, looked up by NAME so a
-- client that lacks one of them just never meets it). Whatever is not listed, and the tooltips the game builds from
-- plain text (a button's hint, a menu ...), are the kind "other": nothing is ever left without settings.
local _, DT = ...
local Types = {}
DT.Types = Types

local issecret = issecretvalue or function() return false end

-- `separator`: the kind can have a rule under its title. Only kinds made of plain text lines qualify: laying the
-- lines out again (that is how the rule gets in) would lose a vendor price or a socket from an item.
Types.LIST = {
    { id = "spell", short = "Spells", name = "Spells and abilities", separator = true,
      about = "Spell book, action bars, pet bar, trainers, talents and links in chat.",
      data = { "Spell", "PetAction", "Macro", "Flyout", "RecipeRankInfo", "Totem", "EnhancedConduit" } },
    { id = "item", short = "Items", name = "Items and gear", separator = false,
      about = "Bags, equipment, vendors, loot, links and the comparison with what you wear.",
      data = { "Item", "EquipmentSet", "CorruptedItem", "AzeriteEssence" },
      extra = { shortenStats = true, shortenColors = "addon" } },       -- shortenColors: "addon" | "game"
    { id = "player", short = "Players", name = "Players", separator = true,
      about = "Other players and yourself, in the world and in unit frames.",
      data = { } },
    { id = "npc", short = "NPCs", name = "NPCs and creatures", separator = true,
      about = "Friendly and hostile creatures, pets, totems and corpses.",
      data = { "Corpse" } },
    { id = "aura", short = "Buffs", name = "Buffs and debuffs", separator = true,
      about = "The effects on you and on other units.",
      data = { "UnitAura" } },
    { id = "object", short = "World objects", name = "World objects", separator = true,
      about = "Ore, herbs, chests, signs, mailboxes and anything else you can click in the world.",
      data = { "Object" },
      extra = { atCursor = true } },
    { id = "currency", short = "Currencies", name = "Currencies", separator = false,
      about = "Currency and token tooltips.",
      data = { "Currency", "CurrencyToken" } },
    { id = "quest", short = "Quests", name = "Quests and achievements", separator = false,
      about = "Quest objectives, party progress and achievements.",
      data = { "Quest", "QuestPartyProgress", "Achievement" } },
    { id = "collection", short = "Collections", name = "Mounts, pets and toys", separator = false,
      about = "Mounts, companions, battle pets and toys.",
      data = { "Mount", "Toy", "BattlePet", "CompanionPet", "Pet" } },
    { id = "other", short = "Other", name = "Everything else", separator = false,
      about = "Every other tooltip: buttons, menus, the minimap, instance locks and the ones other addons make.",
      data = { "InstanceLock", "Minimap", "PvPBrawl", "LFGSpell" } },
}

Types.ORDER, Types.BY_ID, Types.NAME_KIND = {}, {}, {}
for _, k in ipairs(Types.LIST) do
    Types.ORDER[#Types.ORDER + 1] = k.id
    Types.BY_ID[k.id] = k
    for _, name in ipairs(k.data) do Types.NAME_KIND[name] = k.id end
end
Types.NAME_KIND.Unit = "unit"           -- a unit is a player or an NPC: see Types.KindOfData

--- The default settings of one kind. Everything is "as the game does it" except the things the addon has always
-- done: the rule under the name of spells, players and NPCs.
function Types.DefaultsFor(id)
    local k = Types.BY_ID[id]
    local t = { enabled = true, font = "default", titleSize = 0, textSize = 0, separatorSize = 100,
                separator = (id == "spell" or id == "player" or id == "npc") and "line" or "none" }
    for key, v in pairs(k and k.extra or {}) do t[key] = v end
    return t
end

--- What a disabled kind is treated as when the addon still has to add a line to it (the breakdown of a spell).
function Types.Neutral()
    return { enabled = false, font = "default", titleSize = 0, textSize = 0, separator = "line", separatorSize = 100 }
end

for _, id in ipairs(Types.ORDER) do
    DT.defaults.types = DT.defaults.types or {}
    DT.defaults.types[id] = Types.DefaultsFor(id)
end

--- The saved settings of a kind (nil before the saved variables exist).
function Types.Cfg(id)
    local db = DT.db
    return db and db.types and db.types[id]
end

--- The settings of a kind when it is switched on, nil when the player turned it off.
function Types.Active(id)
    local c = Types.Cfg(id)
    if c and c.enabled then return c end
end

local byValue
local function buildValues()
    byValue = {}
    local T = _G.Enum and _G.Enum.TooltipDataType
    if type(T) ~= "table" then return end
    for name, kind in pairs(Types.NAME_KIND) do
        if T[name] ~= nil then byValue[T[name]] = kind end
    end
end

local function isPlayerGUID(guid)
    return type(guid) == "string" and not issecret(guid) and guid:find("^Player") ~= nil
end
Types.isPlayerGUID = isPlayerGUID

--- The kind a piece of tooltip data belongs to. `unitIsPlayer` (optional) settles a unit the GUID cannot.
function Types.KindOfData(data, unitIsPlayer)
    if not byValue then buildValues() end
    local kind = type(data) == "table" and not issecret(data.type) and byValue[data.type] or "other"
    if kind == "unit" then
        if isPlayerGUID(data.guid) then return "player" end
        if unitIsPlayer ~= nil then return unitIsPlayer and "player" or "npc" end
        return "npc"
    end
    return kind
end

-- The tooltip frames the addon looks after when the game shows them (they all share the GameTooltip layout:
-- <name>TextLeft1, <name>TextRight1 ...). A tooltip made by something else that goes through the game's
-- TooltipDataProcessor is looked after too, whatever its name, as long as it has those lines.
Types.FRAMES = { "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2", "ItemRefShoppingTooltip1",
                 "ItemRefShoppingTooltip2", "EmbeddedItemTooltip", "NamePlateTooltip", "FriendsTooltip",
                 "WorldMapTooltip", "ReputationParagonTooltip", "SmallTextTooltip" }

--- Does this tooltip have the lines we style (named font strings)?
function Types.Supports(tt)
    if type(tt) ~= "table" or type(tt.NumLines) ~= "function" or type(tt.GetName) ~= "function" then return false end
    local ok, name = pcall(tt.GetName, tt)
    return ok and type(name) == "string" and _G[name .. "TextLeft1"] ~= nil
end
