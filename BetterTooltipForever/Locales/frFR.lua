-- Localized addon labels and patterns for the client's tooltip text.
local _, DT = ...
if (GetLocale and GetLocale() or "enUS") ~= "frFR" then return end
local L = DT.localeText

L["Base Damage"] = "Dégâts de base"
L["Base Healing"] = "Soins de base"
L["Base Absorb"] = "Absorption de base"
L["Base Damage per Tick"] = "Dégâts de base par tic"
L["Base Damage per Hit"] = "Dégâts de base par coup"
L["Base Healing per Tick"] = "Soins de base par tic"
L["Weapon Damage"] = "Dégâts de l’arme"
L["of Spell Damage"] = "des dégâts des sorts"
L["of Spell Healing"] = "des soins des sorts"
L["of Attack Power"] = "de la puissance d’attaque"
L["of Ranged Attack Power"] = "de la puissance d’attaque à distance"
L["Coefficient unknown"] = "Coefficient inconnu"
L["community estimate"] = "estimation de la communauté"
L["Damage cap"] = "Plafond de dégâts"
L["%d%% of the damage stored per combo point"] = "%d%% des dégâts stockés par point de combo"
L["per existing stack"] = "par cumul existant"
L["does not scale"] = "ne progresse pas avec vos caractéristiques"
L["Per 10 Spell Damage"] = "Par tranche de 10 aux dégâts des sorts"
L["Per 10 Spell Healing"] = "Par tranche de 10 aux soins des sorts"
L["+%s damage"] = "+%s aux dégâts"
L["+%s healing"] = "+%s aux soins"
L["+%s per tick (+%s in total)"] = "+%s par tic (+%s au total)"
L["Total"] = "Total"
L["Per jump"] = "Par rebond"
L["Total over %s sec"] = "Total sur %s s"
L["avg"] = "moy."
L["Combo points"] = "Points de combo"
L["per combo point"] = "par point de combo"
L["%d targets"] = "%d cibles"
L["Per Tick"] = "Par tic"
L["every %s sec"] = "toutes les %s s"
L["%d ticks"] = "%d tics"
L["%d hits"] = "%d coups"
L["per hit"] = "par coup"
L["DPS"] = "DPS"
L["HPS"] = "SPS"
L["over %s sec cast"] = "sur %s s d’incantation"
L["over %s sec duration"] = "sur %s s de durée"
L["over %s sec cooldown"] = "sur %s s de recharge"
L["over %s sec channel"] = "sur %s s de canalisation"
L["per %s sec swing"] = "par coup de %s s"
L["Crit"] = "Crit."
L["for"] = "pour"
L["Efficiency"] = "Efficacité"
L["damage per mana"] = "dégâts par point de mana"
L["healing per mana"] = "soins par point de mana"
L["damage per energy"] = "dégâts par point d’énergie"
L["Attack"] = "Attaque"
L["weapon"] = "arme"
L["speed"] = "vitesse"
L["Extra over a normal swing"] = "Bonus par rapport à un coup normal"
L["Talents"] = "Talents"
L["Hold %s for details"] = "Maintenez %s pour les détails"
L["Shift"] = "Maj"
L["Ctrl"] = "Ctrl"
L["Alt"] = "Alt"
L["Never"] = "Jamais"
L["Classic"] = "Classique"
L["Pastel"] = "Pastel"
L["Monochrome"] = "Monochrome"
L["High contrast"] = "Contraste élevé"
L["Default"] = "Par défaut"
L["Better Tooltip Forever"] = "Better Tooltip Forever"
L["Text theme"] = "Thème du texte"
L["Font"] = "Police"
L["Name talents that raise a value"] = "Nommer les talents qui augmentent une valeur"
L["Example"] = "Exemple"
L["General"] = "Général"
L["data from build"] = "données de la build"
L["Show details while holding"] = "Afficher les détails en maintenant"
L["Always show details (no key needed)"] = "Toujours afficher les détails (sans touche)"
L["Separate details box"] = "Cadre séparé pour les détails"
L["A box beside the tooltip for the details. Auto: only when another tooltip addon hides them."] = "Un cadre à côté de l’infobulle pour les détails. Auto : seulement quand un autre addon d’infobulles les masque."
L["Auto"] = "Auto"                                       -- the client's SELF_CAST_AUTO
L["Always"] = "Toujours"                                   -- the client's ALWAYS
L["Show the \"Hold key for details\" hint"] = "Afficher l’indication « Maintenez une touche pour les détails »"
L["Show a \"+\" icon when details are available"] = "Afficher un « + » quand des détails sont disponibles"
L["Show the game's own tooltip while holding"] = "Afficher l’infobulle d’origine en maintenant"
L["Show the spell ID"] = "Afficher l’ID du sort"
L["Show the spell school"] = "Afficher l’école du sort"
L["Spell ID"] = "ID du sort"
L["Reset to defaults"] = "Réinitialiser"
L["Title size"] = "Taille du titre"
L["Line"] = "Ligne"
L["Thick line"] = "Ligne épaisse"
L["Double line"] = "Ligne double"
L["Fading line"] = "Ligne en fondu"
L["Gold line"] = "Ligne dorée"
L["Space"] = "Espace"
L["None"] = "Aucun"
L["One sentence per line"] = "Une phrase par ligne"
L["Tooltips"] = "Infobulles"
L["Spells"] = "Sorts"
L["Items"] = "Objets"
L["Players"] = "Joueurs"
L["NPCs"] = "PNJ"
L["Buffs"] = "Améliorations"
L["World objects"] = "Objets du monde"
L["Currencies"] = "Monnaies"
L["Quests"] = "Quêtes"
L["Collections"] = "Collections"
L["Other"] = "Autres"
L["Spell details"] = "Détails des sorts"
L["Spells and abilities"] = "Sorts et techniques"
L["Items and gear"] = "Objets et équipement"
L["NPCs and creatures"] = "PNJ et créatures"
L["Buffs and debuffs"] = "Améliorations et affaiblissements"
L["Quests and achievements"] = "Quêtes et hauts faits"
L["Mounts, pets and toys"] = "Montures, mascottes et jouets"
L["Everything else"] = "Tout le reste"
L["Spell book, action bars, pet bar, trainers, talents and links in chat."] = "Grimoire, barres d’action, barre du familier, maîtres, talents et liens dans la discussion."
L["Bags, equipment, vendors, loot, links and the comparison with what you wear."] = "Sacs, équipement, marchands, butin, liens et la comparaison avec ce que vous portez."
L["Other players and yourself, in the world and in unit frames."] = "Les autres joueurs et vous-même, dans le monde et sur les cadres d’unité."
L["Friendly and hostile creatures, pets, totems and corpses."] = "Créatures amicales et hostiles, familiers, totems et cadavres."
L["The effects on you and on other units."] = "Les effets sur vous et sur les autres unités."
L["Ore, herbs, chests, signs, mailboxes and anything else you can click in the world."] = "Minerais, herbes, coffres, panneaux, boîtes aux lettres et tout ce sur quoi vous pouvez cliquer dans le monde."
L["Currency and token tooltips."] = "Infobulles des monnaies et des jetons."
L["Quest objectives, party progress and achievements."] = "Objectifs de quête, progression du groupe et hauts faits."
L["Mounts, companions, battle pets and toys."] = "Montures, compagnons, mascottes de combat et jouets."
L["Every other tooltip: buttons, menus, the minimap, instance locks and the ones other addons make."] = "Toutes les autres infobulles : boutons, menus, mini-carte, verrouillages d’instance et celles des autres addons."
L["Restyle these tooltips"] = "Redessiner ces infobulles"
L["Text"] = "Texte"
L["Text size"] = "Taille du texte"
L["Separator under the title"] = "Séparateur sous le titre"
L["Style"] = "Style"
L["Size"] = "Taille"
L["Description"] = "Description"
L["Stats"] = "Caractéristiques"
L["Position"] = "Position"
L["Reset these options"] = "Réinitialiser ces options"
L["Use this look everywhere"] = "Utiliser ce style partout"
L["Reset everything to defaults"] = "Tout réinitialiser"
L["Enable Better Tooltip Forever"] = "Activer Better Tooltip Forever"
L["Colour theme"] = "Thème de couleurs"
L["Modules"] = "Modules"
L["Open options"] = "Ouvrir les options"
L["Item stat summary"] = "Résumé des caractéristiques d’objet"
L["Spell scaling breakdown"] = "Détail de la progression des sorts"
L["The numbers added under spells and abilities: coefficients, totals, DPS, crit and more."] = "Les chiffres ajoutés sous les sorts et techniques : coefficients, totaux, DPS, critiques et plus."
L["The spell scaling module is off."] = "Le module de progression des sorts est désactivé."
L["Item stat scaling"] = "Progression des caractéristiques des objets"
L["Item details"] = "Détails des objets"
L["What an item's stats are worth to your class: attack power, critical strike, health, mana and more."] = "Ce que valent les caractéristiques d’un objet pour votre classe : puissance d’attaque, coup critique, vie, mana et plus."
L["Shown under an item while the detail key chosen in Spell details is held."] = "Affiché sous l’objet tant que la touche choisie dans les détails des sorts est maintenue."
L["Count talents, racial traits and buffs"] = "Compter les talents, les traits raciaux et les améliorations"
L["Show every form the druid knows"] = "Afficher toutes les formes connues du druide"
L["The item scaling module is off."] = "Le module de progression des objets est désactivé."
L["Behaviour"] = "Comportement"
L["Hide the tooltip at the mouse at once (no fade out)"] = "Masquer aussitôt l’infobulle de la souris (sans fondu)"
L["Show next to the mouse cursor"] = "Afficher près du curseur"
L["Shorten item stat lines"] = "Raccourcir les lignes de caractéristiques"
L["Long bonus sentences become short stat lines, like +30 Shadow Damage."] = "Les longues phrases de bonus deviennent de courtes lignes, comme +30 Dégâts d’ombre."
L["Colour of shortened lines"] = "Couleur des lignes raccourcies"
L["Addon colours"] = "Couleurs de l’addon"
L["Game's original colour (green)"] = "Couleur d’origine du jeu (vert)"
L["Details of your own buffs use the spell detail settings."] = "Les détails de vos propres améliorations suivent les réglages des détails des sorts."
L["The numbers behind a spell: total, DPS, coefficient, crit and more, from the game's own data."] = "Les chiffres derrière un sort : total, DPS, coefficient, critiques et plus, d’après les données du jeu."
L["Every kind of tooltip in the game has its own page on the left: spells, items, players, creatures and more."] = "Chaque type d’infobulle du jeu a sa page à gauche : sorts, objets, joueurs, créatures et plus."
L["When to show them"] = "Quand les afficher"
L["What to show"] = "Quoi afficher"
L["School colours"] = "Couleurs par école"
L["Ocean"] = "Océan"
L["Forest"] = "Forêt"
L["Ember"] = "Braise"
L["Royal"] = "Royal"
L["Sunset"] = "Crépuscule"
L["Frost"] = "Givre"
L["Sepia"] = "Sépia"
L["Neon"] = "Néon"
L["Colour-blind friendly"] = "Adapté au daltonisme"
L["Sample Sword"] = "Épée d’exemple"
L["Binds when picked up"] = "Lié quand ramassé"
L["One-Hand Sword"] = "Épée à une main"
L["+8 Stamina"] = "+8 Endurance"
L["+12 Spell Damage"] = "+12 Dégâts des sorts"
L["Requires level 40"] = "Niveau 40 requis"
L["Player Name"] = "Nom du joueur"
L["<Guild Name>"] = "<Nom de la guilde>"
L["Level 40 Human Mage"] = "Mage humain de niveau 40"
L["PvP"] = "JcJ"
L["Creature Name"] = "Nom de la créature"
L["<Trainer>"] = "<Maître>"
L["Level 40 (Elite)"] = "Niveau 40 (Élite)"
L["Buff Name"] = "Nom de l’amélioration"
L["Magic"] = "Magie"
L["Increases your Stamina by 30."] = "Augmente votre Endurance de 30."
L["5 min remaining"] = "5 min restantes"
L["Copper Vein"] = "Filon de cuivre"
L["Mining"] = "Minage"
L["Requires Mining (1)"] = "Minage (1) requis"
L["Sample Currency"] = "Monnaie d’exemple"
L["Earned by completing sample activities."] = "S’obtient en terminant des activités d’exemple."
L["Total: 1,200"] = "Total : 1 200"
L["Sample Quest"] = "Quête d’exemple"
L["Slay 10 wolves."] = "Tuez 10 loups."
L["Wolves slain: 4/10"] = "Loups tués : 4/10"
L["Sample Mount"] = "Monture d’exemple"
L["Summons and dismisses a rideable mount."] = "Invoque ou renvoie une monture."
L["Collected"] = "Collectionné"
L["Button tooltip"] = "Infobulle d’un bouton"
L["A short description of what it does."] = "Une courte description de son effet."
L["Better Tooltip Forever: %s"] = "Better Tooltip Forever : %s"
L["enabled"] = "activé"
L["disabled"] = "désactivé"
L["Unknown spell: %s"] = "Sort inconnu : %s"
L["No data for spell %d"] = "Aucune donnée pour le sort %d"
L["Commands: /btf (options), /btf <page>, /btf on|off, /btf role <role>, /btf pretty on|off, /btf reset, /btf lookup <id|name>, /btf verify <id>, /btf stats"] = "Commandes : /btf (options), /btf <page>, /btf on|off, /btf role <rôle>, /btf pretty on|off, /btf reset, /btf lookup <id|nom>, /btf verify <id>, /btf stats"

-- Diagnostic messages and role names
L["unavailable"] = "indisponible"
L["Better Tooltip Forever %s, spell data from game build %s"] = "Better Tooltip Forever %s, données des sorts de la version %s"
L["class %s  level %d  role %s"] = "classe %s  niveau %d  rôle %s"
L["healing %s  melee AP %s  ranged AP %s  physical mult %.2f"] = "soins %s  puissance d’attaque en mêlée %s  à distance %s  multiplicateur physique %.2f"
L["school %d: spell power %s  crit %s"] = "école %d : puissance des sorts %s  critique %s"
L["talent modifiers: %d   damage/healing multipliers: %d"] = "modificateurs de talents : %d   multiplicateurs de dégâts et de soins : %d"
L["Game description: %s"] = "Description en jeu : %s"
L["TooltipDataProcessor is not available on this client: spell details are disabled."] = "TooltipDataProcessor est indisponible sur ce client. Les détails des sorts sont désactivés."
L["auto"] = "automatique"
L["caster"] = "lanceur de sorts"
L["healer"] = "soigneur"
L["tank"] = "tank"
L["melee"] = "mêlée"
L["ranged"] = "à distance"
L["all"] = "tous"

-- The words of a damage amount in a spell description (see Locales/enUS.lua), as frFR writes them: the school follows
-- the word ("30 points de dégâts de Feu", "de dégâts d'Ombre", with either apostrophe).
DT.damageText = {
    damage = "dégâts",
    before = {},
    after = { physiques = 1, physique = 1, saignement = 1, ["sacré"] = 2, feu = 4, nature = 8, givre = 16,
              givrefeu = 20, ombre = 32, ["d'ombre"] = 32, ["d’ombre"] = 32, arcanes = 64 },
    fillers = { points = true, point = true, de = true, des = true, ["supplémentaires"] = true,
                ["supplémentaire"] = true },
    more = { ["supplémentaires"] = true, ["supplémentaire"] = true },
    weapon = {},
    linking = { de = true, des = true, du = true, ["supplémentaires"] = true, ["supplémentaire"] = true,
                type = true },
    abbreviations = {},
    ranges = { [" à "] = true, ["-"] = true, [" - "] = true },
    weaponPlus = { "dégâts de l’arme plus ", "dégâts de l'arme plus ", "dégâts de l’arme et ", "dégâts de l'arme et ",
                   "dégâts normaux plus ", "% de dégâts plus ", "dégâts des armes plus ", " % de dégâts plus ",
                   "dégâts de votre arme plus ", "dégâts de l’arme de mêlée plus " },
    weaponShare = { " des dégâts de l’arme", " des dégâts de l'arme", " des dégâts de votre arme", " des dégâts des armes",
                    " des dégâts normaux", " de dégâts plus " },
    moreFollows = true,
    either = { ou = true },
    again = {},
}

-- How consumables word an effect in their "Use:" line (see Locales/enUS.lua), as frFR words them in the Forever data
-- (build 1.60.1.71139). The client writes both apostrophes, so every wording is read with both, and with and without
-- its final period. The longer wording of two comes first: "de %d au maximum" before "de %d".
DT.itemWordings = {}
local function use(sentence, stat)
    local forms = { sentence }
    if sentence:find("’") then forms[2] = sentence:gsub("’", "'") end
    for _, form in ipairs(forms) do
        table.insert(DT.itemWordings, { form .. ".", stat })
        table.insert(DT.itemWordings, { form, stat })
    end
end
use("Augmente de %d la puissance d’attaque", "ATTACK_POWER")
use("Augmente la puissance d’attaque de %d", "ATTACK_POWER")
use("Augmente l’Armure de %d", "ARMOR")
use("Augmente l’armure de %d", "ARMOR")
use("Augmente les dégâts des sorts de jusqu’à %d", "SPELL_DAMAGE")
use("Augmente les dégâts des sorts de %d au maximum", "SPELL_DAMAGE")
use("Augmente les dégâts des sorts de %d", "SPELL_DAMAGE")
use("Augmente de %d au maximum les dégâts des sorts", "SPELL_DAMAGE")
use("Augmente les points de dégâts infligés par les sorts de %d au maximum", "SPELL_DAMAGE")
use("Augmente les dégâts infligés avec les sorts de %d au maximum", "SPELL_DAMAGE")
use("Augmente les soins des sorts de %d", "SPELL_HEALING")
use("Augmente les soins prodigués par les sorts magiques de %d au maximum", "SPELL_HEALING")
use("Augmente la Défense de %d", "DEFENSE")
for _, stat in ipairs({ { "la Force", "votre Force", "STRENGTH" }, { "l’Agilité", "votre agilité", "AGILITY" },
                        { "l’Endurance", "votre Endurance", "STAMINA" },
                        { "l’Intelligence", "votre Intelligence", "INTELLECT" },
                        { "l’Esprit", "votre Esprit", "SPIRIT" }, { "l’esprit", "votre esprit", "SPIRIT" } }) do
    use("Augmente " .. stat[1] .. " de %d", stat[3])
    use("Augmente " .. stat[2] .. " de %d", stat[3])
end

-- spells and effects, shields and critical strikes, as flasks and potions word them
use("Augmente les soins prodigués par les sorts et effets magiques d’un maximum de %d", "SPELL_HEALING")
use("Augmente les dégâts des sorts et effets magiques de %d au maximum", "SPELL_DAMAGE")
use("Augmente de %d au maximum les dégâts et les soins produits par les sorts et effets magiques", "SPELL_POWER")
use("Augmente les dégâts et les soins produits par les sorts et effets magiques de %d au maximum", "SPELL_POWER")
use("Augmente les dégâts et les soins produits par les sorts et effets magiques d’un maximum de %d", "SPELL_POWER")
use("Augmente les soins et dégâts produits par les sorts et effets magiques de %d au maximum", "SPELL_POWER")
use("Augmente la valeur de blocage de votre bouclier de %d", "BLOCK_VALUE")
use("Augmente le score de blocage de votre bouclier de %d", "BLOCK_VALUE")
use("Améliore vos chances d’infliger un coup critique de %d %%", "CRIT_PERCENT")

-- The only clauses a "Use:" line may carry after a known sentence (see ItemStats.lua), lower case.
local UNIT = "%d+[%.,]?%d* [^%d%s%.,;:]+"
DT.durationTails = { "pendant " .. UNIT, "dure " .. UNIT, "l'effet dure " .. UNIT, "l’effet dure " .. UNIT,
                     "lorsque vous l'utilisez", "lorsque vous l’utilisez" }

-- Item texts about creature types that the client has no format string for (see ItemStats.lua), as frFR words them
-- in the Forever data (build 1.60.1.71139). The names shown are the client's own (ITEM_MOD_*_SHORT). A text whose short
-- line would need a name or a condition worded by the addon is not listed: it stays as the game writes it.
DT.creatureWordings = {
    { "+%d à la puissance d’attaque contre les morts-vivants.", { "ATTACK_POWER_VS_UNDEAD" } },
    { "+%d de puissance d’attaque contre les morts-vivants.", { "ATTACK_POWER_VS_UNDEAD" } },
    { "Augmente les soins et dégâts des sorts de %d au maximum. Inflige %d points de dégâts supplémentaires aux démons.",
      { "SPELL_POWER", "SPELL_DAMAGE_VS_DEMON" } },
}
local function wording(sentence, stat)
    table.insert(DT.creatureWordings, { sentence, { stat } })
end
-- attack power and spell damage consumables against one creature type
wording("Augmente de %d la puissance d’attaque contre les démons.",
    "ATTACK_POWER_VS_DEMON")
wording("Augmente de %d la puissance d’attaque contre les bêtes.",
    "ATTACK_POWER_VS_BEAST")
wording("Augmente les dégâts des sorts de %d contre les élémentaires.",
    "SPELL_DAMAGE_VS_ELEMENTAL")
-- set bonuses "when fighting"
for _, c in ipairs({ { "des élémentaires", "ELEMENTAL" }, { "des démons", "DEMON" }, { "des morts-vivants", "UNDEAD" } }) do
    wording("Augmente de %d au maximum les dégâts de vos sorts et effets lorsque vous combattez " .. c[1] .. ".",
        "SPELL_DAMAGE_VS_" .. c[2])
end
