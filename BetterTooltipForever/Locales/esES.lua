-- Localized addon labels and patterns for the client's tooltip text.
local _, DT = ...
local loc = GetLocale and GetLocale() or "enUS"
if loc ~= "esES" and loc ~= "esMX" then return end
local L = DT.localeText
-- Use the regional client's stat names inside the addon's coefficient labels.
local function statName(tag, fallback)
    local name = _G[tag]
    return type(name) == "string" and name ~= "" and name:lower() or fallback
end
local spellDamage = statName("ITEM_MOD_SPELL_DAMAGE_DONE_SHORT", "daño con hechizos")
local spellHealing = statName("ITEM_MOD_SPELL_HEALING_DONE_SHORT", "sanación con hechizos")

-- sections / lines
L["Base Damage"] = "Daño base"
L["Base Healing"] = "Sanación base"
L["Base Absorb"] = "Absorción base"
L["Base Damage per Tick"] = "Daño base por tic"
L["Base Damage per Hit"] = "Daño base por golpe"
L["Base Healing per Tick"] = "Sanación base por tic"
L["Weapon Damage"] = "Daño de arma"
L["of Spell Damage"] = "del " .. spellDamage
L["of Spell Healing"] = "de la " .. spellHealing
L["of Attack Power"] = "del " .. statName("ITEM_MOD_ATTACK_POWER_SHORT", "poder de ataque")
L["of Ranged Attack Power"] = "del " .. statName("ITEM_MOD_RANGED_ATTACK_POWER_SHORT", "poder de ataque a distancia")
L["Coefficient unknown"] = "Coeficiente desconocido"
L["community estimate"] = "estimación de la comunidad"
L["Damage cap"] = "Tope de daño"
L["%d%% of the damage stored per combo point"] = "%d%% del daño almacenado por punto de combo"
L["per existing stack"] = "por acumulación existente"
L["does not scale"] = "no escala con tus estadísticas"
L["Per 10 Spell Damage"] = "Por cada 10 de " .. spellDamage
L["Per 10 Spell Healing"] = "Por cada 10 de " .. spellHealing
L["+%s damage"] = "+%s de daño"
L["+%s healing"] = "+%s de sanación"
L["+%s per tick (+%s in total)"] = "+%s por tic (+%s en total)"
L["Total"] = "Total"
L["Per jump"] = "Por salto"
L["Total over %s sec"] = "Total en %s s"
L["avg"] = "media"
L["Combo points"] = "Puntos de combo"
L["per combo point"] = "por punto de combo"
L["%d targets"] = "%d objetivos"
L["Per Tick"] = "Por tic"
L["every %s sec"] = "cada %s s"
L["%d ticks"] = "%d tics"
L["%d hits"] = "%d impactos"
L["per hit"] = "por impacto"
L["DPS"] = "DPS"
L["HPS"] = "HPS"
L["over %s sec cast"] = "en %s s de lanzamiento"
L["over %s sec duration"] = "durante %s s"
L["over %s sec cooldown"] = "en %s s de reutilización"
L["over %s sec channel"] = "en %s s de canalización"
L["per %s sec swing"] = "por golpe de %s s"
L["Crit"] = "Crítico"
L["for"] = "por"
L["Efficiency"] = "Eficiencia"
L["damage per mana"] = "de daño por maná"
L["healing per mana"] = "de sanación por maná"
L["damage per energy"] = "de daño por energía"
L["Attack"] = "Ataque"
L["weapon"] = "arma"
L["speed"] = "velocidad"
L["Extra over a normal swing"] = "Extra sobre un golpe normal"
L["Talents"] = "Talentos"
L["Hold %s for details"] = "Mantén %s para ver los detalles"

-- keys / themes
L["Shift"] = "Mayús"
L["Ctrl"] = "Ctrl"
L["Alt"] = "Alt"
L["Never"] = "Nunca"
L["Classic"] = "Clásico"
L["Pastel"] = "Pastel"
L["Monochrome"] = "Monocromo"
L["High contrast"] = "Alto contraste"
L["Default"] = "Predeterminada"

-- options window
L["Better Tooltip Forever"] = "Better Tooltip Forever"
L["Text theme"] = "Tema de texto"
L["Font"] = "Fuente"
L["Name talents that raise a value"] = "Nombrar los talentos que aumentan un valor"
L["Example"] = "Ejemplo"

-- settings pages
L["General"] = "General"
L["data from build"] = "datos de la build"
L["Show details while holding"] = "Mostrar detalles mientras se mantiene"
L["Always show details (no key needed)"] = "Mostrar siempre los detalles (sin tecla)"
L["Separate details box"] = "Recuadro aparte para los detalles"
L["A box beside the tooltip for the details. Auto: only when another tooltip addon hides them."] = "Un recuadro junto al tooltip con los detalles. Automático: solo cuando otro addon de tooltips los oculta."
L["Auto"] = "Automático"                                       -- the client's SELF_CAST_AUTO
L["Always"] = "Siempre"                                   -- the client's ALWAYS
L["Show the \"Hold key for details\" hint"] = "Mostrar el aviso \"Mantén la tecla para ver detalles\""
L["Show a \"+\" icon when details are available"] = "Mostrar un icono \"+\" cuando hay detalles disponibles"
L["Show the game's own tooltip while holding"] = "Mostrar el tooltip original del juego mientras se mantiene"
L["Show the spell ID"] = "Mostrar el ID del hechizo"
L["Show the spell school"] = "Mostrar la escuela del hechizo"
L["Spell ID"] = "ID del hechizo"
L["Reset to defaults"] = "Restablecer valores"
L["Title size"] = "Tamaño del título"
L["Line"] = "Línea"
L["Thick line"] = "Línea gruesa"
L["Double line"] = "Línea doble"
L["Fading line"] = "Línea degradada"
L["Gold line"] = "Línea dorada"
L["Space"] = "Espacio"
L["None"] = "Ninguno"
L["One sentence per line"] = "Una frase por línea"

-- the options panel: the list on the left
L["Tooltips"] = "Tooltips"
L["Spells"] = "Hechizos"
L["Items"] = "Objetos"
L["Players"] = "Jugadores"
L["NPCs"] = "PNJ"
L["Buffs"] = "Beneficios"
L["World objects"] = "Objetos del mundo"
L["Currencies"] = "Monedas"
L["Quests"] = "Misiones"
L["Collections"] = "Colecciones"
L["Other"] = "Otros"
L["Spell details"] = "Detalles de hechizos"

-- the kinds of tooltip
L["Spells and abilities"] = "Hechizos y habilidades"
L["Items and gear"] = "Objetos y equipo"
L["NPCs and creatures"] = "PNJ y criaturas"
L["Buffs and debuffs"] = "Beneficios y perjuicios"
L["Quests and achievements"] = "Misiones y logros"
L["Mounts, pets and toys"] = "Monturas, mascotas y juguetes"
L["Everything else"] = "Todo lo demás"
L["Spell book, action bars, pet bar, trainers, talents and links in chat."] = "Libro de hechizos, barras de acción, barra de mascota, instructores, talentos y enlaces del chat."
L["Bags, equipment, vendors, loot, links and the comparison with what you wear."] = "Bolsas, equipo, vendedores, botín, enlaces y la comparación con lo que llevas puesto."
L["Other players and yourself, in the world and in unit frames."] = "Otros jugadores y tú mismo, en el mundo y en los marcos de unidad."
L["Friendly and hostile creatures, pets, totems and corpses."] = "Criaturas amistosas y hostiles, mascotas, tótems y cadáveres."
L["The effects on you and on other units."] = "Los efectos sobre ti y sobre otras unidades."
L["Ore, herbs, chests, signs, mailboxes and anything else you can click in the world."] = "Menas, hierbas, cofres, carteles, buzones y cualquier otra cosa en la que puedas hacer clic en el mundo."
L["Currency and token tooltips."] = "Tooltips de monedas y fichas."
L["Quest objectives, party progress and achievements."] = "Objetivos de misión, progreso del grupo y logros."
L["Mounts, companions, battle pets and toys."] = "Monturas, compañeros, mascotas de duelo y juguetes."
L["Every other tooltip: buttons, menus, the minimap, instance locks and the ones other addons make."] = "Cualquier otro tooltip: botones, menús, el minimapa, bloqueos de mazmorra y los que crean otros addons."

-- the pages
L["Restyle these tooltips"] = "Rediseñar estos tooltips"
L["Text"] = "Texto"
L["Text size"] = "Tamaño del texto"
L["Separator under the title"] = "Separador bajo el título"
L["Style"] = "Estilo"
L["Size"] = "Tamaño"
L["Description"] = "Descripción"
L["Stats"] = "Estadísticas"
L["Position"] = "Posición"
L["Reset these options"] = "Restablecer estas opciones"
L["Use this look everywhere"] = "Usar este aspecto en todos"
L["Reset everything to defaults"] = "Restablecer todo"
L["Enable Better Tooltip Forever"] = "Activar Better Tooltip Forever"
L["Colour theme"] = "Tema de color"
L["Modules"] = "Módulos"
L["Open options"] = "Abrir opciones"
L["Item stat summary"] = "Resumen de estadísticas de objetos"
L["Spell scaling breakdown"] = "Escalado de hechizos y habilidades"
L["The numbers added under spells and abilities: coefficients, totals, DPS, crit and more."] =
    "Los números que se añaden bajo hechizos y habilidades: coeficientes, totales, DPS, crítico y más."
L["The spell scaling module is off."] = "El módulo de escalado de hechizos está desactivado."
L["Item stat scaling"] = "Escalado de estadísticas de objetos"
L["Item details"] = "Detalles de objetos"
L["What an item's stats are worth to your class: attack power, critical strike, health, mana and more."] = "Lo que valen las estadísticas de un objeto para tu clase: poder de ataque, golpe crítico, salud, maná y más."
L["Shown under an item while the detail key chosen in Spell details is held."] = "Se muestra bajo el objeto mientras mantienes la tecla de detalles elegida en Detalles de hechizos."
L["Count talents, racial traits and buffs"] = "Contar talentos, rasgos raciales y beneficios"
L["Show every form the druid knows"] = "Mostrar todas las formas que conoce el druida"
L["The item scaling module is off."] = "El módulo de escalado de objetos está desactivado."
L["Behaviour"] = "Comportamiento"
L["Hide the tooltip at the mouse at once (no fade out)"] = "Ocultar al instante el tooltip del ratón (sin desvanecerse)"
L["Show next to the mouse cursor"] = "Mostrar junto al cursor del ratón"
L["Shorten item stat lines"] = "Resumir las líneas de estadísticas de los objetos"
L["Long bonus sentences become short stat lines, like +30 Shadow Damage."] = "Las frases largas de bonificación pasan a líneas cortas, como +30 Daño de las Sombras."
L["Colour of shortened lines"] = "Color de las líneas resumidas"
L["Addon colours"] = "Colores del addon"
L["Game's original colour (green)"] = "Color original del juego (verde)"
L["Details of your own buffs use the spell detail settings."] = "Los detalles de tus propios beneficios usan los ajustes de detalles de hechizos."
L["The numbers behind a spell: total, DPS, coefficient, crit and more, from the game's own data."] = "Los números detrás de un hechizo: total, DPS, coeficiente, crítico y más, a partir de los datos del propio juego."
L["Every kind of tooltip in the game has its own page on the left: spells, items, players, creatures and more."] = "Cada tipo de tooltip del juego tiene su propia página a la izquierda: hechizos, objetos, jugadores, criaturas y más."
L["When to show them"] = "Cuándo mostrarlos"
L["What to show"] = "Qué mostrar"

-- more themes
L["School colours"] = "Colores por escuela"
L["Ocean"] = "Océano"
L["Forest"] = "Bosque"
L["Ember"] = "Ascua"
L["Royal"] = "Real"
L["Sunset"] = "Atardecer"
L["Frost"] = "Escarcha"
L["Sepia"] = "Sepia"
L["Neon"] = "Neón"
L["Colour-blind friendly"] = "Apto para daltonismo"

-- the examples
L["Sample Sword"] = "Espada de ejemplo"
L["Binds when picked up"] = "Se vincula al recogerlo"
L["One-Hand Sword"] = "Espada de una mano"
L["+8 Stamina"] = "+8 Aguante"
L["+12 Spell Damage"] = "+12 Daño con hechizos"
L["Requires level 40"] = "Requiere nivel 40"
L["Player Name"] = "Nombre del jugador"
L["<Guild Name>"] = "<Nombre de la hermandad>"
L["Level 40 Human Mage"] = "Mago humano de nivel 40"
L["PvP"] = "JcJ"
L["Creature Name"] = "Nombre de la criatura"
L["<Trainer>"] = "<Instructor>"
L["Level 40 (Elite)"] = "Nivel 40 (Élite)"
L["Buff Name"] = "Nombre del beneficio"
L["Magic"] = "Magia"
L["Increases your Stamina by 30."] = "Aumenta tu aguante en 30."
L["5 min remaining"] = "5 min restantes"
L["Copper Vein"] = "Veta de cobre"
L["Mining"] = "Minería"
L["Requires Mining (1)"] = "Requiere Minería (1)"
L["Sample Currency"] = "Moneda de ejemplo"
L["Earned by completing sample activities."] = "Se obtiene al completar actividades de ejemplo."
L["Total: 1,200"] = "Total: 1.200"
L["Sample Quest"] = "Misión de ejemplo"
L["Slay 10 wolves."] = "Mata a 10 lobos."
L["Wolves slain: 4/10"] = "Lobos muertos: 4/10"
L["Sample Mount"] = "Montura de ejemplo"
L["Summons and dismisses a rideable mount."] = "Invoca y despide una montura."
L["Collected"] = "Coleccionado"
L["Button tooltip"] = "Tooltip de un botón"
L["A short description of what it does."] = "Una breve descripción de lo que hace."

-- slash / chat
L["Better Tooltip Forever: %s"] = "Better Tooltip Forever: %s"
L["enabled"] = "activado"
L["disabled"] = "desactivado"
L["Unknown spell: %s"] = "Hechizo desconocido: %s"
L["No data for spell %d"] = "Sin datos para el hechizo %d"
L["Commands: /btf (options), /btf <page>, /btf on|off, /btf role <role>, /btf pretty on|off, /btf reset, /btf lookup <id|name>, /btf verify <id>, /btf stats"] =
    "Comandos: /btf (opciones), /btf <página>, /btf on|off, /btf role <rol>, /btf pretty on|off, /btf reset, /btf lookup <id|nombre>, /btf verify <id>, /btf stats"

-- Diagnostic messages and role names
L["unavailable"] = "no disponible"
L["Better Tooltip Forever %s, spell data from game build %s"] = "Better Tooltip Forever %s, datos de hechizos de la compilación %s"
L["class %s  level %d  role %s"] = "clase %s  nivel %d  función %s"
L["healing %s  melee AP %s  ranged AP %s  physical mult %.2f"] = "sanación %s  poder de ataque cuerpo a cuerpo %s  a distancia %s  multiplicador físico %.2f"
L["school %d: spell power %s  crit %s"] = "escuela %d: poder con hechizos %s  crítico %s"
L["talent modifiers: %d   damage/healing multipliers: %d"] = "modificadores de talentos: %d   multiplicadores de daño y sanación: %d"
L["Game description: %s"] = "Descripción del juego: %s"
L["TooltipDataProcessor is not available on this client: spell details are disabled."] = "TooltipDataProcessor no está disponible en este cliente. Los detalles de hechizos están desactivados."
L["auto"] = "automática"
L["caster"] = "lanzador de hechizos"
L["healer"] = "sanador"
L["tank"] = "tanque"
L["melee"] = "cuerpo a cuerpo"
L["ranged"] = "a distancia"
L["all"] = "todas"

-- The words of a damage amount in a spell description (see Locales/enUS.lua), as esES writes them:
-- "30 p. de daño de las Sombras", "30 p. más de daño Sagrado".
DT.damageText = {
    damage = "daño",
    before = {},
    after = { ["físico"] = 1, sangrado = 1, sagrado = 2, fuego = 4, naturaleza = 8, escarcha = 16,
              sombras = 32, arcano = 64, ["pirofrío"] = 20 },
    fillers = { ["p."] = true, de = true, ["más"] = true, extra = true, adicional = true, adicionales = true,
                como = true, puntos = true, del = true },
    more = { ["más"] = true, extra = true, adicional = true, adicionales = true },
    weapon = {},                                                       -- esES writes "arma" after "daño"
    linking = { de = true, las = true, tipo = true, con = true, arma = true, extra = true, adicional = true,
                ["más"] = true },
    abbreviations = { ["p."] = true },
    ranges = { [" a "] = true, ["-"] = true, [" - "] = true, [" y "] = "entre " },
    weaponPlus = { "daño de arma más ", "daño con arma más ", "daño con arma y ", "daño normal más ", "% de daño y ",
                   "% de daño más " },
    again = { " p. de daño extra" },
}

-- How consumables word an effect in their "Use:" line (see Locales/enUS.lua). Wordings found on real items in the
-- Forever data (build 1.60.1.71037); "p." is the game's abbreviation of "puntos". Effects on someone else ("del
-- objetivo") are left out on purpose.
DT.itemWordings = {
    { "Aumenta %d p. el poder de ataque", "ATTACK_POWER" },                    -- 9 items
    { "Aumenta el poder de ataque en %d p.", "ATTACK_POWER" },                 -- 3
    { "Aumenta la armadura en %d p.", "ARMOR" },                               -- 9
    { "Aumenta %d p. la armadura", "ARMOR" },                                  -- 1
    { "Aumenta %d p. el daño con hechizos", "SPELL_DAMAGE" },                  -- 6
    { "Aumenta el daño causado por los hechizos hasta en %d p.", "SPELL_DAMAGE" },  -- 2
    { "Aumenta el daño de los hechizos hasta en %d p.", "SPELL_DAMAGE" },      -- 2
    { "Aumenta hasta %d p. el daño infligido por los hechizos y efectos mágicos", "SPELL_DAMAGE" },  -- 3
    { "Aumenta %d p. la sanación con hechizos", "SPELL_HEALING" },             -- 6
    { "Aumenta la curación aportada por los hechizos mágicos hasta en %d p.", "SPELL_HEALING" },  -- 2
    { "Aumenta la curación aportada por los hechizos mágicos y los efectos hasta en %d p.", "SPELL_HEALING" },  -- 2
    { "Aumenta el daño y la sanación de los hechizos mágicos y los efectos hasta %d p.", "SPELL_POWER" },  -- 3
    { "Aumenta el daño y la curación de los hechizos mágicos y los efectos hasta en %d p.", "SPELL_POWER" },  -- 2
    { "Aumenta la defensa en %d p.", "DEFENSE" },                              -- 2
    { "Aumenta el aguante en %d p.", "STAMINA" },
    { "Aumenta la agilidad en %d p.", "AGILITY" },
    { "Aumenta la fuerza en %d p.", "STRENGTH" },
    { "Aumenta tu fuerza %d p.", "STRENGTH" },
    { "Aumenta tu fuerza en %d", "STRENGTH" },
    { "Aumenta el intelecto en %d p.", "INTELLECT" },
    { "Aumenta el espíritu en %d p.", "SPIRIT" },
}

-- The client's Spanish short names of these two are wrong in esES (build 1.60.1.71139): spell damage against beasts is
-- named "contra mecánicos" and against mechanical units "contra humanoides". The addon writes no name of its own, so
-- while the client says this, their lines stay as the game writes them. {stat = the client's wrong name}
DT.wrongStatNames = {
    SPELL_DAMAGE_VS_BEAST = "Daño con hechizos contra mecánicos",
    SPELL_DAMAGE_VS_MECHANICAL = "Daño con hechizos contra humanoides",
}

-- Item texts about creature types that the client has no format string for (see ItemStats.lua), as esES words them
-- in the Forever data (build 1.60.1.71139). The names shown are the client's own (ITEM_MOD_*_SHORT). A text whose short
-- line would need a name or a condition worded by the addon is not listed: it stays as the game writes it.
DT.creatureWordings = {
    { "Aumenta el daño infligido a no-muertos mediante efectos y hechizos mágicos hasta %d p.", { "SPELL_DAMAGE_VS_UNDEAD" } },
    { "Aumenta hasta %d p. el daño infligido a los dragonantes mediante efectos y hechizos mágicos.", { "SPELL_DAMAGE_VS_DRAGONKIN" } },
    { "Aumenta hasta %d p. la sanación y el daño con hechizos. Otorga %d p. más de daño con hechizos contra demonios.",
      { "SPELL_POWER", "SPELL_DAMAGE_VS_DEMON" } },
}
local function wording(sentence, stat)
    table.insert(DT.creatureWordings, { sentence, { stat } })
end
-- set bonuses "when fighting": the game's wording is not the same in every one
for _, row in ipairs({
    { "que infliges con hechizos y efecto al enfrentarte a elementales", "ELEMENTAL" },
    { "infligido con hechizos y efectos al enfrentarte a demonios", "DEMON" },
    { "infligido con hechizos y efecto al enfrentarte a no-muertos", "UNDEAD" },
}) do
    wording("Aumenta hasta %d p. el daño " .. row[1] .. ".", "SPELL_DAMAGE_VS_" .. row[2])
end

