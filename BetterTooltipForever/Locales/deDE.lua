-- Localized addon labels and patterns for the client's tooltip text.
local _, DT = ...
if (GetLocale and GetLocale() or "enUS") ~= "deDE" then return end
local L = DT.localeText

L["Base Damage"] = "Grundschaden"
L["Base Healing"] = "Grundheilung"
L["Base Absorb"] = "Grundabsorption"
L["Base Damage per Tick"] = "Grundschaden pro Tick"
L["Base Damage per Hit"] = "Grundschaden pro Treffer"
L["Base Healing per Tick"] = "Grundheilung pro Tick"
L["Weapon Damage"] = "Waffenschaden"
L["of Spell Damage"] = "des Zauberschadens"
L["of Spell Healing"] = "der Zauberheilung"
L["of Attack Power"] = "der Angriffskraft"
L["of Ranged Attack Power"] = "der Distanzangriffskraft"
L["Coefficient unknown"] = "Koeffizient unbekannt"
L["community estimate"] = "Schätzung der Community"
L["Damage cap"] = "Schadensobergrenze"
L["%d%% of the damage stored per combo point"] = "%d%% des gespeicherten Schadens pro Combopunkt"
L["per existing stack"] = "pro vorhandenem Stapel"
L["does not scale"] = "skaliert nicht"
L["Per 10 Spell Damage"] = "Pro 10 Zauberschaden"
L["Per 10 Spell Healing"] = "Pro 10 Zauberheilung"
L["+%s damage"] = "+%s Schaden"
L["+%s healing"] = "+%s Heilung"
L["+%s per tick (+%s in total)"] = "+%s pro Tick (+%s insgesamt)"
L["Total"] = "Gesamt"
L["Per jump"] = "Pro Sprung"
L["Total over %s sec"] = "Gesamt über %s Sek."
L["avg"] = "Ø"
L["Combo points"] = "Combopunkte"
L["per combo point"] = "pro Combopunkt"
L["%d targets"] = "%d Ziele"
L["Per Tick"] = "Pro Tick"
L["every %s sec"] = "alle %s Sek."
L["%d ticks"] = "%d Ticks"
L["%d hits"] = "%d Treffer"
L["per hit"] = "pro Treffer"
L["DPS"] = "DPS"
L["HPS"] = "HPS"
L["over %s sec cast"] = "über %s Sek. Zauberzeit"
L["over %s sec duration"] = "über %s Sek. Dauer"
L["over %s sec cooldown"] = "über %s Sek. Abklingzeit"
L["over %s sec channel"] = "über %s Sek. Kanalisierung"
L["per %s sec swing"] = "pro Schlag (%s Sek.)"
L["Crit"] = "Krit."
L["for"] = "für"
L["Efficiency"] = "Effizienz"
L["damage per mana"] = "Schaden pro Mana"
L["healing per mana"] = "Heilung pro Mana"
L["damage per energy"] = "Schaden pro Energie"
L["Attack"] = "Angriff"
L["weapon"] = "Waffe"
L["speed"] = "Tempo"
L["Extra over a normal swing"] = "Zusatz zu einem normalen Schlag"
L["Talents"] = "Talente"
L["Hold %s for details"] = "%s für Details gedrückt halten"
L["Shift"] = "Umschalt"
L["Ctrl"] = "Strg"
L["Alt"] = "Alt"
L["Never"] = "Nie"
L["Classic"] = "Klassisch"
L["Pastel"] = "Pastell"
L["Monochrome"] = "Einfarbig"
L["High contrast"] = "Hoher Kontrast"
L["Default"] = "Standard"
L["Better Tooltip Forever"] = "Better Tooltip Forever"
L["Text theme"] = "Textdesign"
L["Font"] = "Schriftart"
L["Name talents that raise a value"] = "Talente nennen, die einen Wert erhöhen"
L["Example"] = "Beispiel"
L["General"] = "Allgemein"
L["data from build"] = "Daten aus Build"
L["Show details while holding"] = "Details anzeigen, solange gedrückt ist"
L["Always show details (no key needed)"] = "Details immer anzeigen (ohne Taste)"
L["Separate details box"] = "Separates Detailfenster"
L["A box beside the tooltip for the details. Auto: only when another tooltip addon hides them."] = "Ein Fenster neben dem Tooltip für die Details. Autom.: nur wenn ein anderes Tooltip-Addon sie verdeckt."
L["Auto"] = "Autom."                                       -- the client's SELF_CAST_AUTO
L["Always"] = "Immer"                                   -- the client's ALWAYS
L["Show the \"Hold key for details\" hint"] = "Hinweis „Taste für Details gedrückt halten“ anzeigen"
L["Show a \"+\" icon when details are available"] = "Ein „+“ anzeigen, wenn Details verfügbar sind"
L["Show the game's own tooltip while holding"] = "Original-Tooltip anzeigen, solange gedrückt ist"
L["Show the spell ID"] = "Zauber-ID anzeigen"
L["Show the spell school"] = "Zauberschule anzeigen"
L["Spell ID"] = "Zauber-ID"
L["Reset to defaults"] = "Auf Standard zurücksetzen"
L["Title size"] = "Titelgröße"
L["Line"] = "Linie"
L["Thick line"] = "Dicke Linie"
L["Double line"] = "Doppellinie"
L["Fading line"] = "Verblassende Linie"
L["Gold line"] = "Goldene Linie"
L["Space"] = "Abstand"
L["None"] = "Keine"
L["One sentence per line"] = "Ein Satz pro Zeile"
L["Tooltips"] = "Tooltips"
L["Spells"] = "Zauber"
L["Items"] = "Gegenstände"
L["Players"] = "Spieler"
L["NPCs"] = "NSCs"
L["Buffs"] = "Stärkungen"
L["World objects"] = "Weltobjekte"
L["Currencies"] = "Währungen"
L["Quests"] = "Quests"
L["Collections"] = "Sammlungen"
L["Other"] = "Sonstiges"
L["Spell details"] = "Zauberdetails"
L["Spells and abilities"] = "Zauber und Fähigkeiten"
L["Items and gear"] = "Gegenstände und Ausrüstung"
L["NPCs and creatures"] = "NSCs und Kreaturen"
L["Buffs and debuffs"] = "Stärkungs- und Schwächungszauber"
L["Quests and achievements"] = "Quests und Erfolge"
L["Mounts, pets and toys"] = "Reittiere, Haustiere und Spielzeuge"
L["Everything else"] = "Alles andere"
L["Spell book, action bars, pet bar, trainers, talents and links in chat."] = "Zauberbuch, Aktionsleisten, Begleiterleiste, Lehrer, Talente und Links im Chat."
L["Bags, equipment, vendors, loot, links and the comparison with what you wear."] = "Taschen, Ausrüstung, Händler, Beute, Links und der Vergleich mit dem Angelegten."
L["Other players and yourself, in the world and in unit frames."] = "Andere Spieler und Ihr selbst, in der Welt und in den Einheitenfenstern."
L["Friendly and hostile creatures, pets, totems and corpses."] = "Freundliche und feindliche Kreaturen, Begleiter, Totems und Leichen."
L["The effects on you and on other units."] = "Die Effekte auf Euch und anderen Einheiten."
L["Ore, herbs, chests, signs, mailboxes and anything else you can click in the world."] = "Erze, Kräuter, Truhen, Schilder, Briefkästen und alles andere, was man in der Welt anklicken kann."
L["Currency and token tooltips."] = "Tooltips von Währungen und Marken."
L["Quest objectives, party progress and achievements."] = "Questziele, Gruppenfortschritt und Erfolge."
L["Mounts, companions, battle pets and toys."] = "Reittiere, Gefährten, Kampfhaustiere und Spielzeuge."
L["Every other tooltip: buttons, menus, the minimap, instance locks and the ones other addons make."] = "Alle übrigen Tooltips: Schaltflächen, Menüs, die Minikarte, Instanzsperren und die anderer Addons."
L["Restyle these tooltips"] = "Diese Tooltips umgestalten"
L["Text"] = "Text"
L["Text size"] = "Textgröße"
L["Separator under the title"] = "Trennlinie unter dem Titel"
L["Style"] = "Stil"
L["Size"] = "Größe"
L["Description"] = "Beschreibung"
L["Stats"] = "Werte"
L["Position"] = "Position"
L["Reset these options"] = "Diese Optionen zurücksetzen"
L["Use this look everywhere"] = "Diesen Stil überall verwenden"
L["Reset everything to defaults"] = "Alles auf Standard zurücksetzen"
L["Enable Better Tooltip Forever"] = "Better Tooltip Forever aktivieren"
L["Colour theme"] = "Farbdesign"
L["Modules"] = "Module"
L["Open options"] = "Optionen öffnen"
L["Item stat summary"] = "Kurzfassung der Gegenstandswerte"
L["Spell scaling breakdown"] = "Zauberskalierung im Detail"
L["The numbers added under spells and abilities: coefficients, totals, DPS, crit and more."] = "Die Zahlen unter Zaubern und Fähigkeiten: Koeffizienten, Summen, DPS, Krit. und mehr."
L["The spell scaling module is off."] = "Das Modul zur Zauberskalierung ist aus."
L["Item stat scaling"] = "Skalierung der Gegenstandswerte"
L["Item details"] = "Gegenstandsdetails"
L["What an item's stats are worth to your class: attack power, critical strike, health, mana and more."] = "Was die Werte eines Gegenstands für Eure Klasse wert sind: Angriffskraft, kritischer Trefferwert, Gesundheit, Mana und mehr."
L["Shown under an item while the detail key chosen in Spell details is held."] = "Wird unter dem Gegenstand angezeigt, solange die in den Zauberdetails gewählte Detailtaste gehalten wird."
L["Count talents, racial traits and buffs"] = "Talente, Volksfähigkeiten und Stärkungseffekte einrechnen"
L["Show every form the druid knows"] = "Alle bekannten Druidengestalten anzeigen"
L["The item scaling module is off."] = "Das Modul zur Skalierung der Gegenstandswerte ist aus."
L["Behaviour"] = "Verhalten"
L["Hide the tooltip at the mouse at once (no fade out)"] = "Tooltip an der Maus sofort ausblenden (ohne Verblassen)"
L["Show next to the mouse cursor"] = "Neben dem Mauszeiger anzeigen"
L["Shorten item stat lines"] = "Wertezeilen von Gegenständen kürzen"
L["Long bonus sentences become short stat lines, like +30 Shadow Damage."] = "Lange Bonussätze werden zu kurzen Wertezeilen wie +30 Schattenschaden."
L["Colour of shortened lines"] = "Farbe der gekürzten Zeilen"
L["Addon colours"] = "Farben des Addons"
L["Game's original colour (green)"] = "Originalfarbe des Spiels (Grün)"
L["Details of your own buffs use the spell detail settings."] = "Details Eurer eigenen Stärkungszauber nutzen die Einstellungen der Zauberdetails."
L["The numbers behind a spell: total, DPS, coefficient, crit and more, from the game's own data."] = "Die Zahlen hinter einem Zauber: Summe, DPS, Koeffizient, Krit. und mehr, aus den Daten des Spiels."
L["Every kind of tooltip in the game has its own page on the left: spells, items, players, creatures and more."] = "Jede Tooltip-Art des Spiels hat links eine eigene Seite: Zauber, Gegenstände, Spieler, Kreaturen und mehr."
L["When to show them"] = "Wann sie angezeigt werden"
L["What to show"] = "Was angezeigt wird"
L["School colours"] = "Schulfarben"
L["Ocean"] = "Ozean"
L["Forest"] = "Wald"
L["Ember"] = "Glut"
L["Royal"] = "Königlich"
L["Sunset"] = "Sonnenuntergang"
L["Frost"] = "Frost"
L["Sepia"] = "Sepia"
L["Neon"] = "Neon"
L["Colour-blind friendly"] = "Farbenblindfreundlich"
L["Sample Sword"] = "Beispielschwert"
L["Binds when picked up"] = "Wird beim Aufheben gebunden"
L["One-Hand Sword"] = "Einhandschwert"
L["+8 Stamina"] = "+8 Ausdauer"
L["+12 Spell Damage"] = "+12 Zauberschaden"
L["Requires level 40"] = "Benötigt Stufe 40"
L["Player Name"] = "Spielername"
L["<Guild Name>"] = "<Gildenname>"
L["Level 40 Human Mage"] = "Mensch, Magier der Stufe 40"
L["PvP"] = "PvP"
L["Creature Name"] = "Kreaturenname"
L["<Trainer>"] = "<Lehrer>"
L["Level 40 (Elite)"] = "Stufe 40 (Elite)"
L["Buff Name"] = "Name der Stärkung"
L["Magic"] = "Magie"
L["Increases your Stamina by 30."] = "Erhöht Eure Ausdauer um 30."
L["5 min remaining"] = "Noch 5 Min."
L["Copper Vein"] = "Kupfervorkommen"
L["Mining"] = "Bergbau"
L["Requires Mining (1)"] = "Benötigt Bergbau (1)"
L["Sample Currency"] = "Beispielwährung"
L["Earned by completing sample activities."] = "Wird durch Beispielaktivitäten verdient."
L["Total: 1,200"] = "Gesamt: 1.200"
L["Sample Quest"] = "Beispielquest"
L["Slay 10 wolves."] = "Tötet 10 Wölfe."
L["Wolves slain: 4/10"] = "Wölfe getötet: 4/10"
L["Sample Mount"] = "Beispielreittier"
L["Summons and dismisses a rideable mount."] = "Ruft ein Reittier herbei und entlässt es."
L["Collected"] = "Gesammelt"
L["Button tooltip"] = "Tooltip einer Schaltfläche"
L["A short description of what it does."] = "Eine kurze Beschreibung der Funktion."
L["Better Tooltip Forever: %s"] = "Better Tooltip Forever: %s"
L["enabled"] = "aktiviert"
L["disabled"] = "deaktiviert"
L["Unknown spell: %s"] = "Unbekannter Zauber: %s"
L["No data for spell %d"] = "Keine Daten zu Zauber %d"
L["Commands: /btf (options), /btf <page>, /btf on|off, /btf role <role>, /btf pretty on|off, /btf reset, /btf lookup <id|name>, /btf verify <id>, /btf stats"] = "Befehle: /btf (Optionen), /btf <Seite>, /btf on|off, /btf role <Rolle>, /btf pretty on|off, /btf reset, /btf lookup <ID|Name>, /btf verify <ID>, /btf stats"

-- Diagnostic messages and role names
L["unavailable"] = "nicht verfügbar"
L["Better Tooltip Forever %s, spell data from game build %s"] = "Better Tooltip Forever %s, Zauberdaten aus Build %s"
L["class %s  level %d  role %s"] = "Klasse %s  Stufe %d  Rolle %s"
L["healing %s  melee AP %s  ranged AP %s  physical mult %.2f"] = "Heilung %s  Nahkampfangriffskraft %s  Distanzangriffskraft %s  physischer Multiplikator %.2f"
L["school %d: spell power %s  crit %s"] = "Schule %d: Zaubermacht %s  kritische Trefferchance %s"
L["talent modifiers: %d   damage/healing multipliers: %d"] = "Talentmodifikatoren: %d   Schadens- und Heilungsmultiplikatoren: %d"
L["Game description: %s"] = "Beschreibung im Spiel: %s"
L["TooltipDataProcessor is not available on this client: spell details are disabled."] = "TooltipDataProcessor ist in diesem Client nicht verfügbar. Zauberdetails sind deaktiviert."
L["auto"] = "automatisch"
L["caster"] = "Zauberwirker"
L["healer"] = "Heiler"
L["tank"] = "Tank"
L["melee"] = "Nahkampf"
L["ranged"] = "Fernkampf"
L["all"] = "alle"

-- The words of a damage amount in a spell description (see Locales/enUS.lua), as deDE writes them. German joins the
-- school and "Schaden" in one word (`compounds`): "30 Punkt(e) Feuerschaden"; Physical damage is "30 körperlichen Schaden".
DT.damageText = {
    damage = "schaden",
    damageForms = { schadenspunkte = true, ["schadenspunkt(e)"] = true, waffenschaden = true, nahkampfwaffenschaden = true },
    compounds = { heiligschaden = 2, feuerschaden = 4, naturschaden = 8, frostschaden = 16, schattenschaden = 32,
                  arkanschaden = 64, frostfeuerschaden = 20, blutungsschaden = 1 },
    before = { ["körperlichen"] = 1, ["körperlicher"] = 1, ["körperliche"] = 1 },
    after = {},
    fillers = { ["punkt(e)"] = true, ["punkt(en)"] = true, punkt = true, punkte = true, punkten = true,
                ["zusätzlichen"] = true, ["zusätzliche"] = true, ["zusätzlicher"] = true, ["zusätzliches"] = true,
                ["zusätzlich"] = true, weitere = true, weiteren = true, als = true, mehr = true },
    more = { ["zusätzlichen"] = true, ["zusätzliche"] = true, ["zusätzlicher"] = true, ["zusätzliches"] = true,
             ["zusätzlich"] = true, weitere = true, weiteren = true, mehr = true },
    weapon = {},
    linking = {},
    abbreviations = {},
    ranges = { [" bis "] = true, ["-"] = true, [" - "] = true },
    weaponPlus = { "waffenschaden plus ", "waffenschaden und ", "waffenschaden sowie ", "waffenschaden zuzüglich ",
                   "normalen schaden plus ", "% schaden plus ", "waffenschadens plus " },
    weaponShare = { " normalen schaden" },
    percentAfter = { "zusätzlich " },
    percentKept = { waffenschaden = true, nahkampfwaffenschaden = true },
    again = {},
}

-- How a duration written in the middle of a sentence looks ("Erhöht die Angriffskraft 1 Std. lang um 30."):
-- ItemStats.lua takes it out, matches the rest and writes it after the short line. Matched in lower case.
DT.itemDuration = " %d+[%.,]?%d* [^%d%s]+ lang"

-- How consumables word an effect in their "Use:" line (see Locales/enUS.lua), as deDE words them in the Forever data
-- (build 1.60.1.71139), without the duration (DT.itemDuration). Each is read with and without its final period.
DT.itemWordings = {}
local function use(sentence, stat)
    table.insert(DT.itemWordings, { sentence .. ".", stat })
    table.insert(DT.itemWordings, { sentence, stat })
end
use("Erhöht die Angriffskraft um %d", "ATTACK_POWER")
use("Erhöht die Rüstung um %d", "ARMOR")
use("Erhöht den Zauberschaden um bis zu %d", "SPELL_DAMAGE")
use("Erhöht den Zauberschaden um %d", "SPELL_DAMAGE")
use("Erhöht die Schadenswirkung von Zaubern um %d", "SPELL_DAMAGE")
use("Erhöht Zauberschaden um bis zu %d", "SPELL_DAMAGE")
use("Erhöht den durch Zauber verursachten Schaden um bis zu %d", "SPELL_DAMAGE")
use("Erhöht die Zauberheilung um %d", "SPELL_HEALING")
use("Erhöht die durch Zauber verursachte Heilung um bis zu %d", "SPELL_HEALING")
use("Erhöht durch Zauber verursachte Heilung um bis zu %d", "SPELL_HEALING")
use("Verbessert die Verteidigung um %d", "DEFENSE")
use("Erhöht Verteidigung um %d", "DEFENSE")
for _, stat in ipairs({ { "Stärke", "STRENGTH" }, { "Beweglichkeit", "AGILITY" }, { "Ausdauer", "STAMINA" },
                        { "Intelligenz", "INTELLECT" }, { "Willenskraft", "SPIRIT" } }) do
    use("Erhöht die " .. stat[1] .. " um %d", stat[2])
    use("Erhöht Eure " .. stat[1] .. " um %d", stat[2])
    use("Erhöht " .. stat[1] .. " um %d", stat[2])
    use("Erhöht bei Verzehr die " .. stat[1] .. " um %d", stat[2])
    use("Erhöht nach Verzehr " .. stat[1] .. " um %d", stat[2])
end

-- spells and effects, shields and critical strikes, as flasks and potions word them
use("Erhöht die durch Zauber und magische Effekte hervorgerufene Heilung um bis zu %d Gesundheit", "SPELL_HEALING")
use("Erhöht die durch Zauber und Effekte verursachte Heilung um bis zu %d", "SPELL_HEALING")
use("Erhöht den durch Zauber und magische Effekte verursachten Schaden und hervorgerufene Heilung um bis zu %d", "SPELL_POWER")
use("Erhöht den durch Zauber und magische Effekte verursachten Schaden und die hervorgerufene Heilung um bis zu %d", "SPELL_POWER")
use("Erhöht durch magische Zauber und magische Effekte zugefügten Schaden und Heilung um bis zu %d Punkt(e)", "SPELL_POWER")
use("Erhöht durch Zauber und magische Effekte zugefügten Schaden und Heilung um bis zu %d", "SPELL_POWER")
use("Erhöht die Schadenswirkung von Zaubern und magischen Effekten um bis zu %d", "SPELL_DAMAGE")

-- The only clauses a "Use:" line may carry after a known sentence (see ItemStats.lua), lower case.
local UNIT = "%d+[%.,]?%d* [^%d%s%.,;:]+"
DT.durationTails = { "effekt hält " .. UNIT .. " lang an", "hält " .. UNIT .. " lang an", "hält " .. UNIT }

-- Item texts about creature types that the client has no format string for (see ItemStats.lua), as deDE words them
-- in the Forever data (build 1.60.1.71139). The names shown are the client's own (ITEM_MOD_*_SHORT). A text whose short
-- line would need a name or a condition worded by the addon is not listed: it stays as the game writes it.
DT.creatureWordings = {
    { "+%d Angriffskraft gegen Untote.", { "ATTACK_POWER_VS_UNDEAD" } },
    { "Zauberschaden und Heilung um bis zu %d erhöht. Gewährt zusätzlich %d Zauberschaden gegen Dämonen.",
      { "SPELL_POWER", "SPELL_DAMAGE_VS_DEMON" } },
}
local function wording(sentence, stat)
    table.insert(DT.creatureWordings, { sentence, { stat } })
end
-- attack power and spell damage consumables against one creature type
wording("Erhöht die Angriffskraft gegen Dämonen um %d.",
    "ATTACK_POWER_VS_DEMON")
wording("Erhöht die Angriffskraft gegen Wildtiere um %d.",
    "ATTACK_POWER_VS_BEAST")
wording("Erhöht den Zauberschaden gegen Elementare um %d.",
    "SPELL_DAMAGE_VS_ELEMENTAL")
-- set bonuses "when fighting"
for _, c in ipairs({ { "Elementare", "ELEMENTAL" }, { "Dämonen", "DEMON" }, { "Untote", "UNDEAD" } }) do
    wording("Erhöht den von Zaubern und Effekten verursachten Schaden um bis zu %d, wenn Ihr gegen " .. c[1] .. " kämpft.",
        "SPELL_DAMAGE_VS_" .. c[2])
end
