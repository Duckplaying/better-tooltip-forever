-- Localized addon labels and patterns for the client's tooltip text.
local _, DT = ...
if (GetLocale and GetLocale() or "enUS") ~= "ptBR" then return end
local L = DT.localeText

L["Base Damage"] = "Dano básico"
L["Base Healing"] = "Cura básica"
L["Base Absorb"] = "Absorção básica"
L["Base Damage per Tick"] = "Dano básico por pulso"
L["Base Damage per Hit"] = "Dano básico por golpe"
L["Base Healing per Tick"] = "Cura básica por pulso"
L["Weapon Damage"] = "Dano da arma"
L["of Spell Damage"] = "do dano mágico"
L["of Spell Healing"] = "da cura por feitiço"
L["of Attack Power"] = "do poder de ataque"
L["of Ranged Attack Power"] = "do poder de ataque de longo alcance"
L["Coefficient unknown"] = "Coeficiente desconhecido"
L["community estimate"] = "estimativa da comunidade"
L["Damage cap"] = "Limite de dano"
L["%d%% of the damage stored per combo point"] = "%d%% do dano armazenado por ponto de combo"
L["per existing stack"] = "por acúmulo existente"
L["does not scale"] = "não aumenta com seus atributos"
L["Per 10 Spell Damage"] = "A cada 10 de dano mágico"
L["Per 10 Spell Healing"] = "A cada 10 de cura por feitiço"
L["+%s damage"] = "+%s de dano"
L["+%s healing"] = "+%s de cura"
L["+%s per tick (+%s in total)"] = "+%s por pulso (+%s no total)"
L["Total"] = "Total"
L["Per jump"] = "Por salto"
L["Total over %s sec"] = "Total em %s s"
L["avg"] = "média"
L["Combo points"] = "Pontos de combo"
L["per combo point"] = "por ponto de combo"
L["%d targets"] = "%d alvos"
L["Per Tick"] = "Por pulso"
L["every %s sec"] = "a cada %s s"
L["%d ticks"] = "%d pulsos"
L["%d hits"] = "%d golpes"
L["per hit"] = "por golpe"
L["DPS"] = "DPS"
L["HPS"] = "CPS"
L["over %s sec cast"] = "em %s s de lançamento"
L["over %s sec duration"] = "em %s s de duração"
L["over %s sec cooldown"] = "em %s s de recarga"
L["over %s sec channel"] = "em %s s de canalização"
L["per %s sec swing"] = "por golpe de %s s"
L["Crit"] = "Crít."
L["for"] = "para"
L["Efficiency"] = "Eficiência"
L["damage per mana"] = "de dano por mana"
L["healing per mana"] = "de cura por mana"
L["damage per energy"] = "de dano por energia"
L["Attack"] = "Ataque"
L["weapon"] = "arma"
L["speed"] = "velocidade"
L["Extra over a normal swing"] = "Extra em relação a um golpe normal"
L["Talents"] = "Talentos"
L["Hold %s for details"] = "Segure %s para ver os detalhes"
L["Shift"] = "Shift"
L["Ctrl"] = "Ctrl"
L["Alt"] = "Alt"
L["Never"] = "Nunca"
L["Classic"] = "Clássico"
L["Pastel"] = "Pastel"
L["Monochrome"] = "Monocromático"
L["High contrast"] = "Alto contraste"
L["Default"] = "Padrão"
L["Better Tooltip Forever"] = "Better Tooltip Forever"
L["Text theme"] = "Tema do texto"
L["Font"] = "Fonte"
L["Name talents that raise a value"] = "Mostrar o nome dos talentos que aumentam um valor"
L["Example"] = "Exemplo"
L["General"] = "Geral"
L["data from build"] = "dados da build"
L["Show details while holding"] = "Mostrar detalhes enquanto segurar"
L["Always show details (no key needed)"] = "Sempre mostrar os detalhes (sem tecla)"
L["Separate details box"] = "Quadro separado para os detalhes"
L["A box beside the tooltip for the details. Auto: only when another tooltip addon hides them."] = "Um quadro ao lado da dica com os detalhes. Auto: só quando outro addon de dicas os esconde."
L["Auto"] = "Auto"                                       -- the client's SELF_CAST_AUTO
L["Always"] = "Sempre"                                   -- the client's ALWAYS
L["Show the \"Hold key for details\" hint"] = "Mostrar a dica \"Segure a tecla para ver detalhes\""
L["Show a \"+\" icon when details are available"] = "Mostrar um \"+\" quando houver detalhes"
L["Show the game's own tooltip while holding"] = "Mostrar a dica original do jogo enquanto segurar"
L["Show the spell ID"] = "Mostrar o ID do feitiço"
L["Show the spell school"] = "Mostrar a escola do feitiço"
L["Spell ID"] = "ID do feitiço"
L["Reset to defaults"] = "Restaurar padrões"
L["Title size"] = "Tamanho do título"
L["Line"] = "Linha"
L["Thick line"] = "Linha grossa"
L["Double line"] = "Linha dupla"
L["Fading line"] = "Linha esmaecida"
L["Gold line"] = "Linha dourada"
L["Space"] = "Espaço"
L["None"] = "Nenhum"
L["One sentence per line"] = "Uma frase por linha"
L["Tooltips"] = "Dicas"
L["Spells"] = "Feitiços"
L["Items"] = "Itens"
L["Players"] = "Jogadores"
L["NPCs"] = "PNJs"
L["Buffs"] = "Bônus"
L["World objects"] = "Objetos do mundo"
L["Currencies"] = "Moedas"
L["Quests"] = "Missões"
L["Collections"] = "Coleções"
L["Other"] = "Outros"
L["Spell details"] = "Detalhes de feitiços"
L["Spells and abilities"] = "Feitiços e habilidades"
L["Items and gear"] = "Itens e equipamento"
L["NPCs and creatures"] = "PNJs e criaturas"
L["Buffs and debuffs"] = "Bônus e penalidades"
L["Quests and achievements"] = "Missões e conquistas"
L["Mounts, pets and toys"] = "Montarias, mascotes e brinquedos"
L["Everything else"] = "Todo o resto"
L["Spell book, action bars, pet bar, trainers, talents and links in chat."] = "Grimório, barras de ação, barra do ajudante, instrutores, talentos e links no bate-papo."
L["Bags, equipment, vendors, loot, links and the comparison with what you wear."] = "Bolsas, equipamento, comerciantes, saque, links e a comparação com o que você usa."
L["Other players and yourself, in the world and in unit frames."] = "Outros jogadores e você, no mundo e nos quadros de unidade."
L["Friendly and hostile creatures, pets, totems and corpses."] = "Criaturas amistosas e hostis, ajudantes, totens e cadáveres."
L["The effects on you and on other units."] = "Os efeitos em você e em outras unidades."
L["Ore, herbs, chests, signs, mailboxes and anything else you can click in the world."] = "Minérios, plantas, baús, placas, caixas de correio e tudo mais em que se pode clicar no mundo."
L["Currency and token tooltips."] = "Dicas de moedas e fichas."
L["Quest objectives, party progress and achievements."] = "Objetivos de missão, progresso do grupo e conquistas."
L["Mounts, companions, battle pets and toys."] = "Montarias, companheiros, mascotes de batalha e brinquedos."
L["Every other tooltip: buttons, menus, the minimap, instance locks and the ones other addons make."] = "Todas as outras dicas: botões, menus, o minimapa, travas de instância e as de outros addons."
L["Restyle these tooltips"] = "Redesenhar estas dicas"
L["Text"] = "Texto"
L["Text size"] = "Tamanho do texto"
L["Separator under the title"] = "Separador abaixo do título"
L["Style"] = "Estilo"
L["Size"] = "Tamanho"
L["Description"] = "Descrição"
L["Stats"] = "Atributos"
L["Position"] = "Posição"
L["Reset these options"] = "Restaurar estas opções"
L["Use this look everywhere"] = "Usar este visual em tudo"
L["Reset everything to defaults"] = "Restaurar tudo"
L["Enable Better Tooltip Forever"] = "Ativar Better Tooltip Forever"
L["Colour theme"] = "Tema de cores"
L["Modules"] = "Módulos"
L["Open options"] = "Abrir opções"
L["Item stat summary"] = "Resumo dos atributos de itens"
L["Spell scaling breakdown"] = "Detalhamento da escala de feitiços"
L["The numbers added under spells and abilities: coefficients, totals, DPS, crit and more."] = "Os números abaixo de feitiços e habilidades: coeficientes, totais, DPS, crítico e mais."
L["The spell scaling module is off."] = "O módulo de escala de feitiços está desativado."
L["Item stat scaling"] = "Escala dos atributos dos itens"
L["Item details"] = "Detalhes de itens"
L["What an item's stats are worth to your class: attack power, critical strike, health, mana and more."] = "O que valem os atributos de um item para a sua classe: poder de ataque, acerto crítico, vida, mana e mais."
L["Shown under an item while the detail key chosen in Spell details is held."] = "Mostrado sob o item enquanto a tecla escolhida nos detalhes de feitiços é mantida."
L["Count talents, racial traits and buffs"] = "Incluir talentos, habilidades raciais e bônus"
L["Show every form the druid knows"] = "Mostrar todas as formas que o druida conhece"
L["The item scaling module is off."] = "O módulo de escala de itens está desativado."
L["Behaviour"] = "Comportamento"
L["Hide the tooltip at the mouse at once (no fade out)"] = "Ocultar na hora a dica do mouse (sem esmaecer)"
L["Show next to the mouse cursor"] = "Mostrar ao lado do cursor"
L["Shorten item stat lines"] = "Encurtar as linhas de atributos dos itens"
L["Long bonus sentences become short stat lines, like +30 Shadow Damage."] = "Frases longas de bônus viram linhas curtas, como +30 Dano de Sombra."
L["Colour of shortened lines"] = "Cor das linhas encurtadas"
L["Addon colours"] = "Cores do addon"
L["Game's original colour (green)"] = "Cor original do jogo (verde)"
L["Details of your own buffs use the spell detail settings."] = "Os detalhes dos seus bônus usam as opções de detalhes de feitiços."
L["The numbers behind a spell: total, DPS, coefficient, crit and more, from the game's own data."] = "Os números por trás de um feitiço: total, DPS, coeficiente, crítico e mais, com dados do próprio jogo."
L["Every kind of tooltip in the game has its own page on the left: spells, items, players, creatures and more."] = "Cada tipo de dica do jogo tem sua página à esquerda: feitiços, itens, jogadores, criaturas e mais."
L["When to show them"] = "Quando mostrar"
L["What to show"] = "O que mostrar"
L["School colours"] = "Cores por escola"
L["Ocean"] = "Oceano"
L["Forest"] = "Floresta"
L["Ember"] = "Brasa"
L["Royal"] = "Real"
L["Sunset"] = "Pôr do sol"
L["Frost"] = "Gelo"
L["Sepia"] = "Sépia"
L["Neon"] = "Neon"
L["Colour-blind friendly"] = "Adaptado para daltônicos"
L["Sample Sword"] = "Espada de exemplo"
L["Binds when picked up"] = "Vinculado ao ser coletado"
L["One-Hand Sword"] = "Espada de uma mão"
L["+8 Stamina"] = "+8 Vigor"
L["+12 Spell Damage"] = "+12 Dano mágico"
L["Requires level 40"] = "Requer nível 40"
L["Player Name"] = "Nome do jogador"
L["<Guild Name>"] = "<Nome da guilda>"
L["Level 40 Human Mage"] = "Mago Humano de nível 40"
L["PvP"] = "JxJ"
L["Creature Name"] = "Nome da criatura"
L["<Trainer>"] = "<Instrutor>"
L["Level 40 (Elite)"] = "Nível 40 (Elite)"
L["Buff Name"] = "Nome do bônus"
L["Magic"] = "Magia"
L["Increases your Stamina by 30."] = "Aumenta em 30 o seu Vigor."
L["5 min remaining"] = "5 min restantes"
L["Copper Vein"] = "Veio de Cobre"
L["Mining"] = "Mineração"
L["Requires Mining (1)"] = "Requer Mineração (1)"
L["Sample Currency"] = "Moeda de exemplo"
L["Earned by completing sample activities."] = "Obtida ao concluir atividades de exemplo."
L["Total: 1,200"] = "Total: 1.200"
L["Sample Quest"] = "Missão de exemplo"
L["Slay 10 wolves."] = "Mate 10 lobos."
L["Wolves slain: 4/10"] = "Lobos mortos: 4/10"
L["Sample Mount"] = "Montaria de exemplo"
L["Summons and dismisses a rideable mount."] = "Evoca ou dispensa uma montaria."
L["Collected"] = "Coletado"
L["Button tooltip"] = "Dica de um botão"
L["A short description of what it does."] = "Uma breve descrição do que faz."
L["Better Tooltip Forever: %s"] = "Better Tooltip Forever: %s"
L["enabled"] = "ativado"
L["disabled"] = "desativado"
L["Unknown spell: %s"] = "Feitiço desconhecido: %s"
L["No data for spell %d"] = "Sem dados para o feitiço %d"
L["Commands: /btf (options), /btf <page>, /btf on|off, /btf role <role>, /btf pretty on|off, /btf reset, /btf lookup <id|name>, /btf verify <id>, /btf stats"] = "Comandos: /btf (opções), /btf <página>, /btf on|off, /btf role <função>, /btf pretty on|off, /btf reset, /btf lookup <id|nome>, /btf verify <id>, /btf stats"

-- Diagnostic messages and role names
L["unavailable"] = "indisponível"
L["Better Tooltip Forever %s, spell data from game build %s"] = "Better Tooltip Forever %s, dados de feitiços da versão %s"
L["class %s  level %d  role %s"] = "classe %s  nível %d  função %s"
L["healing %s  melee AP %s  ranged AP %s  physical mult %.2f"] = "cura %s  poder de ataque corpo a corpo %s  à distância %s  multiplicador físico %.2f"
L["school %d: spell power %s  crit %s"] = "escola %d: poder mágico %s  crítico %s"
L["talent modifiers: %d   damage/healing multipliers: %d"] = "modificadores de talentos: %d   multiplicadores de dano e cura: %d"
L["Game description: %s"] = "Descrição do jogo: %s"
L["TooltipDataProcessor is not available on this client: spell details are disabled."] = "TooltipDataProcessor está indisponível neste cliente. Os detalhes dos feitiços estão desativados."
L["auto"] = "automática"
L["caster"] = "lançador de feitiços"
L["healer"] = "curador"
L["tank"] = "tanque"
L["melee"] = "corpo a corpo"
L["ranged"] = "à distância"
L["all"] = "todas"

-- The words of a damage amount in a spell description (see Locales/enUS.lua), as ptBR writes them: the school follows
-- the word ("30 de dano de Fogo", "de dano Sagrado").
DT.damageText = {
    damage = "dano",
    before = {},
    after = { ["físico"] = 1, sangramento = 1, sagrado = 2, fogo = 4, natureza = 8, gelo = 16, fogofrio = 20,
              sombra = 32, sombrio = 32, arcano = 64 },
    fillers = { de = true, pontos = true, ponto = true, adicional = true, adicionais = true, extra = true,
                como = true, mais = true },
    more = { adicional = true, adicionais = true, extra = true, mais = true },
    weapon = {},
    linking = { de = true, da = true, ["do"] = true, adicional = true, extra = true, ["mágico"] = true },
    abbreviations = {},
    ranges = { [" a "] = true, ["-"] = true, [" - "] = true, [" e "] = "entre " },
    weaponPlus = { "dano da arma mais ", "dano de arma mais ", "dano normal mais ", "dano da arma e ", "% de dano mais ",
                   "dano da sua arma mais ", "% do dano mais ", "da arma corpo a corpo mais " },
    weaponShare = { " do dano da arma", " do dano da sua arma", " do dano normal", " do dano mais " },
    either = { ou = true },
    again = {},
}

-- How consumables word an effect in their "Use:" line (see Locales/enUS.lua), as ptBR words them in the Forever data
-- (build 1.60.1.71139). Each is read with and without its final period.
DT.itemWordings = {}
local function use(sentence, stat)
    table.insert(DT.itemWordings, { sentence .. ".", stat })
    table.insert(DT.itemWordings, { sentence, stat })
end
use("Aumenta em %d o Poder de Ataque", "ATTACK_POWER")
use("Aumenta em %d a Armadura", "ARMOR")
use("Aumenta a armadura em %d", "ARMOR")
use("Aumenta em até %d o dano mágico", "SPELL_DAMAGE")
use("Aumenta em %d o dano mágico", "SPELL_DAMAGE")
use("Aumenta em até %d a dano causado com feitiços", "SPELL_DAMAGE")     -- "a dano": the client's own text
use("Aumenta em %d a cura por feitiço", "SPELL_HEALING")
use("Aumenta em até %d a cura realizada por feitiços mágicos", "SPELL_HEALING")
use("Aumenta em %d a Defesa", "DEFENSE")
for _, stat in ipairs({ { "a", "Força", "STRENGTH" }, { "a", "Agilidade", "AGILITY" }, { "o", "Vigor", "STAMINA" },
                        { "o", "Intelecto", "INTELLECT" }, { "o", "Espírito", "SPIRIT" } }) do
    local article, name = stat[1], stat[2]
    use("Aumenta em %d " .. article .. " " .. name, stat[3])
    use("Aumenta em %d " .. article .. " " .. (article == "a" and "sua " or "seu ") .. name, stat[3])
    use("Quando consumido, aumenta em %d " .. article .. " " .. name, stat[3])
end

-- spells and effects, shields and critical strikes, as flasks and potions word them
use("Aumenta em até %d o dano causado por efeitos e feitiços mágicos", "SPELL_DAMAGE")
for _, form in ipairs({ "Aumenta em %d%% a chance de realizar acertos críticos.", "Aumenta em %d%% a chance de realizar acertos críticos" }) do
    table.insert(DT.itemWordings, { form, "CRIT_PERCENT" })
end

-- The only clauses a "Use:" line may carry after a known sentence (see ItemStats.lua), lower case.
local UNIT = "%d+[%.,]?%d* [^%d%s%.,;:]+"
DT.durationTails = { "por " .. UNIT, "dura " .. UNIT, "o efeito dura " .. UNIT, "ao ser consumido" }

-- Item texts about creature types that the client has no format string for (see ItemStats.lua), as ptBR words them
-- in the Forever data (build 1.60.1.71139). The names shown are the client's own (ITEM_MOD_*_SHORT). A text whose short
-- line would need a name or a condition worded by the addon is not listed: it stays as the game writes it.
DT.creatureWordings = {
    { "+%d de Poder de Ataque contra Mortos-vivos.", { "ATTACK_POWER_VS_UNDEAD" } },
    { "Aumenta em até %d a cura e o dano mágico. Concede mais %d de dano mágico contra demônios.",
      { "SPELL_POWER", "SPELL_DAMAGE_VS_DEMON" } },
}
local function wording(sentence, stat)
    table.insert(DT.creatureWordings, { sentence, { stat } })
end
-- attack power and spell damage consumables against one creature type
wording("Aumenta em %d o Poder de Ataque contra Demônios.",
    "ATTACK_POWER_VS_DEMON")
wording("Aumenta em %d o poder de ataque contra Feras.",
    "ATTACK_POWER_VS_BEAST")
wording("Aumenta em %d o dano mágico contra Elementais.",
    "SPELL_DAMAGE_VS_ELEMENTAL")
-- set bonuses "when fighting"
for _, c in ipairs({ { "Elementais", "ELEMENTAL" }, { "Demônios", "DEMON" }, { "Mortos-vivos", "UNDEAD" } }) do
    wording("Aumenta em até %d o dano causado por seus feitiços e efeitos ao lutar contra " .. c[1] .. ".",
        "SPELL_DAMAGE_VS_" .. c[2])
end
