-- Localized addon labels and patterns for the client's tooltip text.
local _, DT = ...
if (GetLocale and GetLocale() or "enUS") ~= "ruRU" then return end
local L = DT.localeText

L["Base Damage"] = "Базовый урон"
L["Base Healing"] = "Базовое исцеление"
L["Base Absorb"] = "Базовое поглощение"
L["Base Damage per Tick"] = "Базовый урон за такт"
L["Base Damage per Hit"] = "Базовый урон за удар"
L["Base Healing per Tick"] = "Базовое исцеление за такт"
L["Weapon Damage"] = "Урон оружия"
L["of Spell Damage"] = "от урона заклинаний"
L["of Spell Healing"] = "от силы исцеления"
L["of Attack Power"] = "от силы атаки"
L["of Ranged Attack Power"] = "от силы атаки дальнего боя"
L["Coefficient unknown"] = "Коэффициент неизвестен"
L["community estimate"] = "оценка сообщества"
L["Damage cap"] = "Предел урона"
L["%d%% of the damage stored per combo point"] = "%d%% накопленного урона за прием в серии"
L["per existing stack"] = "за каждый имеющийся эффект"
L["does not scale"] = "не зависит от характеристик"
L["Per 10 Spell Damage"] = "За каждые 10 урона заклинаний"
L["Per 10 Spell Healing"] = "За каждые 10 силы исцеления"
L["+%s damage"] = "+%s к урону"
L["+%s healing"] = "+%s к исцелению"
L["+%s per tick (+%s in total)"] = "+%s за такт (+%s всего)"
L["Total"] = "Всего"
L["Per jump"] = "За каждый переход"
L["Total over %s sec"] = "Всего за %s сек."
L["avg"] = "сред."
L["Combo points"] = "Приемы в серии"
L["per combo point"] = "за прием в серии"
L["%d targets"] = "целей: %d"
L["Per Tick"] = "За такт"
L["every %s sec"] = "каждые %s сек."
L["%d ticks"] = "тактов: %d"
L["%d hits"] = "ударов: %d"
L["per hit"] = "за удар"
L["DPS"] = "УВС"
L["HPS"] = "ИВС"
L["over %s sec cast"] = "за %s сек. произнесения"
L["over %s sec duration"] = "за %s сек. действия"
L["over %s sec cooldown"] = "за %s сек. восстановления"
L["over %s sec channel"] = "за %s сек. поддержания"
L["per %s sec swing"] = "за удар (%s сек.)"
L["Crit"] = "Крит."
L["for"] = ":"
L["Efficiency"] = "Эффективность"
L["damage per mana"] = "урона на ед. маны"
L["healing per mana"] = "исцеления на ед. маны"
L["damage per energy"] = "урона на ед. энергии"
L["Attack"] = "Атака"
L["weapon"] = "оружие"
L["speed"] = "скорость"
L["Extra over a normal swing"] = "Сверх обычного удара"
L["Talents"] = "Таланты"
L["Hold %s for details"] = "Удерживайте %s, чтобы увидеть подробности"
L["Shift"] = "Shift"
L["Ctrl"] = "Ctrl"
L["Alt"] = "Alt"
L["Never"] = "Никогда"
L["Classic"] = "Классическая"
L["Pastel"] = "Пастельная"
L["Monochrome"] = "Монохромная"
L["High contrast"] = "Высокий контраст"
L["Default"] = "По умолчанию"
L["Better Tooltip Forever"] = "Better Tooltip Forever"
L["Text theme"] = "Тема текста"
L["Font"] = "Шрифт"
L["Name talents that raise a value"] = "Называть таланты, повышающие значение"
L["Example"] = "Пример"
L["General"] = "Общие"
L["data from build"] = "данные сборки"
L["Show details while holding"] = "Подробности при удержании"
L["Always show details (no key needed)"] = "Всегда показывать подробности (без клавиши)"
L["Separate details box"] = "Отдельное окно подробностей"
L["A box beside the tooltip for the details. Auto: only when another tooltip addon hides them."] = "Окно с подробностями рядом с подсказкой. Авто: только когда другой аддон подсказок скрывает их."
L["Auto"] = "Авто"                                       -- the client's SELF_CAST_AUTO
L["Always"] = "Всегда"                                   -- the client's ALWAYS
L["Show the \"Hold key for details\" hint"] = "Показывать подсказку «Удерживайте клавишу»"
L["Show a \"+\" icon when details are available"] = "Показывать «+», когда есть подробности"
L["Show the game's own tooltip while holding"] = "Стандартная подсказка при удержании"
L["Show the spell ID"] = "Показывать ID заклинания"
L["Show the spell school"] = "Показывать школу магии заклинания"
L["Spell ID"] = "ID заклинания"
L["Reset to defaults"] = "Сбросить настройки"
L["Title size"] = "Размер заголовка"
L["Line"] = "Линия"
L["Thick line"] = "Толстая линия"
L["Double line"] = "Двойная линия"
L["Fading line"] = "Тающая линия"
L["Gold line"] = "Золотая линия"
L["Space"] = "Отступ"
L["None"] = "Нет"
L["One sentence per line"] = "Каждое предложение с новой строки"
L["Tooltips"] = "Подсказки"
L["Spells"] = "Заклинания"
L["Items"] = "Предметы"
L["Players"] = "Игроки"
L["NPCs"] = "НИП"
L["Buffs"] = "Эффекты"
L["World objects"] = "Объекты мира"
L["Currencies"] = "Валюты"
L["Quests"] = "Задания"
L["Collections"] = "Коллекции"
L["Other"] = "Прочее"
L["Spell details"] = "Подробности заклинаний"
L["Spells and abilities"] = "Заклинания и способности"
L["Items and gear"] = "Предметы и экипировка"
L["NPCs and creatures"] = "Персонажи и существа"
L["Buffs and debuffs"] = "Положительные и отрицательные эффекты"
L["Quests and achievements"] = "Задания и достижения"
L["Mounts, pets and toys"] = "Транспорт, питомцы и игрушки"
L["Everything else"] = "Все остальное"
L["Spell book, action bars, pet bar, trainers, talents and links in chat."] = "Книга заклинаний, панели команд, панель питомца, учителя, таланты и ссылки в чате."
L["Bags, equipment, vendors, loot, links and the comparison with what you wear."] = "Сумки, экипировка, торговцы, добыча, ссылки и сравнение с надетым."
L["Other players and yourself, in the world and in unit frames."] = "Другие игроки и вы сами, в мире и на рамках персонажей."
L["Friendly and hostile creatures, pets, totems and corpses."] = "Дружественные и враждебные существа, питомцы, тотемы и трупы."
L["The effects on you and on other units."] = "Эффекты на вас и на других персонажах."
L["Ore, herbs, chests, signs, mailboxes and anything else you can click in the world."] = "Руда, травы, сундуки, указатели, почтовые ящики и все остальное, на что можно щелкнуть в мире."
L["Currency and token tooltips."] = "Подсказки валют и жетонов."
L["Quest objectives, party progress and achievements."] = "Цели заданий, успехи группы и достижения."
L["Mounts, companions, battle pets and toys."] = "Транспорт, спутники, боевые питомцы и игрушки."
L["Every other tooltip: buttons, menus, the minimap, instance locks and the ones other addons make."] = "Все прочие подсказки: кнопки, меню, мини-карта, сохранения подземелий и подсказки других модификаций."
L["Restyle these tooltips"] = "Изменять вид этих подсказок"
L["Text"] = "Текст"
L["Text size"] = "Размер текста"
L["Separator under the title"] = "Разделитель под заголовком"
L["Style"] = "Стиль"
L["Size"] = "Размер"
L["Description"] = "Описание"
L["Stats"] = "Характеристики"
L["Position"] = "Положение"
L["Reset these options"] = "Сбросить эти настройки"
L["Use this look everywhere"] = "Этот вид для всех подсказок"
L["Reset everything to defaults"] = "Сбросить все настройки"
L["Enable Better Tooltip Forever"] = "Включить Better Tooltip Forever"
L["Colour theme"] = "Цветовая тема"
L["Modules"] = "Модули"
L["Open options"] = "Открыть настройки"
L["Item stat summary"] = "Краткие характеристики предметов"
L["Spell scaling breakdown"] = "Разбор масштабирования заклинаний"
L["The numbers added under spells and abilities: coefficients, totals, DPS, crit and more."] = "Числа под заклинаниями и способностями: коэффициенты, суммы, УВС, критические удары и другое."
L["The spell scaling module is off."] = "Модуль разбора заклинаний выключен."
L["Item stat scaling"] = "Масштабирование характеристик предметов"
L["Item details"] = "Подробности предметов"
L["What an item's stats are worth to your class: attack power, critical strike, health, mana and more."] = "Что дают характеристики предмета вашему классу: сила атаки, критический удар, здоровье, мана и другое."
L["Shown under an item while the detail key chosen in Spell details is held."] = "Показывается под предметом, пока удерживается клавиша, выбранная в подробностях заклинаний."
L["Count talents, racial traits and buffs"] = "Учитывать таланты, расовые способности и положительные эффекты"
L["Show every form the druid knows"] = "Показывать все известные друиду облики"
L["The item scaling module is off."] = "Модуль масштабирования предметов выключен."
L["Behaviour"] = "Поведение"
L["Hide the tooltip at the mouse at once (no fade out)"] = "Сразу скрывать подсказку у курсора (без затухания)"
L["Show next to the mouse cursor"] = "Показывать рядом с курсором"
L["Shorten item stat lines"] = "Сокращать строки характеристик предметов"
L["Long bonus sentences become short stat lines, like +30 Shadow Damage."] = "Длинные описания бонусов становятся короткими строками, например +30 Урон от темной магии."
L["Colour of shortened lines"] = "Цвет сокращенных строк"
L["Addon colours"] = "Цвета модификации"
L["Game's original colour (green)"] = "Исходный цвет игры (зеленый)"
L["Details of your own buffs use the spell detail settings."] = "Подробности ваших эффектов используют настройки подробностей заклинаний."
L["The numbers behind a spell: total, DPS, coefficient, crit and more, from the game's own data."] = "Числа, стоящие за заклинанием: сумма, УВС, коэффициент, критический удар и другое по данным самой игры."
L["Every kind of tooltip in the game has its own page on the left: spells, items, players, creatures and more."] = "У каждого вида подсказок есть своя страница слева: заклинания, предметы, игроки, существа и другое."
L["When to show them"] = "Когда показывать"
L["What to show"] = "Что показывать"
L["School colours"] = "Цвета школ магии"
L["Ocean"] = "Океан"
L["Forest"] = "Лес"
L["Ember"] = "Угли"
L["Royal"] = "Королевская"
L["Sunset"] = "Закат"
L["Frost"] = "Изморозь"
L["Sepia"] = "Сепия"
L["Neon"] = "Неон"
L["Colour-blind friendly"] = "Для дальтоников"
L["Sample Sword"] = "Образец меча"
L["Binds when picked up"] = "Персональный при получении"
L["One-Hand Sword"] = "Одноручный меч"
L["+8 Stamina"] = "+8 к выносливости"
L["+12 Spell Damage"] = "+12 Урон от заклинаний"
L["Requires level 40"] = "Требуется уровень: 40"
L["Player Name"] = "Имя игрока"
L["<Guild Name>"] = "<Название гильдии>"
L["Level 40 Human Mage"] = "Человек-маг 40-го уровня"
L["PvP"] = "PvP"
L["Creature Name"] = "Имя существа"
L["<Trainer>"] = "<Учитель>"
L["Level 40 (Elite)"] = "40-й уровень (элита)"
L["Buff Name"] = "Название эффекта"
L["Magic"] = "Магия"
L["Increases your Stamina by 30."] = "Повышает выносливость на 30."
L["5 min remaining"] = "Осталось 5 мин."
L["Copper Vein"] = "Медная жила"
L["Mining"] = "Горное дело"
L["Requires Mining (1)"] = "Требуется: горное дело (1)"
L["Sample Currency"] = "Образец валюты"
L["Earned by completing sample activities."] = "Выдается за выполнение примерных занятий."
L["Total: 1,200"] = "Всего: 1 200"
L["Sample Quest"] = "Образец задания"
L["Slay 10 wolves."] = "Убейте 10 волков."
L["Wolves slain: 4/10"] = "Убито волков: 4/10"
L["Sample Mount"] = "Образец транспорта"
L["Summons and dismisses a rideable mount."] = "Призывает или отпускает средство передвижения."
L["Collected"] = "В коллекции"
L["Button tooltip"] = "Подсказка кнопки"
L["A short description of what it does."] = "Краткое описание действия."
L["Better Tooltip Forever: %s"] = "Better Tooltip Forever: %s"
L["enabled"] = "включено"
L["disabled"] = "выключено"
L["Unknown spell: %s"] = "Неизвестное заклинание: %s"
L["No data for spell %d"] = "Нет данных о заклинании %d"
L["Commands: /btf (options), /btf <page>, /btf on|off, /btf role <role>, /btf pretty on|off, /btf reset, /btf lookup <id|name>, /btf verify <id>, /btf stats"] = "Команды: /btf (настройки), /btf <страница>, /btf on|off, /btf role <роль>, /btf pretty on|off, /btf reset, /btf lookup <id|название>, /btf verify <id>, /btf stats"

-- Diagnostic messages and role names
L["unavailable"] = "недоступно"
L["Better Tooltip Forever %s, spell data from game build %s"] = "Better Tooltip Forever %s, данные заклинаний из сборки %s"
L["class %s  level %d  role %s"] = "класс %s  уровень %d  роль %s"
L["healing %s  melee AP %s  ranged AP %s  physical mult %.2f"] = "исцеление %s  сила атаки в ближнем бою %s  в дальнем бою %s  множитель физического урона %.2f"
L["school %d: spell power %s  crit %s"] = "школа %d: сила заклинаний %s  критический удар %s"
L["talent modifiers: %d   damage/healing multipliers: %d"] = "модификаторы талантов: %d   множители урона и исцеления: %d"
L["Game description: %s"] = "Описание в игре: %s"
L["TooltipDataProcessor is not available on this client: spell details are disabled."] = "В этом клиенте недоступен TooltipDataProcessor. Подробные сведения о заклинаниях отключены."
L["auto"] = "автоматически"
L["caster"] = "заклинатель"
L["healer"] = "лекарь"
L["tank"] = "танк"
L["melee"] = "ближний бой"
L["ranged"] = "дальний бой"
L["all"] = "все"

-- The words of a damage amount in a spell description (see Locales/enUS.lua), as ruRU writes them: "30 ед. урона от
-- огня", "урона от темной магии", "урона от сил природы", "ед. физического урона".
DT.damageText = {
    damage = "урона",
    damageForms = { ["урон"] = true },
    before = { ["физического"] = 1 },
    after = { ["кровотечения"] = 1, ["светлой"] = 2, ["света"] = 2, ["Света"] = 2, ["огня"] = 4, ["природы"] = 8,
              ["льда"] = 16, ["ледяного"] = 20, ["темной"] = 32, ["тьмы"] = 32, ["Тьмы"] = 32, ["тайной"] = 64 },
    fillers = { ["ед."] = true, ["дополнительного"] = true, ["дополнительно"] = true, ["еще"] = true,
                ["ещё"] = true, ["больше"] = true },
    more = { ["дополнительного"] = true, ["дополнительно"] = true, ["еще"] = true, ["ещё"] = true, ["больше"] = true },
    weapon = {},
    linking = { ["от"] = true, ["магии"] = true, ["сил"] = true },
    abbreviations = { ["ед."] = true },
    ranges = { [" до "] = true, ["-"] = true, [" - "] = true, [" – "] = true },
    weaponPlus = { "урон от оружия плюс ", "урона от оружия плюс ", "урона оружия плюс ", "урон от оружия и еще ",
                   "урона от оружия и еще ", "от оружия ближнего боя плюс ", "от оружия ближнего боя и еще ",
                   "% урона плюс ", "% урона и еще ", "обычного урона плюс " },
    weaponShare = { " обычного урона" },
    percentAfter = { "на " },
    either = { ["или"] = true },
    again = {},
}

-- How consumables word an effect in their "Use:" line (see Locales/enUS.lua), as ruRU words them in the Forever data
-- (build 1.60.1.71139). "ед." (units) belongs to the sentence, so the form that has it is read first; without that
-- order it would be left behind the short line as a loose word.
DT.itemWordings = {}
local function use(sentence, stat)
    for _, form in ipairs({ sentence .. " ед.", sentence .. " ед", sentence .. ".", sentence }) do
        table.insert(DT.itemWordings, { form, stat })
    end
end
use("Увеличивает силу атаки на %d", "ATTACK_POWER")
use("Увеличение силы вашей атаки на %d", "ATTACK_POWER")
use("Повышает силу атаки на %d", "ATTACK_POWER")
use("Усиление брони на %d", "ARMOR")
use("Укрепляет броню на %d", "ARMOR")
use("Увеличивает урон от заклинаний на %d", "SPELL_DAMAGE")
use("Увеличение урона от заклинаний до %d", "SPELL_DAMAGE")
use("Увеличивает урон от заклинаний максимум на %d", "SPELL_DAMAGE")
use("Увеличение урона от заклинаний не более чем на %d", "SPELL_DAMAGE")
use("Увеличивает силу исцеления заклинаний на %d", "SPELL_HEALING")
use("Увеличение эффекта исцеления от заклинаний не более чем на %d", "SPELL_HEALING")
use("Увеличение рейтинга защиты на %d", "DEFENSE")
for _, stat in ipairs({ { "силы", "силу", "STRENGTH" }, { "ловкости", "ловкость", "AGILITY" },
                        { "выносливости", "выносливость", "STAMINA" }, { "интеллекта", "интеллект", "INTELLECT" },
                        { "духа", "дух", "SPIRIT" } }) do
    use("Повышение " .. stat[1] .. " на %d", stat[3])
    use("Увеличение " .. stat[1] .. " на %d", stat[3])
    use("Повышает " .. stat[2] .. " на %d", stat[3])
end
use("Поднятие духа на %d", "SPIRIT")

-- spells and effects, shields and critical strikes, as flasks and potions word them
use("Увеличивает объем исцеления от магических заклинаний и эффектов максимум на %d", "SPELL_HEALING")
use("Увеличение целительного воздействия магических заклинаний и эффектов не более чем на %d", "SPELL_HEALING")
use("Увеличивает урон и силу исцеления магических эффектов и заклинаний максимум на %d", "SPELL_POWER")
use("Увеличивает урон и силу исцеления от магических заклинаний и эффектов максимум на %d", "SPELL_POWER")
use("Увеличение урона и эффекта исцеляющих заклинаний на %d", "SPELL_POWER")
use("Увеличивает урон, наносимый магическими заклинаниями и эффектами максимум на %d", "SPELL_DAMAGE")
use("Увеличивает урон, наносимый магическими заклинаниями и эффектами, максимум на %d", "SPELL_DAMAGE")
use("Увеличивает показатель блокирования вашего щита на %d", "BLOCK_VALUE")
use("Увеличение рейтинга блокирования щита на %d", "BLOCK_VALUE")
for _, form in ipairs({ "Повышает вероятность критического удара на %d%%.", "Повышает вероятность критического удара на %d%%" }) do
    table.insert(DT.itemWordings, { form, "CRIT_PERCENT" })
end

-- The only clauses a "Use:" line may carry after a known sentence (see ItemStats.lua), lower case.
local UNIT = "%d+[%.,]?%d* [^%d%s%.,;:]+"
DT.durationTails = { "на " .. UNIT, "в течение " .. UNIT .. "%. после употребления", "в течение " .. UNIT,
                     "при применении", "при использовании", "эффект длится " .. UNIT, "время действия – " .. UNIT,
                     "длительность – " .. UNIT }

-- Item texts about creature types that the client has no format string for (see ItemStats.lua), as ruRU words them
-- in the Forever data (build 1.60.1.71139). The names shown are the client's own (ITEM_MOD_*_SHORT). A text whose short
-- line would need a name or a condition worded by the addon is not listed: it stays as the game writes it.
DT.creatureWordings = {
    { "+%d к силе атаки против нежити.", { "ATTACK_POWER_VS_UNDEAD" } },
    { "Увеличивает урон от заклинаний и силу исцеления максимум на %d ед. Урон от заклинаний увеличивается еще на %d ед. против демонов.",
      { "SPELL_POWER", "SPELL_DAMAGE_VS_DEMON" } },
}
local function wording(sentence, stat)
    table.insert(DT.creatureWordings, { sentence, { stat } })
end
-- attack power and spell damage consumables against one creature type
wording("Увеличивает силу атаки против демонов на %d.",
    "ATTACK_POWER_VS_DEMON")
wording("Увеличивает силу атаки против зверей на %d.",
    "ATTACK_POWER_VS_BEAST")
wording("Увеличивает урон от заклинаний против элементалей на %d.",
    "SPELL_DAMAGE_VS_ELEMENTAL")
-- set bonuses "when fighting"
for _, c in ipairs({ { "элементалей", "ELEMENTAL" }, { "демонов", "DEMON" }, { "нежити", "UNDEAD" } }) do
    wording("Увеличивает урон от заклинаний и эффектов максимум на %d ед. против " .. c[1] .. ".",
        "SPELL_DAMAGE_VS_" .. c[2])
end
