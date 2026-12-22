-- English is the source language: the key IS the English text, so only keys that need
-- different wording would be listed here. Other locales override entries in esES.lua etc.
local _, DT = ...

-- Prefer the running client's own UI strings. Locale files provide the addon's phrases and
-- a fallback for client globals missing from a particular build.
DT.blizzardText = {
    ["Weapon Damage"] = "DAMAGE_TOOLTIP",
    ["Total"] = "TOTAL",
    ["Combo points"] = "COMBO_POINTS_POWER",
    ["DPS"] = "STAT_DPS_SHORT",
    ["HPS"] = "DAMAGE_METER_TYPE_HPS",
    ["Crit"] = "CRIT_ABBR",
    ["Attack"] = "COVENANT_MISSIONS_ATTACK",
    ["weapon"] = "ENCHSLOT_WEAPON",
    ["speed"] = "SPEED",
    ["Talents"] = "TALENTS",
    ["Shift"] = "SHIFT_KEY_TEXT",
    ["Ctrl"] = "CTRL_KEY_TEXT",
    ["Alt"] = "ALT_KEY_TEXT",
    ["Never"] = "NEVER",
    ["Classic"] = "LAYOUT_STYLE_CLASSIC",
    ["Default"] = "DEFAULT",
    ["Example"] = "QUEST_TEXT_PREVIEW_TITLE",
    ["General"] = "GENERAL_LABEL",
    ["None"] = "NONE",
    ["Tooltips"] = "HUD_EDIT_MODE_SETTING_ENCOUNTER_EVENTS_TOOLTIPS",
    ["Spells"] = "SPELLS",
    ["Items"] = "ITEMS",
    ["Players"] = "TUTORIAL_TITLE19",
    ["NPCs"] = "HOUSING_BULLETINBOARD_NPCS",
    ["Buffs"] = "COOLDOWN_VIEWER_SETTINGS_TAB_BUFFS",
    ["Quests"] = "QUESTS_LABEL",
    ["Collections"] = "AUCTION_HOUSE_FILTER_CATEGORY_COLLECTIONS",
    ["Other"] = "OTHER",
    ["Spells and abilities"] = "TUTORIAL_TITLE6",
    ["Buffs and debuffs"] = "BUFFOPTIONS_LABEL",
    ["Text"] = "LOCALE_TEXT_LABEL",
    ["Text size"] = "HUD_EDIT_MODE_SETTING_OBJECTIVE_TRACKER_TEXT_SIZE",
    ["Style"] = "UNIT_NAMEPLATES_STYLE",
    ["Size"] = "HUD_EDIT_MODE_SETTING_BAGS_SIZE",
    ["Description"] = "QUEST_DESCRIPTION",
    ["Stats"] = "PET_BATTLE_STATS_LABEL",
    ["Ocean"] = "HOUSING_EXTERIOR_CUSTOMIZATION_COLOR_BLUE",
    ["Forest"] = "HOUSING_EXTERIOR_CUSTOMIZATION_COLOR_GREEN",
    ["Physical"] = "SPELL_SCHOOL0_CAP",
    ["Holy"] = "SPELL_SCHOOL1_CAP",
    ["Fire"] = "SPELL_SCHOOL2_CAP",
    ["Nature"] = "SPELL_SCHOOL3_CAP",
    ["Frost"] = "SPELL_SCHOOL4_CAP",
    ["Shadow"] = "SPELL_SCHOOL5_CAP",
    ["Arcane"] = "SPELL_SCHOOL6_CAP",
    ["Binds when picked up"] = "ITEM_BIND_ON_PICKUP",
    ["Player Name"] = "CALENDAR_PLAYER_NAME",
    ["PvP"] = "PVP_ENABLED",
    ["Magic"] = "CAA_SAMPLE_DISPELTTYPE",
    ["Mining"] = "CHARACTER_PROFESSION_MINING",
    ["Collected"] = "COLLECTED",
    ["enabled"] = "VIDEO_OPTIONS_ENABLED",
    ["Enabled"] = "VIDEO_OPTIONS_ENABLED",
    ["disabled"] = "ADDON_DISABLED",
}
DT.localeText = {}
local locale = GetLocale and GetLocale() or "enUS"
DT.L = setmetatable({}, { __index = function(_, key)
    local tag = DT.blizzardText[key]
    if tag and locale ~= "enUS" and locale ~= "enGB" then          -- English keeps the addon's own capitals ("Shift")
        local text = _G[tag]
        if type(text) == "string" and text ~= "" then return text end
    end
    return DT.localeText[key] or key
end })

--- Does the UTF-8 text start with a capital letter (or with the mark that opens a sentence)? ASCII, Latin-1 (É),
-- Œ and Cyrillic (А-Я, Ё). A lower-case accented or Cyrillic letter is no start: "30 ед. урона" is one sentence.
function DT.StartsUpper(text)
    local a, b = text:byte(1, 2)
    if not a then return false end
    if a >= 65 and a <= 90 then return true end
    if not b then return false end
    if a == 195 then return b >= 128 and b <= 158 and b ~= 151 end            -- À-Þ, not the multiplication sign
    if a == 197 then return b == 146 end                                      -- Œ
    if a == 208 then return b == 129 or (b >= 144 and b <= 175) end           -- Ё, А-Я
    if a == 194 then return b == 161 or b == 191 or b == 171 end              -- ¡ ¿ «
    return a == 226                                                           -- opening quotes and dashes
end

-- The words of a damage amount in a spell description (see Pretty.lua), lower case. Every wording was taken from
-- the descriptions of the Forever data (build 1.60.1.71139).
--   before  - school names written before "damage"; after - written after it (other languages)
--   fillers - words that may stand between the number and the rest; linking - between "damage" and an `after` word
--   more, weapon - the fillers that make a percentage a modifier ("10% more damage"), unless it is of weapon damage
--   ranges  - what joins the two numbers of a range (true, or the words that must precede the first one)
--   weaponPlus - what precedes the flat part of a weapon attack
--   again - what follows a further amount of the school named just before
DT.damageText = {
    damage = "damage",
    before = { physical = 1, bleed = 1, holy = 2, fire = 4, frostfire = 20, nature = 8, frost = 16, shadow = 32,
               arcane = 64 },
    after = {},
    fillers = { additional = true, extra = true, more = true, bonus = true, as = true, points = true, of = true,
                weapon = true, melee = true, normal = true },
    more = { additional = true, extra = true, more = true, bonus = true },
    weapon = { weapon = true },
    linking = {},
    abbreviations = {},
    ranges = { [" to "] = true, ["-"] = true, [" - "] = true },
    weaponPlus = { "weapon damage plus ", "weapon damage plus an additional ", "normal damage plus ", "% damage plus " },
    again = {},                                                        -- enUS names the school again
}

-- How consumables word an effect in their "Use:" line. The game writes these in each spell's own text, so it has
-- no string for them (the equip lines do: see ItemStats.lua). Every row is a wording found on real items in the
-- Forever data (build 1.60.1.71037), with %d where the amount goes and the stat it gives. Case is ignored, and
-- what follows the sentence ("for 1 hr") is kept. Effects on someone else ("the target's ...") are left out on
-- purpose: shortening them would lose who gets the bonus.
DT.itemWordings = {
    { "Increases attack power by %d", "ATTACK_POWER" },                       -- 12 items
    { "Increases armor by %d", "ARMOR" },                                     -- 10
    { "Increases spell damage by %d", "SPELL_DAMAGE" },                       -- 6
    { "Increases spell damage by up to %d", "SPELL_DAMAGE" },                 -- 4
    { "Increases damage done from spells by up to %d", "SPELL_DAMAGE" },      -- 2
    { "Increases spell healing by %d", "SPELL_HEALING" },                     -- 6
    { "Increases healing done by magical spells by up to %d", "SPELL_HEALING" }, -- 2
    { "Increases defense by %d", "DEFENSE" },                                 -- 2
}
for _, stat in ipairs({ { "Strength", "STRENGTH" }, { "Agility", "AGILITY" }, { "Stamina", "STAMINA" },
                        { "Intellect", "INTELLECT" }, { "Spirit", "SPIRIT" } }) do
    table.insert(DT.itemWordings, { "Increases " .. stat[1] .. " by %d", stat[2] })
    table.insert(DT.itemWordings, { "Increases your " .. stat[1] .. " by %d", stat[2] })
end

-- Item texts about creature types that the client has no format string for (see ItemStats.lua), as enUS words them
-- in the Forever data (build 1.60.1.71139). The names shown are the client's own (ITEM_MOD_*_SHORT). A text whose short
-- line would need a name or a condition worded by the addon is not listed: it stays as the game writes it.
DT.creatureWordings = {
    { "+%d Attack Power against Undead.", { "ATTACK_POWER_VS_UNDEAD" } },
    { "Increases spell damage and healing by up to %d. Grants an additional %d spell damage against Demons.",
      { "SPELL_POWER", "SPELL_DAMAGE_VS_DEMON" } },
}
local function wording(sentence, stat)
    table.insert(DT.creatureWordings, { sentence, { stat } })
end
for _, c in ipairs({ { "Elementals", "ELEMENTAL" }, { "Demons", "DEMON" }, { "Undead", "UNDEAD" } }) do
    wording("Increases damage done by your spells and effects by up to %d when fighting " .. c[1] .. ".",
        "SPELL_DAMAGE_VS_" .. c[2])
end

