-- =========================================================================
-- RainonUI / Options: окно настроек в новом стиле Midnight
-- (DefaultPanelFlatTemplate + боковые вкладки LargeSideTabButtonTemplate,
-- как у панели жилья / журнала заданий в 12.0).
-- Вкладка 1 — «Скрипты» (скрытие интерфейса), вкладка 2 — «Инструменты».
-- =========================================================================

local _, ns = ...

local COLOR = {
    PALADIN = "F48CBA", EVOKER = "33937F", DEATHKNIGHT = "C41E3A",
    WARLOCK = "8788EE", MONK = "00FF98", ROGUE = "FFF468",
    DRUID = "FF7C0A", MAGE = "3FC7EB", SHAMAN = "0070DD",
}
local C = ns.C

-- Подтверждение для кнопки «вернуть весь скрытый интерфейс» (защита от дурака).
StaticPopupDialogs["RAINONUI_RESET_HIDE"] = {
    text = "Вернуть весь скрытый интерфейс: снять ВСЕ галочки скрытия в RainonUI" ..
        " и перезагрузить интерфейс?",
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        if ns.db and ns.db.hide then
            for k in pairs(ns.db.hide) do ns.db.hide[k] = false end
        end
        ReloadUI()
    end,
    timeout = 0, whileDead = 1, hideOnEscape = 1, showAlert = 1,
}

local HIDE_OPTIONS = {
    { header = "Рамка игрока", spoiler = true, collapsed = true },
    { key = "holypower",   name = C(COLOR.PALADIN, "Сила света"),          desc = C(COLOR.PALADIN, "Паладин") },
    { key = "essence",     name = C(COLOR.EVOKER, "Заряды сущности"),      desc = C(COLOR.EVOKER, "Пробудитель") },
    { key = "runeframe",   name = C(COLOR.DEATHKNIGHT, "Сила Рун"),        desc = C(COLOR.DEATHKNIGHT, "Рыцарь Смерти") },
    { key = "warlockpower", name = C(COLOR.WARLOCK, "Осколки душ"),        desc = C(COLOR.WARLOCK, "Чернокнижник") },
    { key = "stagger",     name = C(COLOR.MONK, "Пошатывание"),            desc = C(COLOR.MONK, "Монах") },
    { key = "monkbar",     name = C(COLOR.MONK, "Энергия ци"),             desc = C(COLOR.MONK, "Монах") },
    { key = "rogcombo",    name = C(COLOR.ROGUE, "Серия приёмов"),         desc = C(COLOR.ROGUE, "Разбойник") },
    { key = "drucombo",    name = C(COLOR.DRUID, "Серия приёмов"),         desc = C(COLOR.DRUID, "Друид") },
    { key = "arcanemage",  name = C(COLOR.MAGE, "Чародейские заряды"),     desc = C(COLOR.MAGE, "Маг") },
    { key = "combattext",  name = "Текст боя",
      desc = "Исцеление, урон, блокирование и прочие события на личном фрейме." },
    { key = "totempanel",  name = "Панель тотемов",
      desc = "Панель находится под рамкой игрока. " .. C(COLOR.PALADIN, "Паладин") ..
             " - Освящение, " .. C(COLOR.DRUID, "Друид") .. " - Период цветения, " ..
             C(COLOR.SHAMAN, "Шаман") .. " - Тотемы, " .. C(COLOR.MONK, "Монах") ..
             " - Призыв Сюэня, Белого Тигра." },
    { key = "castbar",     name = "Полоса заклинаний",
      desc = "Личная полоса заклинаний игрока." },

    { header = "Индикатор личного ресурса", spoiler = true, collapsed = true },
    { key = "holypowerbar",    name = C(COLOR.PALADIN, "Сила света"),      desc = C(COLOR.PALADIN, "Паладин") },
    { key = "essencebar",      name = C(COLOR.EVOKER, "Заряды сущности"),  desc = C(COLOR.EVOKER, "Пробудитель") },
    { key = "runeframebar",    name = C(COLOR.DEATHKNIGHT, "Сила Рун"),    desc = C(COLOR.DEATHKNIGHT, "Рыцарь Смерти") },
    { key = "warlockpowerbar", name = C(COLOR.WARLOCK, "Осколки душ"),     desc = C(COLOR.WARLOCK, "Чернокнижник") },
    { key = "monkpersonalbar", name = C(COLOR.MONK, "Энергия ци"),         desc = C(COLOR.MONK, "Монах") },
    { key = "rogcombobar",     name = C(COLOR.ROGUE, "Серия приёмов"),     desc = C(COLOR.ROGUE, "Разбойник") },
    { key = "drucombobar",     name = C(COLOR.DRUID, "Серия приёмов"),     desc = C(COLOR.DRUID, "Друид") },
    { key = "arcanemagebar",   name = C(COLOR.MAGE, "Чародейские заряды"), desc = C(COLOR.MAGE, "Маг") },

    { header = "Разное" },
    { key = "targetspellbar",  name = "Полоса заклинаний цели",
      desc = "Полоса заклинаний цели." },
    { key = "blizzdbm",        name = "Босс сообщения на экране",
      desc = "Blizzard оповещения о способностях босса." },
    { key = "raidwarning",     name = "Рейдовые объявления",
      desc = "Скрывает крупный текст-предупреждение по центру экрана (Raid Warning). " ..
             "Строка объявления в чате остаётся." },
    { key = "talkinghead",     name = "Говорящая голова",
      desc = "Окно с говорящим персонажем и репликами." },
    { key = "actionbutton",    name = "Обводка кнопки действия",
      desc = "Кнопка, которая появляется на боссах." },
    { key = "zonebutton",      name = "Обводка кнопки зоны",
      desc = "Кнопка гарнизона и т.д." },
    { key = "expbar",          name = "Полоса опыта, репутации и т.д.",
      desc = "Отключает полосу опыта, репутации и чести." },
    { key = "bags",            name = "Сумки",
      desc = "Панель сумок рядом с микроменю." },
    { key = "raidmanager",     name = "Управление рейдом",
      desc = "Полоска с выпадающим окошком меток слева на экране, появляется в группе или рейде." },
    { key = "expansionbutton", name = "Кнопка у миникарты",
      desc = "Кнопка ковенанта, гарнизона и т.д. на миникарте." },
    { key = "durability",      name = "Состояние брони",
      desc = "Иконка, напоминающая о ремонте." },
    { key = "vehicle",         name = "Панель транспорта",
      desc = "Иконка транспорта, на котором есть дополнительные места для пассажиров." },
    { key = "__alwaysCompare", name = "Не сравнивать предметы в подсказках",
      desc = "Отключает авто-сравнение предметов в подсказках " ..
             "(/console alwaysCompareItems 0). Снятие галки возвращает сравнение." },

    { header = "Особые" },
    { key = "event",      name = "События",
      desc = "Виджет событий по центру экрана: «Название подземелья» на старте ключа, фазы сценариев и аналогичные события." },
    { key = "dailyquest", name = "Задачи",
      desc = "Виджет по центру экрана, когда вы получаете «Локальное задание» и аналогичные события." },
    { key = "factiontoast", name = "Открытие фракции",
      desc = "Плашка открытия основной фракции («Preyhunter's Journey» / «Путь открыт») — MajorFactionUnlockToast." },
    { key = "lootHide",   name = "Лут по центру",
      desc = "Персональный список добычи по центру экрана." },
    { key = "ZoneHide",   name = "Название зоны",
      desc = "Текст с названием зоны по центру экрана." },
    { key = "bossbanner", name = "Баннер боссов",
      desc = "Баннер «X повержен» и «Подземелье пройдено» (BossBanner). Скрытие требует /reload после включения." },
}

-- Карта ключ -> человеческое название (для крестиков режима настройки в
-- HideUI, чтобы подпись совпадала с названием в меню).
ns.HideNames = {}
for _, o in ipairs(HIDE_OPTIONS) do
    if o.key and o.key ~= "__setup" and o.name then
        ns.HideNames[o.key] = o.name
    end
end

-- Два заголовка (как во вкладке «Звуки»):
--  • «Не требуют аддона» — триггерятся локальными игровыми событиями, работают
--    у любого игрока сами по себе.
--  • «Требуют RainonUI» — реагируют на КАСТ другого игрока; в 12.0 чужой каст
--    напрямую не поймать, поэтому нужна синхронизация аддон-сообщениями
--    (наш аддон или Northern Sky RT) — см. текст-описание под заголовком.
local TOOLS_OPTIONS = {
    { header = "Не требуют аддона" },
    { key = "breaktimer", name = "Перерыв",
      desc = "Большой стикер с таймером перерыва из DBM или BigWigs." },
    { key = "allready",   name = "Все готовы",
      desc = "Стикер «Все готовы» по завершении проверки готовности." },
    { key = "readybar",   name = "Полоса готовности", desc = "Полоса-таймер во время проверки готовности." },
    { key = "leader",     name = "Лидер группы",   desc = "Крупный текст, когда тебе передали лидерство." },
    { key = "combatdrop", name = "Выход из боя",   desc = "Текст «Бой спал» при выходе из боя в группе." },
    -- «Таймер боя» — в Архиве (1.5.0), см. Архив/CombatTimer.lua.
    { key = "invispotion", name = "Зелье невидимости",
      desc = "Иконка активного зелья невидимости с таймером." },
    { key = "engcloak", name = "Инженерный плащ", desc = "Кулдаун инженерного плаща." },
    { key = "mageeat",      name = "Кушай еду мага",
      desc = "Напоминание поесть еду мага, если здоровье ниже 60% в рейде." },
    -- «Бонусная добыча» и «Окно эпохального ключа» переехали во вкладку
    -- «Удобства» → «Общее» (галки-муверы, по умолчанию выкл).

    { header = "Требуют RainonUI" },
    { text = "В патче 12.1 вам требуется синхронизировать передачу сообщений" ..
             " между игроками с помощью аддонов, вы можете делать это с помощью" ..
             " моего аддона или использовать Northern Sky Raid Tools. Тогда вы" ..
             " будете получать сообщения от других игроков." },
    { key = "feast",      name = "Сытная еда",
      desc = "Стикер, когда в группе поставили пиршество.",
      tipLines = {
          { icon = 1053712, name = "Парад Луносвета" },
          { icon = 7150437, name = "Празднество Харандара" },
          { icon = 1053712, name = "Сытный парад Луносвета" },
          { icon = 4672193, name = "Сытное королевское жаркое" },
      } },
    { key = "food",       name = "Обычная еда",
      desc = "Стикер, когда в группе поставили обычную еду." },
    { key = "racechange", name = "Смена расы",
      desc = "Стикер, когда кто-то использует смену расы.",
      tipLines = {
          { icon = 2902390, name = "Атомный преобразователь" },
      } },
    { key = "repair",       name = "Ремонт",       desc = "Поставили ремонтного бота.",
      tipLines = {
          { icon = 1405803, name = "Автоматический молот" },
          { icon = 254097,  name = "Дживс" },
          { icon = 254109,  name = "Алгарийский ремонтный робот 11-О" },
      } },
    { key = "cauldron",     name = "Котёл",        desc = "Поставили котёл с зельями.",
      -- Доп. строки в подсказке: иконка + название котла (текущий контент).
      tipLines = {
          { icon = 133782,  name = "Мракозарный котел для зелий" },
          { icon = 1385153, name = "Котел для син'дорайских настоев" },
      } },
    { key = "mail",         name = "Почта",        desc = "Вызвали почтовый ящик.",
      tipLines = {
          { icon = 443375,  name = "Штемпельпупс-сигнал" },
          { icon = 7137506, name = "Межпространственный почтовый сигнал" },
          { icon = 1029578, name = "Охунский насест" },
          { icon = 463542,  name = "МЯЛЛ-И" },
      } },
    { key = "healthstones", name = "Камни здоровья", desc = "Чернокнижник создал круг камней здоровья. Не показывается, если у тебя уже 3 камня." },
    { key = "magetable",    name = "Стол мага",    desc = "Маг поставил стол с едой." },
    { key = "summon",       name = "Шкаф сумона",  desc = "Чернокнижник начал ритуал призыва." },
}

local FEATURES_OPTIONS = {
    { header = "Общее" },
    { key = "teleportPrompt", name = "Телепорты",
      desc = "Окно телепорта в подземелье при вступлении в группу Поиска групп:" ..
             " кнопка телепорта в один клик, если он изучен." },
    { key = "reloadMenuButton", name = "Кнопка перезагрузки",
      desc = "Добавляет кнопку «Перезагрузить UI» сверху игрового меню (Esc)." },
    -- Муверы окон Blizzard (ключи в ns.db.tools, а не features — обрабатываются
    -- особо в featuresPanel getValue/onToggle). По умолчанию выкл.
    { key = "bonusroll", name = "Бонусная добыча", tools = true,
      desc = "Перемещает окна бонусной добычи: бросок, выигранный предмет и выигранное золото (BonusRollFrame, BonusRollLootWonFrame, BonusRollMoneyWonFrame) — один общий бокс. Двигается и масштабируется в режиме редактирования; выключение вернёт стандартную позицию после /reload." },
    { key = "keystone", name = "Окно эпохального ключа", tools = true,
      desc = "Перемещает окно «Вставьте эпохальный ключ» (ChallengesKeystoneFrame). Двигается и масштабируется в режиме редактирования; выключение вернёт стандартную позицию после /reload." },
    { key = "alerts", name = "Оповещения (тосты)", tools = true,
      desc = "Перемещает всю стопку всплывающих оповещений (добыча, достижения, «Задача предприятия выполнена» и т. п.) — они все привязаны к общему контейнеру AlertFrame. Двигается и масштабируется в режиме редактирования; выключение вернёт стандартную позицию после /reload." },
    -- «Метка танка», «Воскрешение», «Изобилие» — кастомными секциями ниже.
}

-- -------------------------------------------------------------------------
-- Макросы паладина (вкладка «Макросы»). Игра до сих пор не даёт задавать ID
-- спеллов в макросах, поэтому нужны отдельные РУ/ЕУ версии с локализованными
-- именами. Префикс 1.x_RainonUI держит их в начале списка.
-- -------------------------------------------------------------------------
-- «?» (fileID 134400): с #showtooltip макрос сам подтянет иконку заклинания,
-- поэтому фиксированную иконку не задаём.
local MACRO_ICON = 134400
-- Иконка строки «Создать всё» — как у вкладки (класс-крест паладина)
local MACRO_ALL_ICON = "Interface\\Icons\\ClassIcon_Paladin"

-- Группы макросов паладина. icon — fileID или путь текстуры. Для каждого
-- варианта: label {ru/eu} на кнопке, desc — «принцип работы» (инфо-подсказка),
-- ru/eu — тело макроса (переносы строк — \n). Имена макросов назначаются при
-- сборке (см. macroPanel), поэтому здесь их нет.
local MACRO_GROUPS = {
    {
        title = "Общие",
        abilities = {
            {
                icon = 523893, name = "Укор",
                variants = {
                    { label = { ru = "Фокус", eu = "Focus" },
                      desc = "Сбить по фокусу.",
                      ru = "#showtooltip\n/cast [@focus,exists][@target] Укор",
                      eu = "#showtooltip\n/cast [@focus,exists][@target] Rebuke" },
                    { label = { ru = "Авто-кик", eu = "Auto-kick" },
                      desc = "Меняет цель и сбивает каст случайному кастеру. Затем возвращает цель.",
                      ru = "#showtooltip\n/cast [@focus,exists,nodead,harm] Укор\n/stopmacro [@focus,exists,nodead,harm]\n/focus target\n/cleartarget\n/targetenemy\n/cast Укор\n/target focus\n/clearfocus\n/startattack",
                      eu = "#showtooltip\n/cast [@focus,exists,nodead,harm] Rebuke\n/stopmacro [@focus,exists,nodead,harm]\n/focus target\n/cleartarget\n/targetenemy\n/cast Rebuke\n/target focus\n/clearfocus\n/startattack" },
                },
            },
            {
                icon = 135875, name = "Крылья + тринкет",
                variants = {
                    { label = { ru = "Крылья+тринкет", eu = "Wings+trinket" },
                      desc = "Одним нажатием — крылья (Гнев карателя, наступательный кулдаун) и верхний тринкет (слот 13). #showtooltip Гнев карателя фиксирует иконку/кулдаун крыльев на кнопке. Слот 13 = верхний аксессуар (14 был бы нижний).",
                      ru = "#showtooltip Гнев карателя\n/cast Гнев карателя\n/use 13",
                      eu = "#showtooltip Avenging Wrath\n/cast Avenging Wrath\n/use 13" },
                },
            },
            {
                icon = "Interface\\MacroFrame\\MacroFrame-Icon", name = "Пинг",
                variants = {
                    { label = { ru = "Пинг в себя", eu = "Ping self" },
                      desc = "Пингуем в себя.",
                      ru = "/отметка [@player] иду",
                      eu = "/отметка [@player] иду" },
                },
            },
            {
                icon = "Interface\\MacroFrame\\MacroFrame-Icon", name = "Зелья",
                variants = {
                    { label = { ru = "Поты", eu = "Potions" },
                      desc = "Поты на одной кнопке, пишем ID потов по порядку использования.",
                      ru = "#showtooltip\n/use item:ID_ПОТА\n/use ID_ПОТА",
                      eu = "#showtooltip\n/use item:ID_ПОТА\n/use ID_ПОТА" },
                },
            },
            {
                icon = "Interface\\MacroFrame\\MacroFrame-Icon", name = "Батлрес",
                variants = {
                    { label = { ru = "Маусовер", eu = "Mouseover" },
                      desc = "Рес по маусоверу, если под курсором нет трупа каст освящения.",
                      ru = "/cast [@mouseover,dead,help] Заступничество; Освящение",
                      eu = "/cast [@mouseover,dead,help] Intercession; Consecration" },
                },
            },
        },
    },
    {
        title = "Торжество",
        abilities = {
            {
                icon = 133192, name = "Торжество",
                variants = {
                    { label = { ru = "Маусовер", eu = "Mouseover" },
                      desc = "Способность работает под курсором (наведение на его рамку или модельку в игре), если тот существует, жив и не враг. Если курсор ни на ком — каст по обычным правилам (текущая цель/сам).",
                      ru = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Торжество",
                      eu = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Word of Glory" },
                },
            },
        },
    },
    {
        title = "Жертвенное благословение",
        abilities = {
            {
                icon = 135966, name = "Жертвенное благословение",
                variants = {
                    { label = { ru = "Конкретный ник", eu = "Specific Name" },
                      desc = "Заменяешь НИК_ИГРОКА на нужный ник — удобно для фиксированного напарника (танк/лекарь).",
                      ru = "#showtooltip\n/cast [target=НИК_ИГРОКА] Жертвенное благословение",
                      eu = "#showtooltip\n/cast [target=НИК_ИГРОКА] Blessing of Sacrifice" },
                    { label = { ru = "Маусовер", eu = "Mouseover" },
                      desc = "Способность работает под курсором (наведение на его рамку или модельку в игре), если тот существует, жив и не враг. Если курсор ни на ком — каст по обычным правилам (текущая цель/сам).",
                      ru = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Жертвенное благословение",
                      eu = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Blessing of Sacrifice" },
                    { label = { ru = "Фокус", eu = "Focus" },
                      desc = "Способность работает через \"Запомнить цель\"",
                      ru = "#showtooltip\n/cast [@focus] Жертвенное благословение",
                      eu = "#showtooltip\n/cast [@focus] Blessing of Sacrifice" },
                },
            },
        },
    },
    {
        title = "Благословение защиты",
        abilities = {
            {
                icon = 135964, name = "Благословение защиты",
                variants = {
                    { label = { ru = "Конкретный ник", eu = "Specific Name" },
                      desc = "Заменяешь НИК_ИГРОКА на нужный ник — удобно для фиксированного напарника (танк/лекарь).",
                      ru = "#showtooltip\n/cast [target=НИК_ИГРОКА] Благословение защиты",
                      eu = "#showtooltip\n/cast [target=НИК_ИГРОКА] Blessing of Protection" },
                    { label = { ru = "Маусовер", eu = "Mouseover" },
                      desc = "Способность работает под курсором (наведение на его рамку или модельку в игре), если тот существует, жив и не враг. Если курсор ни на ком — каст по обычным правилам (текущая цель/сам).",
                      ru = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Благословение защиты",
                      eu = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Blessing of Protection" },
                    { label = { ru = "Фокус", eu = "Focus" },
                      desc = "Способность работает через \"Запомнить цель\"",
                      ru = "#showtooltip\n/cast [@focus] Благословение защиты",
                      eu = "#showtooltip\n/cast [@focus] Blessing of Protection" },
                    { label = { ru = "БоП+таунт", eu = "BoP+taunt" },
                      desc = "Одна кнопка на два нажатия. Первое нажатие — ставит Благословение защиты и провоцирует Дланью расплаты (/cancelaura в этот момент не срабатывает, т.к. щита ещё не было). Второе нажатие — снимает уже действующее Благословение защиты.",
                      ru = "#showtooltip\n/cast Благословение защиты\n/cast Длань расплаты\n/cancelaura Благословение защиты",
                      eu = "#showtooltip\n/cast Blessing of Protection\n/cast Hand of Reckoning\n/cancelaura Blessing of Protection" },
                },
            },
        },
    },
    {
        title = "Божественный щит",
        abilities = {
            {
                icon = 524354, name = "Божественный щит",
                variants = {
                    { label = { ru = "Бабл+таунт", eu = "Bubble+taunt" },
                      desc = "Одна кнопка на два нажатия. Первое нажатие — ставит Божественный щит (неуязвимость) и провоцирует Дланью расплаты (/cancelaura в этот момент не срабатывает, т.к. щита ещё не было). Второе нажатие — снимает уже висящий Божественный щит.",
                      ru = "#showtooltip\n/cast Божественный щит\n/cast Длань расплаты\n/cancelaura Божественный щит",
                      eu = "#showtooltip\n/cast Divine Shield\n/cast Hand of Reckoning\n/cancelaura Divine Shield" },
                    { label = { ru = "Бабл+ХС", eu = "Bubble+HS" },
                      desc = "Old but Gold.",
                      ru = "#showtooltip\n/castsequence reset=8 Божественный щит, Камень возвращения",
                      eu = "#showtooltip\n/castsequence reset=8 Divine Shield, Hearthstone" },
                },
            },
        },
    },
    {
        title = "Благословение защиты от заклинаний",
        abilities = {
            {
                icon = 135880, name = "Благословение защиты от заклинаний",
                variants = {
                    { label = { ru = "Конкретный ник", eu = "Specific Name" },
                      desc = "Заменяешь НИК_ИГРОКА на нужный ник — удобно для фиксированного напарника (танк/лекарь).",
                      ru = "#showtooltip\n/cast [target=НИК_ИГРОКА] Благословение защиты от заклинаний",
                      eu = "#showtooltip\n/cast [target=НИК_ИГРОКА] Blessing of Spellwarding" },
                    { label = { ru = "Маусовер", eu = "Mouseover" },
                      desc = "Способность работает под курсором (наведение на его рамку или модельку в игре), если тот существует, жив и не враг. Если курсор ни на ком — каст по обычным правилам (текущая цель/сам).",
                      ru = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Благословение защиты от заклинаний",
                      eu = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Blessing of Spellwarding" },
                    { label = { ru = "Фокус", eu = "Focus" },
                      desc = "Способность работает через \"Запомнить цель\"",
                      ru = "#showtooltip\n/cast [@focus] Благословение защиты от заклинаний",
                      eu = "#showtooltip\n/cast [@focus] Blessing of Spellwarding" },
                },
            },
        },
    },
    {
        title = "Благословенная свобода",
        abilities = {
            {
                icon = 135968, name = "Благословенная свобода",
                variants = {
                    { label = { ru = "Конкретный ник", eu = "Specific Name" },
                      desc = "Заменяешь НИК_ИГРОКА на нужный ник — удобно для фиксированного напарника (танк/лекарь).",
                      ru = "#showtooltip\n/cast [target=НИК_ИГРОКА] Благословенная свобода",
                      eu = "#showtooltip\n/cast [target=НИК_ИГРОКА] Blessing of Freedom" },
                    { label = { ru = "Маусовер", eu = "Mouseover" },
                      desc = "Способность работает под курсором (наведение на его рамку или модельку в игре), если тот существует, жив и не враг. Если курсор ни на ком — каст по обычным правилам (текущая цель/сам).",
                      ru = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Благословенная свобода",
                      eu = "#showtooltip\n/cast [@mouseover, exists, nodead, noharm][] Blessing of Freedom" },
                    { label = { ru = "Фокус", eu = "Focus" },
                      desc = "Способность работает через \"Запомнить цель\"",
                      ru = "#showtooltip\n/cast [@focus] Благословенная свобода",
                      eu = "#showtooltip\n/cast [@focus] Blessing of Freedom" },
                },
            },
        },
    },
}

-- Создаёт/обновляет набор макросов в ОБЩИХ (аккаунтных) макросах. Только вне
-- боя (CreateMacro/EditMacro в бою заблокированы).
local function CreateMacroSet(list)
    if InCombatLockdown() then
        ns.Print("нельзя создавать макросы в бою — выйди из боя и нажми снова.")
        return
    end
    local created, updated, failed = 0, 0, 0
    for _, mac in ipairs(list) do
        local idx = GetMacroIndexByName and GetMacroIndexByName(mac.name) or 0
        if idx and idx > 0 then
            local ok = pcall(EditMacro, idx, mac.name, MACRO_ICON, mac.body)
            if ok then updated = updated + 1 else failed = failed + 1 end
        else
            local numAcc = (GetNumMacros and GetNumMacros()) or 0
            if numAcc >= 120 then
                failed = failed + 1  -- нет места в общих макросах
            else
                local ok = pcall(CreateMacro, mac.name, MACRO_ICON, mac.body, false)
                if ok then created = created + 1 else failed = failed + 1 end
            end
        end
    end
    if failed > 0 then
        ns.Print(string.format("макросы: создано %d, обновлено %d, не удалось %d — " ..
            "проверь, что в ОБЩИХ макросах есть свободные слоты (лимит 120).", created, updated, failed))
    else
        ns.Print("Создан макрос в " .. ns.C("FFFF00", "/macro") ..
            ", перетащи на панель команд для использования.")
    end
end

-- -------------------------------------------------------------------------
-- Построение списка чекбоксов на прокручиваемой панели
-- -------------------------------------------------------------------------
local function BuildChecklist(scrollParent, options, getValue, onToggle)
    local content = CreateFrame("Frame", nil, scrollParent)
    content:SetSize(596, 10)   -- на всю ширину контейнера (как «Подземелья»/«Ссылки»)

    local COL_X = { 12, 304 }
    local ROW_H = 26

    local rows = {}   -- виджеты с метаданными для перерасчёта раскладки
    local checks = {} -- [key] = чекбокс (для программного обновления галки)
    local Relayout   -- forward

    -- Создаём все виджеты (позиции проставит Relayout).
    for _, opt in ipairs(options) do
        if opt.header then
            if opt.spoiler then
                -- Спойлер-плашка во всю ширину теми же атласами, что и заголовки
                -- журнала заданий Blizzard (ListHeaderThreeSliceTemplate): 3-слайс
                -- бар + название слева + золотой +/− справа; клик сворачивает.
                local hb = CreateFrame("Button", nil, content)
                local left = hb:CreateTexture(nil, "BACKGROUND")
                left:SetAtlas("Options_ListExpand_Left", true)
                local barH = left:GetHeight()
                if not barH or barH < 1 then barH = 24 end
                hb:SetHeight(barH)
                left:SetPoint("LEFT")
                -- В атлас ПРАВОГО капа (Options_ListExpand_Right) вшит белый значок
                -- раскрытия. Чтобы его не было — правый край делаем зеркалом чистого
                -- левого капа (отражаем по X через SetTexCoord).
                local right = hb:CreateTexture(nil, "BACKGROUND")
                right:SetAtlas("Options_ListExpand_Left", true)
                local a,b,c,d,e,f,g,h = right:GetTexCoord()
                right:SetTexCoord(e,f,g,h,a,b,c,d)
                right:SetPoint("RIGHT")
                local mid = hb:CreateTexture(nil, "BACKGROUND")
                mid:SetAtlas("_Options_ListExpand_Middle", false)
                mid:SetHeight(barH)
                mid:SetPoint("LEFT", left, "RIGHT")
                mid:SetPoint("RIGHT", right, "LEFT")
                -- подсветка при наведении — те же куски (правый тоже зеркалим)
                local hlL = hb:CreateTexture(nil, "HIGHLIGHT")
                hlL:SetAtlas("Options_ListExpand_Left", true)
                hlL:SetPoint("LEFT"); hlL:SetAlpha(0.4); hlL:SetBlendMode("ADD")
                local hlR = hb:CreateTexture(nil, "HIGHLIGHT")
                hlR:SetAtlas("Options_ListExpand_Left", true)
                local a2,b2,c2,d2,e2,f2,g2,h2 = hlR:GetTexCoord()
                hlR:SetTexCoord(e2,f2,g2,h2,a2,b2,c2,d2)
                hlR:SetPoint("RIGHT"); hlR:SetAlpha(0.4); hlR:SetBlendMode("ADD")
                local hlM = hb:CreateTexture(nil, "HIGHLIGHT")
                hlM:SetAtlas("_Options_ListExpand_Middle", false)
                hlM:SetHeight(barH); hlM:SetAlpha(0.4); hlM:SetBlendMode("ADD")
                hlM:SetPoint("LEFT", hlL, "RIGHT"); hlM:SetPoint("RIGHT", hlR, "LEFT")
                local ht = hb:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
                ht:SetPoint("LEFT", hb, "LEFT", 12, 0)
                ht:SetText(C("FFD100", opt.header))
                local tex = hb:CreateTexture(nil, "ARTWORK")
                tex:SetPoint("RIGHT", hb, "RIGHT", -8, 0)
                local row = { kind = "header", opt = opt, frame = hb, tex = tex,
                              bar = true, spoiler = true, collapsed = opt.collapsed or false }
                -- Атласы Blizzard (CollapseButton.Icon): плюс/минус. Заливаем всю
                -- иконку золотым (как делает игра вершинным цветом) — иначе под
                -- глифом просвечивает белая подложка атласа. SetAtlas сбрасывает
                -- цвет на белый, поэтому красим ПОСЛЕ него.
                local function UpdateArrow()
                    tex:SetAtlas(row.collapsed and "common-button-list-plus"
                        or "common-button-list-minus", true)
                    tex:SetVertexColor(1, 0.82, 0)
                end
                UpdateArrow()
                hb:SetScript("OnClick", function()
                    row.collapsed = not row.collapsed
                    UpdateArrow()
                    Relayout()
                end)
                rows[#rows + 1] = row
            else
                -- Обычный заголовок: текст + линия под ним (стиль «Звуки»/«Подземелья»).
                local hb = CreateFrame("Frame", nil, content)
                hb:SetHeight(20)
                local ht = hb:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
                ht:SetPoint("LEFT", hb, "LEFT", 0, 0)
                ht:SetText(C("FFD100", opt.header))
                hb:SetWidth(ht:GetStringWidth() + 4)
                -- необязательная инфо-иконка «i» рядом с заголовком (opt.info = текст).
                if opt.info then
                    local ib = CreateFrame("Button", nil, hb)
                    ib:SetSize(16, 16)
                    ib:SetPoint("LEFT", ht, "RIGHT", 6, 0)
                    local it = ib:CreateTexture(nil, "ARTWORK")
                    it:SetAllPoints()
                    it:SetTexture("Interface\\Common\\help-i")
                    ib:SetScript("OnEnter", function(self)
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        GameTooltip:SetText(opt.header, 1, 1, 1)
                        GameTooltip:AddLine(opt.info, 0.85, 0.85, 0.85, true)
                        GameTooltip:Show()
                    end)
                    ib:SetScript("OnLeave", function() GameTooltip:Hide() end)
                    hb:SetWidth(ht:GetStringWidth() + 4 + 22)
                end
                local row = { kind = "header", opt = opt, frame = hb }
                local line = content:CreateTexture(nil, "ARTWORK")
                line:SetColorTexture(1, 1, 1, 0.15)
                line:SetHeight(1)
                row.line = line
                rows[#rows + 1] = row
            end
        elseif opt.text then
            local t = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            t:SetWidth(572)   -- 596 - PAD*2; фикс. ширина, чтобы GetStringHeight() считал перенос
            t:SetJustifyH("LEFT")
            t:SetText(opt.text)
            rows[#rows + 1] = { kind = "text", opt = opt, fs = t }
        else
            local cb = ns.MakeCheckButton(content)
            cb:SetSize(26, 26)
            cb.Text:SetText(opt.name)
            cb.Text:SetFontObject("GameFontHighlight")
            cb:SetChecked(getValue(opt.key))
            cb:SetScript("OnEnter", function(self)
                local hasDesc  = opt.desc and opt.desc ~= ""
                local hasLines = opt.tipLines and #opt.tipLines > 0
                if hasDesc or hasLines then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(opt.name, 1, 1, 1)
                    if hasDesc then
                        GameTooltip:AddLine(opt.desc, nil, nil, nil, true)
                    end
                    -- Доп. строки: иконка + название (например, список котлов).
                    if hasLines then
                        GameTooltip:AddLine(" ")
                        for _, ln in ipairs(opt.tipLines) do
                            local icon = ln.icon
                                and ("|T" .. ln.icon .. ":16:16:0:0|t ") or ""
                            GameTooltip:AddLine(icon .. (ln.name or ""), 0.9, 0.9, 0.9)
                        end
                    end
                    GameTooltip:Show()
                end
            end)
            cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            cb:SetScript("OnClick", function(self)
                onToggle(opt, self:GetChecked() and true or false)
            end)
            rows[#rows + 1] = { kind = "check", opt = opt, cb = cb }
            checks[opt.key] = cb
        end
    end

    -- Программно выставить галку по ключу (например, когда выбор звука
    -- автоматически включает функцию).
    content.SetKeyChecked = function(_, key, state)
        if checks[key] then checks[key]:SetChecked(state) end
    end

    Relayout = function()
        local y = -4
        local col = 0
        local curCollapsed = false
        for _, r in ipairs(rows) do
            if r.kind == "header" then
                if col == 1 then col = 0; y = y - ROW_H end
                y = y - 12
                r.frame:ClearAllPoints()
                if r.bar then
                    -- плашка-спойлер во всю ширину окна
                    r.frame:SetPoint("TOPLEFT", 8, y)
                    r.frame:SetPoint("TOPRIGHT", -8, y)
                    r.frame:Show()
                    curCollapsed = r.collapsed
                    y = y - (r.frame:GetHeight() + 8)
                else
                    r.frame:SetPoint("TOPLEFT", 12, y)
                    r.frame:Show()
                    if r.line then
                        r.line:ClearAllPoints()
                        r.line:SetPoint("TOPLEFT", 12, y - 20)
                        r.line:SetPoint("TOPRIGHT", -12, y - 20)
                        r.line:Show()
                    end
                    curCollapsed = r.spoiler and r.collapsed
                    y = y - 32
                end
            elseif r.kind == "text" then
                if curCollapsed then
                    r.fs:Hide()
                else
                    if col == 1 then col = 0; y = y - ROW_H end
                    y = y - 10
                    r.fs:ClearAllPoints()
                    r.fs:SetPoint("TOPLEFT", 12, y)
                    r.fs:Show()
                    -- Отступ снизу как между заголовком и описанием (1.5.0):
                    -- запас, чтобы многострочный текст не накладывался на галку.
                    y = y - r.fs:GetStringHeight() - 22
                end
            else -- check
                if curCollapsed then
                    r.cb:Hide()
                else
                    r.cb:ClearAllPoints()
                    r.cb:SetPoint("TOPLEFT", COL_X[col + 1], y)
                    r.cb:Show()
                    if col == 0 then col = 1 else col = 0; y = y - ROW_H end
                end
            end
        end
        if col == 1 then y = y - ROW_H end
        content:SetHeight(-y + 20)
        if content.OnRelayout then content.OnRelayout() end
    end

    content.Relayout = Relayout
    Relayout()
    return content
end

-- -------------------------------------------------------------------------
-- Окно
-- -------------------------------------------------------------------------
local optionsFrame

-- Выпадающий список на MenuUtil: кнопка показывает текущий выбор, клик
-- открывает меню с радио-опциями. options = { {text=, value=, initialize=}, ... }; initialize необязателен.
local function MakeDropdown(parent, width, get, set, options)
    local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    btn:SetSize(width, 22)
    local function CurrentText()
        local v = get()
        for _, o in ipairs(options) do
            if o.value == v then return o.text end
        end
        return options[1] and options[1].text or "—"
    end
    btn:SetText(CurrentText())
    btn:SetScript("OnClick", function()
        if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
        MenuUtil.CreateContextMenu(btn, function(_, root)
            for _, o in ipairs(options) do
                local radio = root:CreateRadio(o.text,
                    function() return get() == o.value end,
                    function()
                        set(o.value)
                        btn:SetText(CurrentText())
                        return MenuResponse and MenuResponse.Close
                    end)
                if o.initialize then radio:AddInitializer(o.initialize) end
            end
        end)
    end)
    return btn
end

-- Селектор со стрелками ◀ [текст] ▶ в новом «боксовом» стиле Blizzard
-- (атлас common-dropdown-*, как в «Параметры → Звук»): стрелки листают
-- список, клик по центру — меню/предпросмотр. options = { {text=,value=}, ... }
local function MakeArrowSelector(parent, width, get, set, options, onPreview, height)
    local H = height or 24
    local AR = H - 2 -- размер стрелок и высота центральной кнопки
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(width, H)

    -- Берём существующий атлас из кандидатов (защита от переименований клиента).
    local function hasAtlas(n)
        return n and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(n) ~= nil
    end
    local function pick(...)
        for i = 1, select("#", ...) do
            local n = select(i, ...)
            if hasAtlas(n) then return n end
        end
        return (...)
    end
    -- Стрелки-степперы (как IncrementButton в «Параметрах»).
    local BOX_N = pick("common-dropdown-c-button")
    local BOX_H = pick("common-dropdown-c-button-hover-2", "common-dropdown-c-button-hover-1")
    local BOX_P = pick("common-dropdown-c-button-pressed", BOX_H)
    -- Центр — то же ЗОЛОТОЕ поле, что и боковые стрелки. Раньше брали тёмный
    -- `common-dropdown-c-bg` — из-за него центр выглядел чёрным; у Blizzard
    -- (референс «Параметры → Звук») центр золотой, как кнопки-стрелки.
    local BG_N = pick("common-dropdown-c-button", "common-dropdown-c-bg", BOX_N)
    local BG_H = pick("common-dropdown-c-button-hover-2", "common-dropdown-c-button-hover-1", BOX_H)
    local ICON_NEXT = pick("common-dropdown-icon-next")

    -- Ставит иконку из атласа. mirror=true → горизонтально отражает: для ЛЕВОЙ
    -- стрелки берём тот же атлас, что у правой, и зеркалим — вид полностью
    -- идентичен правой, только смотрит влево.
    local function SetIcon(tex, atlasName, mirror, fallbackPath)
        if hasAtlas(atlasName) then
            if mirror then
                local info = C_Texture.GetAtlasInfo(atlasName)
                tex:SetTexture(info.file or info.filename or info.fileDataID)
                tex:SetTexCoord(info.rightTexCoord, info.leftTexCoord,
                                info.topTexCoord, info.bottomTexCoord)
            else
                tex:SetAtlas(atlasName)
            end
        elseif fallbackPath then
            tex:SetTexture(fallbackPath)
        end
    end

    -- Одна стрелка-бокс: фон-атлас + иконка; ховер/нажатие меняют фон.
    local function MakeBoxArrow(iconAtlas, mirror, fallbackPath)
        local b = CreateFrame("Button", nil, holder)
        b:SetSize(AR, AR)
        local bg = b:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetAtlas(BOX_N)
        local ic = b:CreateTexture(nil, "ARTWORK")
        ic:SetSize(AR * 0.55, AR * 0.55)
        ic:SetPoint("CENTER")
        SetIcon(ic, iconAtlas, mirror, fallbackPath)
        b:SetScript("OnEnter", function() bg:SetAtlas(BOX_H) end)
        b:SetScript("OnLeave", function() bg:SetAtlas(BOX_N) end)
        b:SetScript("OnMouseDown", function() bg:SetAtlas(BOX_P); ic:SetPoint("CENTER", 0, -1) end)
        b:SetScript("OnMouseUp", function(self)
            bg:SetAtlas(self:IsMouseOver() and BOX_H or BOX_N)
            ic:SetPoint("CENTER", 0, 0)
        end)
        return b
    end

    -- Левая = зеркало правой (тот же ICON_NEXT, mirror=true) — одинаковый вид.
    local left = MakeBoxArrow(ICON_NEXT, true, "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    left:SetPoint("LEFT", holder, "LEFT", 0, 0)

    local right = MakeBoxArrow(ICON_NEXT, false, "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
    right:SetPoint("RIGHT", holder, "RIGHT", 0, 0)

    -- Центр — тоже бокс нового стиля (как поле дропдауна) с текстом значения.
    local center = CreateFrame("Button", nil, holder)
    center:SetPoint("LEFT", left, "RIGHT", 2, 0)
    center:SetPoint("RIGHT", right, "LEFT", -2, 0)
    center:SetHeight(AR)
    local cbg = center:CreateTexture(nil, "BACKGROUND")
    cbg:SetAllPoints()
    cbg:SetAtlas(BG_N)
    local ctext = center:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    ctext:SetPoint("LEFT", 8, 0)
    ctext:SetPoint("RIGHT", -8, 0)
    ctext:SetJustifyH("CENTER")
    ctext:SetWordWrap(false)
    center:SetFontString(ctext)
    center:SetScript("OnEnter", function() cbg:SetAtlas(BG_H) end)
    center:SetScript("OnLeave", function() cbg:SetAtlas(BG_N) end)

    -- options может быть таблицей ИЛИ функцией, возвращающей таблицу — тогда
    -- список строится ЖИВЬЁМ при каждом обращении (звуки чужих аддонов могут
    -- зарегистрироваться позже нашей загрузки — так мы всегда видим актуальный).
    local function getOpts()
        local o = (type(options) == "function") and options() or options
        return o or {}
    end
    local function CurIndex()
        local v, list = get(), getOpts()
        for i, o in ipairs(list) do if o.value == v then return i end end
        return 1
    end
    local function Refresh()
        local list = getOpts()
        local o = list[CurIndex()]
        center:SetText(o and o.text or "—")
    end
    local function Step(delta)
        local list = getOpts()
        if #list == 0 then return end
        local i = CurIndex() + delta
        if i < 1 then i = #list elseif i > #list then i = 1 end
        set(list[i].value)
        Refresh()
        if onPreview then onPreview(list[i].value) end
    end
    left:SetScript("OnClick", function() Step(-1) end)
    right:SetScript("OnClick", function() Step(1) end)
    -- Клик по центру — выпадающий список всех вариантов (радио); выбор
    -- применяется и проигрывается. Стрелки при этом продолжают листать.
    center:SetScript("OnClick", function()
        local list = getOpts()
        if not (MenuUtil and MenuUtil.CreateContextMenu) then
            if onPreview then local o = list[CurIndex()]; if o then onPreview(o.value) end end
            return
        end
        MenuUtil.CreateContextMenu(center, function(_, root)
            -- Ограничиваем высоту меню и включаем прокрутку — иначе длинный
            -- список звуков (сотни от чужих аддонов) растягивается на весь экран.
            if root.SetScrollMode then
                root:SetScrollMode(GetScreenHeight() * 0.5)
            end
            for _, o in ipairs(getOpts()) do
                root:CreateRadio(o.text,
                    function() return get() == o.value end,
                    function()
                        set(o.value)
                        Refresh()
                        if onPreview then onPreview(o.value) end
                        return MenuResponse and MenuResponse.Close
                    end)
            end
        end)
    end)
    Refresh()
    holder.Refresh = Refresh
    return holder
end

-- Плашка-спойлер как в «Скриптах» (атласы заголовков журнала заданий
-- Blizzard: 3-слайс Options_ListExpand_* + правый край = зеркало левого,
-- чтобы убрать вшитый значок; глиф common-button-list-plus/minus).
-- iconID — опц. иконка слева внутри бара; height — опц. высота бара.
-- Возвращает (frame, Update(collapsed)) для смены +/−.
local function MakeSpoilerBar(parent, title, iconID, height)
    local hb = CreateFrame("Button", nil, parent)
    local left = hb:CreateTexture(nil, "BACKGROUND")
    left:SetAtlas("Options_ListExpand_Left", true)
    local barH = height or left:GetHeight()
    if not barH or barH < 1 then barH = 24 end
    hb:SetHeight(barH)
    left:SetPoint("TOPLEFT"); left:SetPoint("BOTTOMLEFT")
    local right = hb:CreateTexture(nil, "BACKGROUND")
    right:SetAtlas("Options_ListExpand_Left", true)
    local a, b, c, d, e, f, g, h = right:GetTexCoord()
    right:SetTexCoord(e, f, g, h, a, b, c, d)
    right:SetPoint("TOPRIGHT"); right:SetPoint("BOTTOMRIGHT")
    local mid = hb:CreateTexture(nil, "BACKGROUND")
    mid:SetAtlas("_Options_ListExpand_Middle", false)
    mid:SetPoint("TOPLEFT", left, "TOPRIGHT"); mid:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT")
    local hlL = hb:CreateTexture(nil, "HIGHLIGHT")
    hlL:SetAtlas("Options_ListExpand_Left", true)
    hlL:SetPoint("TOPLEFT"); hlL:SetPoint("BOTTOMLEFT"); hlL:SetAlpha(0.4); hlL:SetBlendMode("ADD")
    local hlR = hb:CreateTexture(nil, "HIGHLIGHT")
    hlR:SetAtlas("Options_ListExpand_Left", true)
    local a2, b2, c2, d2, e2, f2, g2, h2 = hlR:GetTexCoord()
    hlR:SetTexCoord(e2, f2, g2, h2, a2, b2, c2, d2)
    hlR:SetPoint("TOPRIGHT"); hlR:SetPoint("BOTTOMRIGHT"); hlR:SetAlpha(0.4); hlR:SetBlendMode("ADD")
    local hlM = hb:CreateTexture(nil, "HIGHLIGHT")
    hlM:SetAtlas("_Options_ListExpand_Middle", false)
    hlM:SetPoint("TOPLEFT", hlL, "TOPRIGHT"); hlM:SetPoint("BOTTOMRIGHT", hlR, "BOTTOMLEFT")
    hlM:SetAlpha(0.4); hlM:SetBlendMode("ADD")
    local xoff = 12
    if iconID then
        local ico = hb:CreateTexture(nil, "ARTWORK")
        local isz = barH - 8
        ico:SetSize(isz, isz)
        ico:SetPoint("LEFT", hb, "LEFT", 6, 0)
        ico:SetTexture(iconID)
        ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        xoff = 6 + isz + 8
    end
    local ht = hb:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    ht:SetPoint("LEFT", hb, "LEFT", xoff, 0)
    ht:SetText(C("FFD100", title))
    local tex = hb:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("RIGHT", hb, "RIGHT", -8, 0)
    local function Update(collapsed)
        tex:SetAtlas(collapsed and "common-button-list-plus" or "common-button-list-minus", true)
        tex:SetVertexColor(1, 0.82, 0)
    end
    return hb, Update
end

local function CreateOptionsWindow()
    local f = CreateFrame("Frame", "RainonUIOptions", UIParent, "DefaultPanelFlatTemplate")
    f:SetSize(620, 590)
    f:SetPoint("CENTER")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetTitle("RainonUI")
    table.insert(UISpecialFrames, "RainonUIOptions")

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", f, "TOPRIGHT", 2, 2)

    -- Пояснение
    local intro = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    intro:SetPoint("TOPLEFT", 16, -34)
    intro:SetPoint("TOPRIGHT", -16, -34)
    intro:SetJustifyH("LEFT")
    f.Intro = intro

    -- Верхние кнопки панели «Скрипты» (две на всю ширину): слева режим
    -- «крестики скрытия», справа «вернуть весь скрытый интерфейс». Показываются
    -- только на вкладке «Скрипты» (см. SelectTab).
    local setupBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    setupBtn:SetSize(288, 24)
    setupBtn:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -32)
    local function UpdateSetupBtn()
        local on = ns.db.features and ns.db.features.hideSetupMode
        setupBtn:SetText(on and "Настройка скрытия: ВКЛ" or "Настройка скрытия: ВЫКЛ")
    end
    UpdateSetupBtn()
    setupBtn:SetScript("OnClick", function()
        local on = not (ns.db.features and ns.db.features.hideSetupMode)
        if ns.db.features then ns.db.features.hideSetupMode = on end
        if ns.HideUI and ns.HideUI.SetSetupMode then ns.HideUI.SetSetupMode(on) end
        UpdateSetupBtn()
    end)
    setupBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Настройка скрытия (крестики)", 1, 1, 1)
        GameTooltip:AddLine("Показывает красные крестики на скрываемых элементах" ..
            " интерфейса. Клик по крестику скрывает элемент — удобно выбрать всё" ..
            " наглядно, потом выключить режим.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    setupBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    setupBtn:Hide()

    local resetBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    resetBtn:SetSize(288, 24)
    resetBtn:SetPoint("TOPRIGHT", f, "TOPRIGHT", -16, -32)
    resetBtn:SetText("Вернуть весь скрытый интерфейс")
    resetBtn:SetScript("OnClick", function() StaticPopup_Show("RAINONUI_RESET_HIDE") end)
    resetBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText("Вернуть весь скрытый интерфейс", 1, 1, 1)
        GameTooltip:AddLine("Снимает ВСЕ галочки скрытия в аддоне и перезагружает" ..
            " интерфейс, чтобы всё вернулось на место.", 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    resetBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    resetBtn:Hide()

    -- Прокрутка: один scroll child, внутри — все панели (видима одна).
    -- ScrollFrame обрезает только свой scroll child, поэтому панели
    -- обязаны жить внутри контейнера, а не подменяться местами.
    -- ScrollFrameTemplate (12.0) сам создаёт современную тонкую полосу
    -- прокрутки MinimalScrollBar с новыми стрелочками.
    local scroll = CreateFrame("ScrollFrame", nil, f, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -78)
    scroll:SetPoint("BOTTOMRIGHT", -12, 16)   -- на всю ширину: полосу выносим за окно
    f.Scroll = scroll

    -- Полосу прокрутки выносим ЗА правый край окна с небольшим отступом
    -- (по аналогии с иконками вкладок слева) — чтобы она не теснила содержимое
    -- внутри квадратной рамки.
    if scroll.ScrollBar then
        scroll.ScrollBar:ClearAllPoints()
        scroll.ScrollBar:SetPoint("TOPLEFT", f, "TOPRIGHT", 6, -78)
        scroll.ScrollBar:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", 6, 16)
    end

    local container = CreateFrame("Frame", nil, scroll)
    container:SetSize(596, 10)   -- на всю ширину viewport (полоса вынесена за окно)
    scroll:SetScrollChild(container)

    -- Панель «Скрипты» (скрытие UI)
    local hidePanel = BuildChecklist(container,
        HIDE_OPTIONS,
        function(key)
            if key == "__alwaysCompare" then
                local v = (C_CVar and C_CVar.GetCVar and C_CVar.GetCVar("alwaysCompareItems"))
                    or (GetCVar and GetCVar("alwaysCompareItems"))
                return v == "0"
            end
            return ns.db.hide[key]
        end,
        function(opt, state)
            if opt.key == "__alwaysCompare" then
                -- галка = сравнение ВЫКЛ; снятие возвращает (1).
                local val = state and "0" or "1"
                if C_CVar and C_CVar.SetCVar then C_CVar.SetCVar("alwaysCompareItems", val)
                elseif SetCVar then SetCVar("alwaysCompareItems", val) end
                return
            end
            ns.db.hide[opt.key] = state
            if state then
                ns.HideUI.ApplyKey(opt.key)
            elseif ns.HideUI.Unhide then
                ns.HideUI.Unhide(opt.key)
            end
        end)
    hidePanel:SetPoint("TOPLEFT")
    -- При сворачивании спойлеров пересчитываем высоту прокрутки (панель «Скрипты»).
    hidePanel.OnRelayout = function() container:SetHeight(hidePanel:GetHeight()) end

    -- Панель «Инструменты»
    local onToolToggle = function(opt, state)
        ns.db.tools[opt.key] = state
        ns.Tools.OnToggle(opt.key, state)
    end
    local toolsPanel = BuildChecklist(container,
        TOOLS_OPTIONS,
        function(key) return ns.db.tools[key] end,
        onToolToggle)
    toolsPanel:SetPoint("TOPLEFT")

    -- Панель «Профессии»
    local profPanel = CreateFrame("Frame", nil, container)
    local PROF_HEADER_HEIGHT = 36
    profPanel:SetSize(596, PROF_HEADER_HEIGHT)
    profPanel:SetPoint("TOPLEFT")

    local function ProfessionSectionHeader(parent, title, y)
        local header = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        header:SetPoint("TOPLEFT", 12, y)
        header:SetText(C("FFD100", title))

        local line = parent:CreateTexture(nil, "ARTWORK")
        line:SetColorTexture(1, 1, 1, 0.15)
        line:SetHeight(1)
        line:SetPoint("TOPLEFT", 12, y - 20)
        line:SetPoint("TOPRIGHT", -12, y - 20)
        return y - 21
    end

    local function RefreshCraftBuffs()
        if ns.ConcCraft then ns.ConcCraft.Refresh() end
    end
    local function OQS()
        RainonUIOrdersDB = RainonUIOrdersDB or {}
        RainonUIOrdersDB.settings = RainonUIOrdersDB.settings or {}
        return RainonUIOrdersDB.settings
    end

    local function BuildAutomationSettings(profPanel)
        local y = ProfessionSectionHeader(profPanel, "Автоматизация:", -8) - 11

        local function ProfCheck(toolKey)
            local cb = ns.MakeCheckButton(profPanel)
            cb:SetSize(24, 24)
            cb:SetPoint("TOPLEFT", 10, y)
            cb:SetChecked(ns.db.tools[toolKey] ~= false)
            cb:SetScript("OnClick", function(self)
                onToolToggle({ key = toolKey }, self:GetChecked() and true or false)
                RefreshCraftBuffs()
            end)
            return cb
        end

        local function ProfRow(toolKey, label, dropWidth, cfgKey, options)
            local cb = ProfCheck(toolKey)
            local lbl = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            lbl:SetPoint("LEFT", cb, "RIGHT", 4, 0)
            lbl:SetText(label)
            local dd = MakeDropdown(profPanel, dropWidth,
                function() return ns.db.tools[cfgKey] end,
                function(v)
                    ns.db.tools[cfgKey] = v
                    ns.Tools.UpdateProfBuffs()
                    RefreshCraftBuffs()
                end,
                options)
            dd:SetPoint("LEFT", lbl, "RIGHT", 8, 0)
            y = y - 32
        end

        if ns.ConcCraft and ns.ConcCraft.BuildPhialOption then
            ns.ConcCraft.BuildPhialOption(profPanel, ProfCheck("prof_phial"), MakeDropdown, function()
                ns.Tools.UpdateProfBuffs()
                RefreshCraftBuffs()
            end)
            y = y - 32
        else
            ProfRow("prof_phial", "Харанирский флакон изобретательности", 120, "phialQuality", {
                { text = "Качество 1", value = 241313 },
                { text = "Качество 2", value = 241312 },
            })
        end
        ProfRow("prof_essence", "Раскалывание сущности", 210, "shatterEssence", {
            { text = "Частица чистой Бездны",       value = 236952 },
            { text = "Частица дикой магии",         value = 236951 },
            { text = "Частица изначальной энергии", value = 236950 },
            { text = "Частица света",               value = 236949 },
        })

        -- (02.11) Завершающие реагенты: для выбранного рецепта аддон сам кладёт их в окно крафта
        -- (Коллектор → Индикатор → Наводчик; что есть в сумках). Значения — ID рецептов.
        do
            local l = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            l:SetPoint("TOPLEFT", 14, y - 4)
            l:SetText("Авто: Подставлять «Завершающий реагент»")
            local dd = MakeDropdown(profPanel, 220,
                function()
                    local v = OQS().finishRecipe
                    if v == nil then return 1230859 end
                    return v
                end,
                function(v) OQS().finishRecipe = v end,
                {
                    { text = "Зелье безрассудства",        value = 1230859 },
                    { text = "Талассийское масло феникса", value = 1236491 },
                    { text = "Выключено",                  value = 0 },
                })
            dd:SetPoint("LEFT", l, "RIGHT", 10, 0)
            dd:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText("Завершающие реагенты", 1, 1, 1)
                GameTooltip:AddLine("Когда выбираешь этот рецепт в окне профессии, аддон сам кладёт в пустые слоты" ..
                    " «Завершающий реагент»: Коллектор перепроизводства → Индикатор изобретательности →" ..
                    " Наводчик находчивости (что есть в сумках и что слот принимает). Золотую звезду не кладёт." ..
                    " Вынул сам — до следующего выбора рецепта не вернёт.", 0.8, 0.8, 0.8, true)
                GameTooltip:Show()
            end)
            dd:SetScript("OnLeave", function() GameTooltip:Hide() end)
            y = y - 32
        end
        profPanel:SetHeight(-y)
    end

    local function BuildProfessionSettings(profPanel)
        local y = ProfessionSectionHeader(profPanel, "Основные настройки", -8) - 11

        local function ProfFeatureCheck(featureKey, label, tip, onChange)
            local cb = ns.MakeCheckButton(profPanel)
            cb:SetSize(24, 24)
            cb:SetPoint("TOPLEFT", 10, y)
            cb:SetChecked(ns.db.features[featureKey] ~= false)
            cb:SetScript("OnClick", function(self)
                ns.db.features[featureKey] = self:GetChecked() and true or false
                if onChange then onChange() end
            end)
            cb:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(label, 1, 1, 1)
                if type(tip) == "function" then
                    tip()
                else
                    GameTooltip:AddLine(tip, 0.8, 0.8, 0.8, true)
                end
                GameTooltip:Show()
            end)
            cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            return cb
        end

        local function OpenWindowRow(check, label, windowName, open)
            local btn = CreateFrame("Button", nil, profPanel, "UIPanelButtonTemplate")
            btn:SetSize(90, 24)
            btn:SetPoint("LEFT", check, "RIGHT", 4, 0)
            btn:SetText("Открыть")
            btn:SetScript("OnClick", function()
                local window = _G[windowName]
                if not window or not window:IsShown() then open() end
                window = _G[windowName]
                if window and window:IsShown() then f:Hide() end
            end)

            local text = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            text:SetPoint("LEFT", btn, "RIGHT", 8, 0)
            text:SetText(label)
            y = y - 28
            return btn
        end

        do
            local cb = ns.MakeCheckButton(profPanel)
            cb:SetSize(24, 24)
            cb:SetPoint("TOPLEFT", 10, y)
            cb:SetChecked(ns.db.features.orderQueue and true or false)
            cb:SetScript("OnClick", function(self)
                ns.db.features.orderQueue = self:GetChecked() and true or false
                if ns.OrderQueue and ns.OrderQueue.Refresh then ns.OrderQueue.Refresh() end
            end)
            cb:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText("Очередь заказов", 1, 1, 1)
                GameTooltip:AddLine("Окно справа от окна профессии: заказы покровителей и кнопка «Дальше» — взять, сделать" ..
                    " и сдать по очереди. Цены — из Auctionator. Выключено — окно само не открывается и кнопки" ..
                    " заказа Blizzard не пропускаются.", 0.8, 0.8, 0.8, true)
                GameTooltip:Show()
            end)
            cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            OpenWindowRow(cb, "Очередь заказов", "RainonUIOrderQueue", function()
                if ns.OrderQueue and ns.OrderQueue.Toggle then ns.OrderQueue.Toggle() end
            end)
        end

        do
            local autoCB = ns.MakeCheckButton(profPanel)
            autoCB:SetSize(24, 24)
            autoCB:SetPoint("TOPLEFT", 10, y)
            autoCB:SetChecked(ns.db.knowledge.autoOpen and true or false)
            autoCB:SetScript("OnClick", function(self)
                ns.db.knowledge.autoOpen = self:GetChecked() and true or false
            end)
            autoCB:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText("Открывать с профессией", 1, 1, 1)
                GameTooltip:AddLine("Окно «Недельные знания» само открывается вместе с" ..
                    " окном профессии и скрывается вместе с ним. Отдельно — кнопкой у" ..
                    " миникарты или командой " .. C("FFFF00", "/rsk") .. ".", 0.8, 0.8, 0.8, true)
                GameTooltip:Show()
            end)
            autoCB:SetScript("OnLeave", function() GameTooltip:Hide() end)

            local knowBtn = OpenWindowRow(autoCB, "Недельные знания: Открывать с профессией", "RainonUIKnowledge", function()
                if ns.Knowledge and ns.Knowledge.Toggle then ns.Knowledge:Toggle() end
            end)
            knowBtn:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText("Недельные знания", 1, 1, 1)
                GameTooltip:AddLine("Открывает отдельное окно: недельный квест профессии" ..
                    " и трактат по каждой профессии. Команда " .. C("FFFF00", "/rsk") .. ".",
                    nil, nil, nil, true)
                GameTooltip:Show()
            end)
            knowBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end

        do
            local label = "Крафт за концентрацию"
            local cb = ProfFeatureCheck("concCraft", label,
                "Открывать окно «Крафт за концентрацию» вместе с профессией.",
                function() if ns.ConcCraft then ns.ConcCraft.ApplyVisibility() end end)
            OpenWindowRow(cb, label, "RainonUIConcCraft", function()
                if ns.ConcCraft and ns.ConcCraft.Open then ns.ConcCraft.Open() end
            end)
        end

        local buffCheck = ns.MakeCheckButton(profPanel)
        buffCheck:SetSize(24, 24)
        buffCheck:SetPoint("TOPLEFT", 10, y)
        buffCheck:SetChecked(ns.db.features.concCraftBuffs ~= false)
        buffCheck:SetScript("OnClick", function(self)
            ns.db.features.concCraftBuffs = self:GetChecked() and true or false
            RefreshCraftBuffs()
        end)
        local buffLabel = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        buffLabel:SetPoint("LEFT", buffCheck, "RIGHT", 4, 0)
        buffLabel:SetText("Баффы перед крафтом за концентрацию")
        y = y - 28

        local function ProfFeatureCB(featureKey, label, tip, onChange)
            local cb = ProfFeatureCheck(featureKey, label, tip, onChange)
            local l = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            l:SetPoint("LEFT", cb, "RIGHT", 4, 0)
            l:SetText(label)
            y = y - 28
        end
        -- Плашки у окна профессии (02.11)
        local function RefreshPanels()
            if ns.OrderQueue and ns.OrderQueue.UpdateProfPanels then ns.OrderQueue.UpdateProfPanels() end
        end
        ProfFeatureCB("profPanelsLock", "Закрепить плашку «Предметы профессии»",
            "Плашка «Предметы профессии» перестаёт двигаться мышью; у закреплённой" ..
            " плашки нет фона и заголовка — остаётся только содержимое. Переставить: снять галку," ..
            " перетащить плашку, поставить галку снова.", RefreshPanels)
        ProfFeatureCB("oqAutoOpen", "Авто: Открытие окон «Очередь заказов» и «Знания и заряды»",
            "Открыл вкладку заказов «Клиент» — справа открывается очередь заказов, окно «Знания и заряды»" ..
            " прячется. Вернулся к крафту — очередь закрывается, «Знания и заряды» возвращается" ..
            " (или открывается, если включено «Открывать с профессией»).", function()
                if ns.OrderQueue and ns.OrderQueue.RefreshWatcher then ns.OrderQueue.RefreshWatcher() end
            end)

        -- (02.11) Очередь заказов: технические настройки (перенесены из окна очереди).
        do
            local cb = ns.MakeCheckButton(profPanel)
            cb:SetSize(24, 24)
            cb:SetPoint("TOPLEFT", 10, y)
            cb:SetChecked(OQS().remember and true or false)
            cb:SetScript("OnClick", function(self) OQS().remember = self:GetChecked() and true or false end)
            cb:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText("Запоминать мои крафты", 1, 1, 1)
                GameTooltip:AddLine("Когда делаешь рецепт сам, аддон запоминает реагенты. Рецепт с галочкой (✓)" ..
                    " в очереди заказов потом берётся с ТВОИМИ реагентами. Всё пишется и в журнал.", 0.8, 0.8, 0.8, true)
                GameTooltip:Show()
            end)
            cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            local l = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            l:SetPoint("LEFT", cb, "RIGHT", 4, 0)
            l:SetText("Очередь заказов: запоминать мои крафты")
            y = y - 28
        end
        do
            local l = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            l:SetPoint("TOPLEFT", 14, y - 4)
            l:SetText("Свои реагенты лучшего качества, если дороже не больше чем на")
            local box = CreateFrame("EditBox", nil, profPanel, "InputBoxTemplate")
            box:SetSize(44, 20)
            box:SetPoint("LEFT", l, "RIGHT", 10, 0)
            box:SetAutoFocus(false)
            box:SetNumeric(true)
            box:SetMaxLetters(4)
            local cur = OQS().ownSwap
            box:SetText(tostring(math.floor((cur == nil and 100000 or cur) / 10000)))
            local function save(self)
                local n = tonumber(self:GetText()) or 0
                OQS().ownSwap = n * 10000
                self:SetText(tostring(n))
                self:ClearFocus()
            end
            box:SetScript("OnEnterPressed", save)
            box:SetScript("OnEditFocusLost", save)
            box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
            box:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText("Свои реагенты лучшего качества", 1, 1, 1)
                GameTooltip:AddLine("Подбор берёт самое дешёвое качество реагента. Если его нет в сумках, а" ..
                    " лучшее качество есть — очередь положит своё лучшее, когда доплата за заказ не больше" ..
                    " этой суммы. 0 — выключено. Пересчёт — после «Обновить» в очереди.", 0.8, 0.8, 0.8, true)
                GameTooltip:Show()
            end)
            box:SetScript("OnLeave", function() GameTooltip:Hide() end)
            local g = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            g:SetPoint("LEFT", box, "RIGHT", 4, 0)
            g:SetText("|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t")
            y = y - 30
        end
        y = ProfessionSectionHeader(profPanel, "Дополнительные настройки", y - 8) - 11

        ProfFeatureCB("craftTimer", "Таймер крафта",
            "Показывает время до конца всей партии. Таймер можно перетащить.", ns.ApplyCraftTimer)

        ProfFeatureCB("autoVellum", "Автоподстановка свитка",
            "При выборе подходящих чар подставляет материал для свитка из сумок, если предмет ещё не выбран.")

        local function AddMissingRecipeHelp(automatic)
            local function Line(message) GameTooltip:AddLine(message, 0.8, 0.8, 0.8, true) end
            if automatic then
                Line("С галочкой проверка запускается один раз при открытии своей профессии. Без галочки можно проверить вручную.")
            else
                Line("Открой свою профессию и нажми кнопку. Ручная проверка также доступна командой /rsrecipes.")
            end
            GameTooltip:AddLine(" ")
            Line("1. RainonUI смотрит историю крафтов по заказам у других персонажей этого аккаунта.")
            Line("2. В таблице остаются рецепты из этой истории, которые текущий персонаж ещё не выучил в открытой профессии.")
            Line("3. RainonUI ищет предмет, который учит рецепту, и берёт цену из Auctionator. Стоимость в других валютах и рецепты без цены показаны отдельно.")
            GameTooltip:AddLine(" ")
            Line("4. Результат сохраняется для этого персонажа и профессии. Кнопка «Все персонажи» складывает сохранённые результаты.")
            Line("Проверка только показывает таблицу. Она не покупает рецепты и не сканирует аукцион.")
        end
        ProfFeatureCB("missingRecipesAuto", "Проверять недостающие рецепты при открытии профессии",
            function() AddMissingRecipeHelp(true) end)
        local missingRecipes = CreateFrame("Button", nil, profPanel, "UIPanelButtonTemplate")
        missingRecipes:SetSize(202, 22)
        missingRecipes:SetPoint("TOPLEFT", 10, y)
        missingRecipes:SetText("Проверить рецепты")
        missingRecipes:SetScript("OnClick", function() ns.ScanMissingRecipes() end)
        missingRecipes:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Проверить рецепты", 1, 1, 1)
            AddMissingRecipeHelp(false)
            GameTooltip:Show()
        end)
        missingRecipes:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local allRecipes = CreateFrame("Button", nil, profPanel, "UIPanelButtonTemplate")
        allRecipes:SetSize(148, 22)
        allRecipes:SetPoint("LEFT", missingRecipes, "RIGHT", 8, 0)
        allRecipes:SetText("Все персонажи")
        allRecipes:SetScript("OnClick", function() ns.ShowAllMissingRecipes() end)
        allRecipes:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Все персонажи", 1, 1, 1)
            GameTooltip:AddLine("Показывает рецепты по никам и общую сумму известных цен. Сначала проверь нужные профессии на каждом персонаже этого аккаунта.", 0.8, 0.8, 0.8, true)
            GameTooltip:Show()
        end)
        allRecipes:SetScript("OnLeave", function() GameTooltip:Hide() end)
        y = y - 28

        local moxieCB = ns.MakeCheckButton(profPanel)
        moxieCB:SetSize(24, 24)
        moxieCB:SetPoint("TOPLEFT", 10, y)
        moxieCB:SetChecked(ns.db.tools.curr_moxie ~= false)
        moxieCB:SetScript("OnClick", function(self)
            onToolToggle({ key = "curr_moxie" }, self:GetChecked() and true or false)
        end)
        moxieCB:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Купи сумку!", 1, 1, 1)
            GameTooltip:AddLine("Если «Пыла искусного мастера» 600 и больше — иконка" ..
                " с подсветкой «Купи сумку!» (сумка стоит 600). Двигается в режиме" ..
                " редактирования.", 0.8, 0.8, 0.8, true)
            GameTooltip:Show()
        end)
        moxieCB:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local moxieLbl = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        moxieLbl:SetPoint("LEFT", moxieCB, "RIGHT", 4, 0)
        moxieLbl:SetText("Купи сумку!")
        local mapButton = CreateFrame("Button", nil, profPanel, "UIPanelButtonTemplate")
        mapButton:SetSize(110, 22)
        mapButton:SetPoint("LEFT", moxieLbl, "RIGHT", 8, 0)
        mapButton:SetText("Открыть карту")
        mapButton:SetScript("OnClick", ns.Tools.OpenMoxieMap)
        y = y - 30

        ProfFeatureCB("treatiseTooltip", "Подпись трактата в подсказке",
            "В подсказке предмета-трактата: использован ли он на этой неделе" ..
            " (галочка/крестик), для профессий текущего персонажа.")
        ProfFeatureCB("treatiseGlow", "Свечение неиспользованного трактата",
            "Иконка трактата (в сумках и сундуке отряда, в т.ч. в Баганаторе)" ..
            " светится пиксельным свечением, пока трактат не использован.",
            function() if ns.Treatise and ns.Treatise.RefreshBank then ns.Treatise.RefreshBank() end end)
        ProfFeatureCB("profItemsPanel", "Панель «Предметы профессии»",
            "На вкладке крафта любой профессии (как «Знания и заряды»): Раскалывание сущности (наложение чар) и" ..
            " Харанирский флакон — светятся, если баффа нет, клик как раньше; Золотая звезда, Индикатор изобретательности, Коллектор" ..
            " перепроизводства, Наводчик находчивости — иконка и сколько есть усилителей крафта" ..
            " (сумки + банк + банк отряда). Наведи на иконку — подробности и сколько частей.", RefreshPanels)

        if ns.ProfessionQuests then
            y = ProfessionSectionHeader(profPanel, "Авто сдача задания", y - 8) - 11
            ProfFeatureCB("profQuestAuto", "Брать и сдавать задания профессий",
                "Задания выдают Камберон, Долотос, Данве, Талмар, Амин, Бемаррин и Капитан Огненная Клятва." ..
                " Для сдачи заданий Долотоса отметь расходуемые реагенты.")
            for _, reagent in ipairs(ns.ProfessionQuests.reagents) do
                local questID = reagent.questID
                local cb = ns.MakeCheckButton(profPanel)
                cb:SetSize(24, 24)
                cb:SetPoint("TOPLEFT", 24, y)
                cb:SetChecked(ns.db.features.profQuestReagents[questID] == true)
                cb:SetScript("OnClick", function(self)
                    ns.db.features.profQuestReagents[questID] = self:GetChecked() and true or false
                end)
                local icon = profPanel:CreateTexture(nil, "ARTWORK")
                icon:SetSize(18, 18)
                icon:SetPoint("LEFT", cb, "RIGHT", 4, 0)
                local _, _, _, _, iconID = C_Item.GetItemInfoInstant(reagent.items[1])
                icon:SetTexture(iconID)
                local label = profPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
                label:SetPoint("LEFT", icon, "RIGHT", 6, 0)
                label:SetText("Тратить реагент «" .. reagent.label .. "»")
                y = y - 28
            end
        end

        profPanel:SetHeight(-y + 20)
    end

    local profBody
    local function ResizeProfessionPanel()
        local bodyHeight = profBody and profBody:IsShown() and profBody:GetHeight() or 0
        profPanel:SetHeight(PROF_HEADER_HEIGHT + bodyHeight)
        if f.selectedTab == 3 then container:SetHeight(profPanel:GetHeight()) end
    end

    local function BuildProfessionBody()
        local body = CreateFrame("Frame", nil, profPanel)
        body:SetWidth(596)
        body:SetPoint("TOPLEFT", 0, -PROF_HEADER_HEIGHT)
        local headerBottom = ProfessionSectionHeader(body, "Крафт за концентрацию", -16)
        local recipeOptions = CreateFrame("Frame", nil, body)
        recipeOptions:SetPoint("TOPLEFT", 0, headerBottom)
        recipeOptions:SetPoint("TOPRIGHT", 0, headerBottom)
        recipeOptions:SetHeight(0)
        if ns.ConcCraft and ns.ConcCraft.BuildOptions then
            ns.ConcCraft.BuildOptions(recipeOptions, MakeDropdown, MakeSpoilerBar)
        end
        local automation = CreateFrame("Frame", nil, body)
        automation:SetPoint("TOPLEFT", recipeOptions, "BOTTOMLEFT")
        automation:SetPoint("TOPRIGHT", recipeOptions, "BOTTOMRIGHT")
        BuildAutomationSettings(automation)
        local recycling = CreateFrame("Frame", nil, body)
        recycling:SetPoint("TOPLEFT", automation, "BOTTOMLEFT")
        recycling:SetPoint("TOPRIGHT", automation, "BOTTOMRIGHT")
        recycling:SetHeight(0)
        if ns.ConcCraft and ns.ConcCraft.BuildRecycleOption then
            ns.ConcCraft.BuildRecycleOption(recycling, MakeDropdown, MakeSpoilerBar)
        end
        local profSettings = CreateFrame("Frame", nil, body)
        profSettings:SetPoint("TOPLEFT", recycling, "BOTTOMLEFT")
        profSettings:SetPoint("TOPRIGHT", recycling, "BOTTOMRIGHT")
        BuildProfessionSettings(profSettings)
        local function ResizeBody()
            body:SetHeight(-headerBottom + recipeOptions:GetHeight()
                + automation:GetHeight() + recycling:GetHeight() + profSettings:GetHeight())
            ResizeProfessionPanel()
        end
        recipeOptions:SetScript("OnSizeChanged", ResizeBody)
        recycling:SetScript("OnSizeChanged", ResizeBody)
        ResizeBody()
        return body
    end

    do
        local toggle = CreateFrame("Button", nil, profPanel, "UIPanelButtonTemplate")
        toggle:SetPoint("TOPLEFT", 8, -4)
        toggle:SetPoint("TOPRIGHT", -8, -4)
        toggle:SetHeight(32)
        local function UpdateProfessionToggle()
            local active = ns.ProfEnabled()
            toggle:SetText(active and "Модуль профессий включён" or "Модуль профессий: ОТКЛЮЧЁН")
            for _, texture in ipairs({ toggle.Left, toggle.Middle, toggle.Right }) do
                texture:SetDesaturated(active)
                texture:SetVertexColor(active and 0.55 or 1, 1, active and 0.62 or 1)
            end
            if active and not profBody then profBody = BuildProfessionBody() end
            if profBody then profBody:SetShown(active) end
            ResizeProfessionPanel()
        end
        toggle:SetScript("OnClick", function()
            onToolToggle({ key = "professions_enabled" }, not ns.ProfEnabled())
            UpdateProfessionToggle()
        end)
        profPanel:HookScript("OnShow", UpdateProfessionToggle)
    end

    -- Панель «Удобства»: телепорт, кнопка перезагрузки, метка танка
    local featuresPanel = BuildChecklist(container,
        FEATURES_OPTIONS,
        function(key)
            -- Муверы окон (bonusroll/keystone/alerts) живут в ns.db.tools, остальное в features.
            if key == "bonusroll" or key == "keystone" or key == "alerts" then return ns.db.tools[key] end
            return ns.db.features[key]
        end,
        function(opt, state)
            if opt.tools then
                ns.db.tools[opt.key] = state
                if ns.Tools and ns.Tools.OnToggle then ns.Tools.OnToggle(opt.key, state) end
                return
            end
            ns.db.features[opt.key] = state
            if opt.key == "teleportPrompt" and not state and ns.Teleport then
                ns.Teleport.Hide()
            elseif opt.key == "tankMark" and ns.Tools and ns.Tools.RefreshTankMark then
                ns.Tools.RefreshTankMark()
            end
        end)
    featuresPanel:SetPoint("TOPLEFT")

    -- === Метка танка + Воскрешение + Изобилие (кастомные секции) ===
    -- Заголовки с подчёркиванием; у «Метки танка» — крупный значок «инфо».
    -- Селекторы звука выстроены в ОБЩУЮ колонку: одинаковый левый край (сразу
    -- после подписи) и ширина до правого края окна; строки — в одну линию,
    -- селекторы повыше (в 1.5 раза).
    do
        local PANEL_W = 596
        local y = -featuresPanel:GetHeight() - 4

        -- Левый край колонки селекторов = сразу после самой длинной подписи.
        local probe = featuresPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        probe:SetText("Звук воскрешения")
        local COL_X = 12 + 26 + 4 + math.ceil(probe:GetStringWidth()) + 16
        probe:Hide()
        local SELW = (PANEL_W - 12) - COL_X
        local SELH = 39   -- ~1.5x прежней высоты (26)

        -- Заголовок секции: FFD100 + подчёркивание во всю ширину. infoText —
        -- крупный значок «i» рядом (как у кнопок макросов) с подсказкой.
        local function SectionHeader(title, infoText, yy)
            local hdr = featuresPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            hdr:SetPoint("TOPLEFT", 12, yy)
            hdr:SetText(C("FFD100", title))
            if infoText then
                local ib = CreateFrame("Button", nil, featuresPanel)
                ib:SetSize(28, 28)
                ib:SetPoint("LEFT", hdr, "RIGHT", 8, 0)
                local it = ib:CreateTexture(nil, "ARTWORK")
                it:SetAllPoints()
                it:SetTexture("Interface\\Common\\help-i")
                ib:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(title, 1, 1, 1)
                    GameTooltip:AddLine(infoText, 0.85, 0.85, 0.85, true)
                    GameTooltip:Show()
                end)
                ib:SetScript("OnLeave", function() GameTooltip:Hide() end)
            end
            local uline = featuresPanel:CreateTexture(nil, "ARTWORK")
            uline:SetColorTexture(1, 1, 1, 0.15)
            uline:SetHeight(1)
            uline:SetPoint("TOPLEFT", 12, yy - 20)
            uline:SetPoint("TOPRIGHT", -12, yy - 20)
            return yy - 32
        end

        -- Галка + подпись на текущем y; возвращает чекбокс.
        local function MakeCheck(featureKey, label, tip, onChange)
            local cb = ns.MakeCheckButton(featuresPanel)
            cb:SetSize(26, 26)
            cb:SetPoint("TOPLEFT", 12, y)
            cb.Text:SetText(label)
            cb.Text:SetFontObject("GameFontHighlight")
            cb:SetChecked(ns.db.features[featureKey] and true or false)
            cb:SetScript("OnClick", function(self)
                ns.db.features[featureKey] = self:GetChecked() and true or false
                if onChange then onChange(ns.db.features[featureKey]) end
            end)
            if tip then
                cb:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(label, 1, 1, 1)
                    GameTooltip:AddLine(tip, nil, nil, nil, true)
                    GameTooltip:Show()
                end)
                cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            end
            return cb
        end

        -- Строка «звук»: галка + подпись слева, селектор в колонке справа
        -- (COL_X … правый край, высота SELH). Галку центруем по высоте селектора.
        local function SoundRow(featureKey, label, tip, getName, applyFn, previewFn)
            local cb = MakeCheck(featureKey, label, tip)
            cb:ClearAllPoints()
            cb:SetPoint("TOPLEFT", 12, y - (SELH - 26) / 2)
            local function optsFn()
                local names = (ns.Tools and ns.Tools.GetSoundNames and ns.Tools.GetSoundNames()) or {}
                local opts = {}
                for i, n in ipairs(names) do opts[i] = { text = n, value = n } end
                if #opts == 0 then opts[1] = { text = "—", value = "None" } end
                return opts
            end
            local sel = MakeArrowSelector(featuresPanel, SELW, getName,
                function(v) applyFn(v); cb:SetChecked(true) end, optsFn,
                function(v) applyFn(v); cb:SetChecked(true); if previewFn then previewFn() end end, SELH)
            sel:SetPoint("TOPLEFT", featuresPanel, "TOPLEFT", COL_X, y)
            y = y - SELH - 10
        end

        -- 1) Метка танка — галка + выбор значка в одну строку (значок в колонке).
        y = SectionHeader("Метка танка",
            "Это тестовая функция, она может работать некорректно", y)
        MakeCheck("tankMark", "Метка танка",
            "Если ты танк, при проверке готовности по центру появляется иконка" ..
            " выбранного значка с подписью «Задать танку метку?». Клик ставит значок" ..
            " на себя. Иконку можно двигать в режиме редактирования.",
            function() if ns.Tools and ns.Tools.RefreshTankMark then ns.Tools.RefreshTankMark() end end)
        local MARK = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:16|t "
        local markOptions = {
            { text = MARK:format(8) .. "Череп",       value = 8 },
            { text = MARK:format(7) .. "Крест",       value = 7 },
            { text = MARK:format(6) .. "Квадрат",     value = 6 },
            { text = MARK:format(5) .. "Полумесяц",   value = 5 },
            { text = MARK:format(4) .. "Треугольник", value = 4 },
            { text = MARK:format(3) .. "Ромб",        value = 3 },
            { text = MARK:format(2) .. "Круг",        value = 2 },
            { text = MARK:format(1) .. "Звезда",      value = 1 },
        }
        local dd = MakeDropdown(featuresPanel, SELW,
            function() return ns.db.features.tankMarkIcon or 8 end,
            function(v)
                ns.db.features.tankMarkIcon = v
                if ns.Tools and ns.Tools.RefreshTankMark then ns.Tools.RefreshTankMark() end
            end,
            markOptions)
        dd:SetPoint("TOPLEFT", featuresPanel, "TOPLEFT", COL_X, y - 1)
        y = y - 38

        -- 2) Воскрешение
        y = SectionHeader("Воскрешение", nil, y)
        SoundRow("resurrectSoundOn", "Звук воскрешения",
            "Играет, когда на тебя применили воскрешение (окно «Воскреснуть»).",
            function() return (ns.Tools and ns.Tools.CurrentSoundName and ns.Tools.CurrentSoundName()) or "None" end,
            function(v) ns.db.features.resurrectSound = v; ns.db.features.resurrectSoundOn = true end,
            function() if ns.Tools and ns.Tools.PlayResurrectPreview then ns.Tools.PlayResurrectPreview() end end)

        -- 3) Изобилие
        local function AbundanceSoundName()
            local v = ns.db.features.abundanceSound
            if type(v) == "string" and v ~= "" then return v end
            return (ns.Tools and ns.Tools.DefaultSoundName and ns.Tools.DefaultSoundName()) or "None"
        end
        y = SectionHeader("Изобилие", nil, y)
        if ns.ProfessionQuests then
            MakeCheck("abundanceAuto", "Автоматизация Изобилия",
                "Берёт и сдаёт «Изобильные подношения». В окне Дандана запускает сбор" ..
                " за наибольшее доступное число фрагментов (8, 4, 2 или 1).")
            y = y - 30
        end
        SoundRow("abundanceSoundOn", "Звук изобилия",
            "Играет при завершении события «Сбор изобилия» (дан-дан).",
            AbundanceSoundName,
            function(v) ns.db.features.abundanceSound = v; ns.db.features.abundanceSoundOn = true end,
            function() if ns.Tools and ns.Tools.PlaySoundByName then ns.Tools.PlaySoundByName(AbundanceSoundName()) end end)

        y = SectionHeader("Кнопка миникарты", nil, y)
        local actions = ns.GetMinimapOptions()
        for _, gesture in ipairs(ns.MinimapGestures) do
            local key = gesture.key
            local label = featuresPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            label:SetPoint("TOPLEFT", 10, y - 4)
            label:SetText(gesture.text)
            local dropdown = MakeDropdown(featuresPanel, SELW,
                function() return ns.GetMinimapBinding(key) end,
                function(value) ns.SetMinimapBinding(key, value) end, actions)
            dropdown:SetPoint("TOPLEFT", COL_X, y)
            y = y - 27
        end
        featuresPanel:SetHeight(-y + 12)
    end

    -- Панель «Макросы»: матрица [иконка | РУ | ЕУ]; способности — сворачиваемые боксы.
    local macroPanel = CreateFrame("Frame", nil, container)
    macroPanel:SetSize(596, 380)
    macroPanel:SetPoint("TOPLEFT")
    do
        local PANEL_W, PAD = 596, 12
        local USABLE = PANEL_W - PAD * 2
        local y = -10

        -- Вводный текст
        local info = macroPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        info:SetPoint("TOPLEFT", PAD, y)
        info:SetPoint("TOPRIGHT", -PAD, y)
        info:SetJustifyH("LEFT")
        info:SetText("Кнопки ниже создают готовые макросы паладина в " .. C("FFD100", "ОБЩИХ") ..
            " макросах. Верхний ряд у способности — " .. C("FFD100", "РУ") .. ", нижний — " .. C("FFD100", "ЕУ") ..
            " (под язык клиента). После создания открой " .. C("FFFF00", "/macro") ..
            ", перетащи макрос на панель и, где нужно, замени " .. C("FFD100", "НИК_ИГРОКА") ..
            " и " .. C("FFD100", "ID_ПОТА") .. ".")
        y = y - math.ceil(info:GetStringHeight()) - 12

        -- «Баф паладина» (освятить оружие)
        local palCB = ns.MakeCheckButton(macroPanel)
        palCB:SetSize(26, 26)
        palCB:SetPoint("TOPLEFT", PAD, y)
        palCB:SetChecked(ns.db.features.paladinWeapon ~= false)
        palCB:SetScript("OnClick", function(self)
            ns.db.features.paladinWeapon = self:GetChecked() and true or false
            if ns.PaladinBuff and ns.PaladinBuff.Apply then ns.PaladinBuff.Apply() end
        end)
        palCB:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("Кузнец Света", 1, 1, 1)
            GameTooltip:AddLine("Кликабельная иконка. По клику накладывает " ..
                C("71D5FF", "[Обряд освящения]") .. ". Загружается только в героической ветке «Кузнец Света».",
                0.8, 0.8, 0.8, true)
            GameTooltip:Show()
        end)
        palCB:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local palLbl = macroPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        palLbl:SetPoint("LEFT", palCB, "RIGHT", 4, 0)
        palLbl:SetText("Кузнец Света - " .. C("71D5FF", "[Обряд освящения]"))
        y = y - 26 - 14

        -- Назначаем макросам имена по образцу: 1.0_RainonUI, 1.1_RainonUI, …
        -- (сквозной счётчик по вариантам: РУ, затем ЕУ).
        local n = 0
        for _, g in ipairs(MACRO_GROUPS) do
            for _, ab in ipairs(g.abilities) do
                for _, v in ipairs(ab.variants) do
                    v.mru = "1." .. n .. "_RainonUI"; n = n + 1
                    v.meu = "1." .. n .. "_RainonUI"; n = n + 1
                end
            end
        end

        -- Инфо-иконка «i» с подсказкой «принцип работы».
        local function MakeInfo(parent, desc)
            local b = CreateFrame("Button", nil, parent)
            b:SetSize(32, 32)
            local t = b:CreateTexture(nil, "ARTWORK")
            t:SetAllPoints()
            t:SetTexture("Interface\\Common\\help-i")
            b:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText("Принцип работы", 1, 1, 1)
                GameTooltip:AddLine(desc, 0.85, 0.85, 0.85, true)
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", function() GameTooltip:Hide() end)
            return b
        end

        local BTN_W, BTN_H, INFO_W, INNER_GAP, CELL_GAP = 116, 24, 32, 4, 8
        local CELL_W, ROW_STEP = INFO_W + INNER_GAP + BTN_W, 38

        -- Один ряд кнопок (РУ или ЕУ) внутри контейнера ability-body; перенос по
        -- ширине; координаты относительно parent. Возвращает нижний y.
        local function LayoutRow(parent, ab, langKey, startY)
            local x, yy, onLine = PAD, startY, false
            for _, v in ipairs(ab.variants) do
                if onLine and (x - PAD + CELL_W) > USABLE then
                    x, yy, onLine = PAD, yy - ROW_STEP, false
                end
                local infoB = MakeInfo(parent, v.desc)
                infoB:SetPoint("TOPLEFT", parent, "TOPLEFT", x, yy - (BTN_H - INFO_W) / 2)
                local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
                btn:SetSize(BTN_W, BTN_H)
                btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x + INFO_W + INNER_GAP, yy)
                btn:SetText(v.label[langKey])
                local mname = (langKey == "ru") and v.mru or v.meu
                local mbody = v[langKey]
                btn:SetScript("OnClick", function() CreateMacroSet({ { name = mname, body = mbody } }) end)
                x, onLine = x + CELL_W + CELL_GAP, true
            end
            return yy - ROW_STEP
        end

        -- Каждая способность — сворачиваемый бокс-плашка (как в «Скриптах»),
        -- повыше, чтобы вписалась иконка слева. Раскрытие показывает ряды РУ/ЕУ.
        local macroStartY = y
        local items = {}
        local BARH = 32
        local RelayoutMacros
        for _, g in ipairs(MACRO_GROUPS) do
            for _, ab in ipairs(g.abilities) do
                local bar, Update = MakeSpoilerBar(macroPanel, ab.name, ab.icon, BARH)
                local abody = CreateFrame("Frame", nil, macroPanel)
                abody:SetWidth(PANEL_W)
                local by = -6
                by = LayoutRow(abody, ab, "ru", by)
                by = LayoutRow(abody, ab, "eu", by)
                abody:SetHeight(math.max(1, -by))
                local item = { bar = bar, body = abody, Update = Update,
                               collapsed = true, h = -by }
                Update(true)
                abody:Hide()
                bar:SetScript("OnClick", function()
                    item.collapsed = not item.collapsed
                    Update(item.collapsed)
                    RelayoutMacros()
                end)
                items[#items + 1] = item
            end
        end

        -- Раскладка боксов сверху вниз; расстояние между ними как в «Скриптах».
        RelayoutMacros = function()
            local yy = macroStartY
            for _, it in ipairs(items) do
                it.bar:ClearAllPoints()
                it.bar:SetPoint("TOPLEFT", 8, yy)
                it.bar:SetPoint("TOPRIGHT", -8, yy)
                yy = yy - (it.bar:GetHeight() + 6)
                if it.collapsed then
                    it.body:Hide()
                else
                    it.body:Show()
                    it.body:ClearAllPoints()
                    it.body:SetPoint("TOPLEFT", 0, yy)
                    yy = yy - it.h - 8
                end
            end
            macroPanel:SetHeight(-yy + 16)
            if macroPanel:IsShown() then
                container:SetHeight(macroPanel:GetHeight())
            end
        end
        RelayoutMacros()
    end

    -- Панель «Ссылки»: кнопки во всю ширину (как в «Подземельях»), кнопка
    -- выделяет ссылку → копировать Ctrl+C.
    local linksPanel = CreateFrame("Frame", nil, container)
    linksPanel:SetSize(596, 230)
    linksPanel:SetPoint("TOPLEFT")
    do
        local PW, PAD = 596, 12
        local LINKS = {
            { name = "Описание аддона",  url = "https://publish.obsidian.md/sanctumoflight/1.+Реестр+данных/База+знаний/Настройка+аддонов/RainonUI" },
            { name = "Бусти",            url = "https://boosty.to/rainon" },
            { name = "Дискорд",          url = "https://discord.com/invite/yAhvHbM" },
            { name = "Отправить ошибку", url = "" },
        }
        local y = -14
        for _, link in ipairs(LINKS) do
            local btn = CreateFrame("Button", nil, linksPanel, "UIPanelButtonTemplate")
            btn:SetSize(160, 26)
            btn:SetPoint("TOPLEFT", PAD, y)
            btn:SetText(link.name)

            local box = CreateFrame("EditBox", nil, linksPanel, "InputBoxTemplate")
            box:SetHeight(24)
            box:SetPoint("LEFT", btn, "RIGHT", 16, 0)
            box:SetPoint("RIGHT", linksPanel, "RIGHT", -PAD, 0)
            box:SetAutoFocus(false)
            box:SetText(link.url)
            box:SetCursorPosition(0)
            box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
            box:SetScript("OnTextChanged", function(self, userInput)
                -- ссылку нельзя испортить: любой ввод возвращает текст
                if userInput then self:SetText(link.url); self:HighlightText() end
            end)
            box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
            box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

            btn:SetScript("OnClick", function()
                box:SetFocus()
                box:HighlightText()
            end)
            y = y - 34
        end
        local hint = linksPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        hint:SetPoint("TOPLEFT", PAD, y - 4)
        hint:SetText("Нажми на кнопку — ссылка выделится, скопируй её " ..
            C("FFFF00", "Ctrl+C") .. ".")
    end

    -- Панель «Подземелья»: описание модуля + галка «ВКЛ модуль», секция «Ссылки»
    -- и секция «Недельные маршруты» с матрицей подземелий. Заголовки — как в
    -- «Звуки». Выключенная галка кладёт серую плёнку на всё, кроме описания.
    local dungeonPanel = CreateFrame("Frame", nil, container)
    dungeonPanel:SetSize(596, 380)
    dungeonPanel:SetPoint("TOPLEFT")
    do
        local PW, PAD = 596, 12   -- на всю ширину окна (до вынесенной полосы прокрутки)
        local USABLE = PW - PAD * 2
        local y = -6
        local disableBtns = {}   -- кнопки/поля, которые гасим под плёнкой

        -- Заголовок секции в стиле «Звуки» (GameFontNormalLarge FFD100 + линия).
        local function Header(title, yy, note)
            local h = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            h:SetPoint("TOPLEFT", PAD, yy)
            h:SetText(C("FFD100", title))
            if note then  -- серая подпись справа от заголовка (напр. «Тестовая функция»)
                local hn = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                hn:SetPoint("BOTTOMLEFT", h, "BOTTOMRIGHT", 8, 1)
                hn:SetText(note)
                hn:SetTextColor(0.67, 0.67, 0.67)
            end
            local line = dungeonPanel:CreateTexture(nil, "ARTWORK")
            line:SetColorTexture(1, 1, 1, 0.15)
            line:SetHeight(1)
            line:SetPoint("TOPLEFT", PAD, yy - 20)
            line:SetPoint("TOPRIGHT", -PAD, yy - 20)
        end

        -- Описание модуля (на всю ширину, вверху).
        local intro = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        intro:SetPoint("TOPLEFT", PAD, y)
        intro:SetPoint("TOPRIGHT", -PAD, y)
        intro:SetJustifyH("LEFT")
        intro:SetText("Чтобы пользоваться этим разделом вам нужен аддон " .. C("FFD100", "MDT") ..
            ". Плагин к аддону позволяет новичкам лучше отслеживать противников по выбранному " ..
            "маршруту. Также вы можете дополнить важные описания к противникам по ссылке " ..
            C("FFD100", "«Дополнить аддон»") .. ".")
        y = y - math.ceil(intro:GetStringHeight()) - 12

        -- Галка «ВКЛ модуль» (по умолчанию включена). Управляет загрузкой
        -- подсказок MDT (MDTTooltip): выкл — не грузим лишние триггеры.
        local enableCB = ns.MakeCheckButton(dungeonPanel)
        enableCB:SetSize(26, 26)
        enableCB:SetPoint("TOPLEFT", PAD, y)
        enableCB:SetChecked(ns.db.features.dungeonModule ~= false)
        local enLbl = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        enLbl:SetPoint("LEFT", enableCB, "RIGHT", 4, 0)
        enLbl:SetText("ВКЛ модуль")
        y = y - 32

        -- Отсюда вниз ложится плёнка при выключенном модуле.
        local filmTopY = y

        -- === Секция «Ссылки» ===
        Header("Ссылки", y); y = y - 30
        local DLINKS = {
            { name = "Аддон",           url = "https://www.curseforge.com/wow/addons/mythic-dungeon-tools" },
            { name = "Плагин",          url = "https://www.curseforge.com/wow/addons/mdthelper" },
            { name = "Дополнить аддон", url = "https://forms.gle/uFkTUcRRTctfKxCLA" },
        }
        for _, link in ipairs(DLINKS) do
            local btn = CreateFrame("Button", nil, dungeonPanel, "UIPanelButtonTemplate")
            btn:SetSize(160, 26)
            btn:SetPoint("TOPLEFT", PAD, y)
            btn:SetText(link.name)
            local box = CreateFrame("EditBox", nil, dungeonPanel, "InputBoxTemplate")
            box:SetHeight(24)
            box:SetPoint("LEFT", btn, "RIGHT", 16, 0)
            box:SetPoint("RIGHT", dungeonPanel, "RIGHT", -PAD, 0)
            box:SetAutoFocus(false)
            box:SetText(link.url)
            box:SetCursorPosition(0)
            box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
            box:SetScript("OnTextChanged", function(self, userInput)
                if userInput then self:SetText(link.url); self:HighlightText() end
            end)
            box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
            box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
            btn:SetScript("OnClick", function() box:SetFocus(); box:HighlightText() end)
            disableBtns[#disableBtns + 1] = btn
            y = y - 34
        end

        -- Подсказка по копированию (буфер обмена аддонам недоступен —
        -- копируем через выделение + Ctrl+C).
        local hint = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        hint:SetPoint("TOPLEFT", PAD, y - 2)
        hint:SetText("Нажми на кнопку — ссылка выделится, скопируй её " .. C("FFFF00", "Ctrl+C") .. ".")
        y = y - 22

        -- === Секция «Недельные маршруты» ===
        Header("Недельные маршруты от @Rupi - |cFF9146FFhttps://www.twitch.tv/rupidk|r", y); y = y - 30



        local DUNGEONS = {
            { name = "Алтарь Клыков",      tele = 1286812, route = "!~MDT2~VZLLbtNAGIU1vowd33JrwAVeoiqbLKEJEFrR0EoVW8ceB4NjV75Uyc4zNq2Q2PECVeKgLhECqbCAV7Afhj0TiEK88MLnnP8/vz7NzXPLsW3HjN1o1jmIHetwb/j27GHwundqnRwZluV7ZygIHd/bZfz+heHG6NOhGQcB8qJh7LrC8frnNB656AK5YIg8NJk9CkNn7E2oESYv15Fe7I2R7w2sqZ4PQuQiM6J7sdA/p4vCj0tIeChcQYEDDM9KGPRN3/WDJ7a9j2xbThvNVg426krrIohFgYi1JcDMVnqf6jUhU5WOLCfU4zYzXToFiaoJWau505ZWJrsZtEd0kCiyQLS6nOr6nbsLOdPv67v6Pf2BRFhmq3ofzbcKu0jDIGcJYBj6KZUjbTvfJLu0gXknQLEmKZhh6eX5JrnKMqmqyApmWSLJeYeuWrvG3qqlSYU6BguWKKr6/5x/fBYVLmoKeI4ldW1ewVKjV1ZYqESWRAz4S8BwPAvzCgs1E8Qa5C8peFWri5jJKwDUrK61W5A06hLmlmJS4dHGoEH3JjeAQB4mKtnpiJiTkgoYPpGT4V9haLgoitDAs/35kRFH/sFKdbzx7+OKb025XoSmUe8kPnee+qM39A2FycAMkBEh6/Fs8cx0jTCkOdjzjAl6UVyXafGruC2vih/F5z7NuZNXenFdfCu+lGn5vrgtvpdZ+aH4WSbF1z8=" },
            { name = "Арена Шрама Бездны", tele = 1286804, route = "!~MDT2~XVLLbtNAFNWMH3HavOwoqUH8AMsqC5QlbQKEVm0ACbF17HFkcOzKjyjZzR0jISQWfELV0JQFC4RAKizgF8Yfw54xRGnCauaee865M2fm42PHc13PTv1k3jpMPefI3T9x0rvTe/NXB8eW44TBcxLFXhjcwmF/avkpWR7ZaRSRIBmmvl8/XRXP0pFPpsRHQxKQyfx+HHvjYCIaMX2yovTSYEzCYODMzMUgJj6xE+EL9f6ZMIrfX6GsUq1hVqmqUC1Rg/bt0A+jB67bIa6rQG2xAoqySzRACqs3LjZYHVIGdIkyhCWcIQlLxU7OJITXyq7QLncBYSYrdUCSWCqA1h7uqEOWSIDVNVhM6xBZYA1ANeGvgqwDagEyNoSF8wcNJBVUBbQNqevenLAr3Fsg39yjIJh3GMLmbUBi7k4Zs/KOaTJVaYNkiGj+Ma39YsKlzppGG/B/uVQEX5KXOmvoEtNKWyE1QdujmJW0Twg0TCVQBRmjrcx0qCu0SduAVLpHDahdIShhUFWo6FAzWFXbSk+B3SWiwku8kE63khv+LYaWT5KEDAI3vDi20iQ8LFAvGP8+3eo7M7mXkFnSe5qeeQ/D0UvxH2I6sCNiJcQ5mC8e2b4Vx4Kn9gJrQk74eZ7xX/w6f8N/8M99wfMnL0x+zr/xL3mWv+XX/Hv+On/Hf+aUf/0D" },
            { name = "Гробница Королей",   tele = 1286831, route = "!~MDT2~VVFNb9NAENWu185n00RtWvN1AIo4owipudIEGlpoAAlxdezZymjrrfwRpZyybhCtxIGfUCUtcEQIpMIB/sL6x3BnDVHiHEbamXnvzczbz48dl1LXjlh4VN+KXGfHeWNv8u3+5v3uk13Lcbj3EvzA5d4VzNt9i0VwsWNHvg9e2I0Yq+5NkxdRj0EfGHo2LbQibx+413EGtU4ADOxQiYhq+1Cxgg8TFGsEnxg5hEle19o2Z9x/SGkDKD2fZum7CfhtuVCslIhAepzLn2eQDdBHRDcQEVgTZDxjNRXPEGgyg9JeA5YFqsxrqXQDiiM1XSsIlFVtwpJAZYFKCp0XKCdQhkPpeAZtKtXqnJvuQ6l5J0bYvHpqpHcVdC1XmyOse6l+Taj+SalaK5aXKssKT7SL1RiTeqwT8+5s2n8rVmKMPtZjbKgOXrBlRWjrsaGvDRcdWRNoVaB1tcQn85pA5nUVGypuqLil4nbmnNSniWmq6s3M2NSs7r+kazEIQ+h4lI93rSjkW2nV9fb/7C30nQFphTAIW8+jQ/cR771Wfx0MO7YPVgjOg6PJts2sIFA4o+VZB/BUniXH8re8TN7Jn/JLW+HYwStTnsnv8mtynJzKS/kjGSXv5a9kKL/9BQ==" },
            { name = "Закоулок Душегубов", tele = 1286809, route = "!~MDT2~VZJPb9MwGMZlJ07SJk3TTQPvDxzhCqoE9AhrB2UT60BDcMwapwqkydQk03qz3awIiQMfYWLdnwMHhEAaHOArJB+GO+5USnv0+z7++Xke+eKp47mu1078uL+0nnjO5s7G7m58cOft63vJlu04YfCS9CIvDJZh2Diw/YScbbaTXo8EcSvxfbg9ObxI9nxyQHzQIgHp9h9GkdcJumIR0Z2JpJ4EHRIGTecQHzcj4pN2LLgMNvYFKPp4AbiMIFc1icsSYkDjEDTaoR/2Nly3Sly3TE16DlKrslCGHCkS1woykxWGJqqxpkbwbQbOwBBArSCpUKAkDqDMAKIzsCo5BUzRUkVCsjQDqAkEoqfgyCiZRR2mxYKhS1xRVfbfirtXJaMlBq4zgG9N5+PHq+QzoJBKFK8cQQnICK+y2Qg1otHCULlaIVoU+a4Jxho91zl+gO9XmGLQGZzrmiKilQr7qMTU0ZRUEw6sVNUKSpkBk+vF0fTW+F6JF40KU61ULxWNfyv77tiBlZYrljku8mSBAYOXrbmGR6bwtMhkfSjJSFHBXLGn+hCv4FW8hpfxDXyzNBetSkxRtcGBNJor0xgIUIWhMkOjuQZLHAq5qi0ytXU1b9k+iWPSDNzw05adxOH6eOoFnT/bc3vnUK7H5DCuP0/2vcfh3hvxjSLabPeIHRPnUf/kSdu3o0jolHpgd8mz7DgfZL+zy/xd9jP70hA6v/sKZ8fZ9+xrPsjfZ5fZjzzNP2S/cpp9+ws=" },
            { name = "Рубиновые Омуты",    tele = 393256, route = "!~MDT2~VZHLbtNQEIZ1bMe3GsilqcwrsCJEQsq2TQqhhQQqVWwde05ldGpXvkTtzuNYVEhIvEIV0gI7hEAqLOAVjh+GPSdRFJLlmf+bf+b88/mZ51PquylLLpp7qe8djI9bu8+PHo99GBw6nhcGxxDFfhjcl8KhG7IwGjoMkgT6AQ2nh06ahHvzqh+c/B1s6N650hs7LIXrAzeNIgiSYcqYPlg+jtIRgzEw8nJZ6KbBCYSB6LMf9GNg4CZiLOq9M9EWf/hEkEiFQWRJznWiIOktpu1T2gZKzczKZgSFplaUXNaW4lzqwLUqWrM1vg1KVnlrP7If2q1mvTFd0R3Ba0imK5aO2mAgmW0hMXNVtnIirVm3QQiSiYqF8pp9B2Z3BY+SJbb/T1MqaNlEYqGyojujhYliommhsaLn/I1tI7k3N9IsVHXcWapOazF54//VQiKKXCtIRVHrSG5quFNHaSMFE43qpGKIMdpsI4tqrmu1orll3Wkg+SJlcqZk20hql5pumI3qdlOsIOLdCKmbwHnSfZWe+U/C0RtxqjjruxE4CXi7Fx+fusyJY3FJtRs4p/CCX5UT/offlpf8F//aExw7fW3zK/6Dfysn5Tt+y3+WRfme/y4z/v0f" },
            { name = "Храм Сетралисс",     tele = 1286828, route = "!~MDT2~VZJBb9MwHMVlx3GytusK3VDQBEjjBBKHqaceYS1QNrECEnBNE3sKcpOpSab21r9XCZA48BEmWjqOCIE0OMBXcD4Md5ytdO3R7/9+70lP/vLEDzgPvFQkg42dNPB3+YC3XnXvh6y9vef6fhS+ZL04iMLrOGoeuSJln3e9tNdjYdJOhSjszx4v0o5gR0ygZzOhkYYHLApbfn+9FTPBvESHQKF5qKn44xRJ+xoG2wBMgJhQbHqRiHoPOa8xzseGXLGxrKzN1FyrM82sb2C5WjaAErBMScwFqsbGzk1Azi1Ac6quuVMEqxSQBcgGZMAlwjs15mwBmiK4SgFbYNhgLBSeX/FpMWctG2hJh28BWaisMwqWxqtFSS1LUtMGqwR0IYPzKQVqAbGleUnWL5qNEpiTMpCqDt4EPMdycOpsDtck+s+423lfdViRZqEMaLK0VmWEDUTWdH8Z8FhHIefOwgj5dBPH0eo9ibBzY366WG2ytJb2EEN7sAbwZHmru++oZZulQnHlClDn9ghhYrTPHW1XsCRhrZBHn/bcNIl2cjUID/7uL939PmkkrJ80nqeHwaOo80b/injY8nrMTZj/YDB+7Ak3jrWPNkK3y56qk+xY/VFn2Vv1S31tap/ovnbUifqhvmXH2Xt1pn5mo+yD+p0N1fd/" },
            { name = "Слепящая Долина",    tele = 1286801, route = "!~MDT2~XZFLb9NAFIVle+zEj7QhpXAr3khACxsgvLKEJkBoRFMQpbxx7HEwcuzKjyrZeRyqUAn+Q5UKC3YIgVRYwF+wfwx7xlUUNSxnzpnvnHvnc0PVdcdexa5nOvYc6zQ1x3Lcpmph38d123CGDTXwncXs1rTbf5cndL2Lqj7u+tUHwbp5x2m9xZrvhYuBqS91Fy++WWjMBytuUNtQrQDHS1rgutj2m4FloeXR4WHQsvAGtpgmtnGnd9PzzLbdoYIXrows1cBuY8emYTCse9iiGbQrQbV1CvI+xkxfVgrsezgCR+EYnICTcApOw3Eu4hAirECNe51vG0YZG0bMRKUZdgCXoQyP4DGswho84SJJ5IkokNzImzkrOGY34QpchWtwHW5wES8ggniSE4i4D1nGFFmcpsgFOA8X4AychXMwjwg3ZlUoTSC8HA7H74xWGRcI84UhMEdTXsAzeAlP4TkXKTIiPE8kIcyRYn4clTUq4+G+4AouESbOkQN5IkkTPsMQNw+VDs7OKBHiYnYLXsFrUKEFBmjQBh1wPtuZFEmykmXJY2qltTeOmGcHeZGqhakxNgML4WHC5PqI5XZ4wimEHanqpazQJyZkw4ll50I5jIV+YUrhoumiEqL/FiyH93TTMEwtsPzebF1zsepj/VZv565mqZ5Hv1yo2moH30+2037yJ9lNB8mv5GuN+qzOGiTbyY/kW9pPt5Ld5Gf6Lv2Q/E7D5Ps/" },
            { name = "Берлога Налоракка",  tele = 1286807, route = "!~MDT2~VZLNbtNAFIU19vgvdZLaJY15jCpikSU0aQmtSCgIsXXscWTk2FFsV81u7qQIIbHiCUrapFkiBFJhAa9gPwx7JiUK8epq5t7vnNGZu3zm+p7nO2mQTGqHqe+edF89GvlHk/jAPju1XTcKX5Nx7EfhQyHqOVEQjXt2QJKEdEIvmp3aaRIdrm79cPCnW+i7F7h9bgcpWZw46XhMwqSXBoHZXR9epv2AnJMA9UhIhpPHcewPwiFvxPTFeqSVhgMShVzJ+tyJSUCchD8EzPaIC8WflghEgWFRvMSiLGHavrc/8rwG8TwDhCq1LEBLRAWQRKYqGCTLogbDUpXp5fX0arZJuJQiMEUWWUnDoG4pNYhBq8zc41LSAoFsTEuqVqUbusl5vDKSbxFIAmgi7N6fler/B3n9BrneMmyQXUAGnQtML4nvTKP2YA9TA/Qt3yZZyMwwDbqFcSdWrWhUoXOZCUgBpDIkbKAmd9EA3WyIFVMCJE9VWVE5w0GVydK6bx+sfDQmYa6mlxWQSiAUMtRAmRVikgDNCtmYgBY7TBTKgPYBVQDVARWiuakwQdRBrPNSiON2h/9DmaM6r4VoKoDrgPc5MFdobaP3LxQeE20l5CJpnaUj/zjqv+VLEdOOMyZ2Qtwnk+unTmDHMd8ZuRXaQ/I8u8qn2e/sLn+f/cy+tPlcMHxjZVfZ9+xrPs0/ZHfZj/wy/5j9ymn27S8=" },
        }
        local COLS, COL_GAP, ICON, ROWH = 2, 10, 22, 30
        local cellW = (USABLE - COL_GAP * (COLS - 1)) / COLS
        local btnW = cellW - ICON - 6
        for i, d in ipairs(DUNGEONS) do
            local idx = i - 1
            local col = idx % COLS
            local row = math.floor(idx / COLS)
            local cellX = PAD + col * (cellW + COL_GAP)
            local cy = y - row * ROWH
            local ic = dungeonPanel:CreateTexture(nil, "ARTWORK")
            ic:SetSize(ICON, ICON)
            ic:SetPoint("TOPLEFT", dungeonPanel, "TOPLEFT", cellX, cy)
            ic:SetTexture((ns.GetSpellTexture and ns.GetSpellTexture(d.tele)) or 132327)
            ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            local btn = CreateFrame("Button", nil, dungeonPanel, "UIPanelButtonTemplate")
            btn:SetSize(btnW, 24)
            btn:SetPoint("TOPLEFT", ic, "TOPRIGHT", 6, 1)
            btn:SetText(d.name)
            local route = d.route
            btn:SetScript("OnClick", function()
                if ns.Integrations and ns.Integrations.ShareMDTRoute then
                    ns.Integrations.ShareMDTRoute(route)
                end
            end)
            disableBtns[#disableBtns + 1] = btn
        end
        local rows = math.ceil(#DUNGEONS / COLS)
        y = y - rows * ROWH - 12
        -- Низ MDT-контента: плёнка «Модуль выключен» кроет ровно до сюда, чтобы
        -- секция «Оповещение танка» ниже оставалась активной (к MDT не привязана).
        local mdtBottomY = y

        -- === Секция «Оповещение танка» (анонс типа урона по таймерам BigWigs) ===
        -- Независима от «ВКЛ модуль» (MDT). Галка «ВКЛ анонс», затем строчка звука
        -- (галка + селектор во всю ширину, как в «Удобствах»). Дефолт — «RainonUI: Босс».
        Header("Оповещение танка", y); y = y - 30

        local adesc = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        adesc:SetPoint("TOPLEFT", PAD, y)
        adesc:SetPoint("TOPRIGHT", -PAD, y)
        adesc:SetJustifyH("LEFT")
        adesc:SetText("За заданное время до удара показывает виджет: иконка танка, тип урона и " ..
            "обратный отсчёт. Таймеры берём из " .. C("FFD100", "BigWigs") ..
            ". Двигается в режиме редактирования (X, Y, размер).")
        y = y - math.ceil(adesc:GetStringHeight()) - 8

        -- Галка «ВКЛ анонс» (по умолчанию включена).
        local annCB = ns.MakeCheckButton(dungeonPanel)
        annCB:SetSize(26, 26)
        annCB:SetPoint("TOPLEFT", PAD, y)
        annCB:SetChecked(ns.db.features.dungeonAnnounceOn ~= false)
        annCB.Text:SetText("ВКЛ анонс")
        annCB.Text:SetFontObject("GameFontHighlight")
        annCB:SetScript("OnClick", function(self)
            ns.db.features.dungeonAnnounceOn = self:GetChecked() and true or false
            ns.Tools.UpdateAnnounce()
        end)

        -- Галка «Другие роли» справа от «ВКЛ анонс»: вкл — анонс работает и для
        -- хила/дд; выкл — только для танка (по умолчанию ВЫКЛ).
        local rolesCB = ns.MakeCheckButton(dungeonPanel)
        rolesCB:SetSize(26, 26)
        rolesCB:SetPoint("TOPLEFT", PAD + 150, y)
        rolesCB:SetChecked(ns.db.features.dungeonAnnounceOtherRoles and true or false)
        rolesCB.Text:SetText("Другие роли")
        rolesCB.Text:SetFontObject("GameFontHighlight")
        rolesCB:SetScript("OnClick", function(self)
            ns.db.features.dungeonAnnounceOtherRoles = self:GetChecked() and true or false
        end)

        -- Ползунок «Анонс за» (1–5 с, шаг 1) СПРАВА от «Другие роли». Задаёт, за
        -- сколько секунд до удара показывать виджет (`dungeonAnnounceLead`; читает
        -- Tools.lua `LeadSeconds`). Стиль — штатный настроечный `MinimalSlider
        -- WithSteppers` (стрелки ◄ ►, как в опциях игры); фолбэк — классический.
        do
            local rowMid = y - 13
            local function getLead()
                local v = ns.db and ns.db.features and tonumber(ns.db.features.dungeonAnnounceLead) or 5
                if v < 1 then v = 1 elseif v > 5 then v = 5 end
                return math.floor(v + 0.5)
            end
            local function setLead(v)
                v = math.floor((tonumber(v) or 5) + 0.5)
                if v < 1 then v = 1 elseif v > 5 then v = 5 end
                if ns.db and ns.db.features then ns.db.features.dungeonAnnounceLead = v end
                return v
            end
            local lbl = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            lbl:SetPoint("LEFT", dungeonPanel, "TOPLEFT", PAD + 272, rowMid)
            lbl:SetText("Анонс за:")

            local valFS = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            local function refreshVal() valFS:SetText(getLead() .. " с") end


            local slider
            local ok = pcall(function()
                assert(MinimalSliderWithSteppersMixin, "no MinimalSliderWithSteppers")
                slider = CreateFrame("Slider", nil, dungeonPanel, "MinimalSliderWithSteppersTemplate")
                slider:SetPoint("LEFT", lbl, "RIGHT", 12, 0)
                slider:SetWidth(150)
                slider:Init(getLead(), 1, 5, 4, nil)   -- steps = (5-1)/1 = 4
                slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged,
                    function(_, value) setLead(value); refreshVal() end, slider)
            end)

            if ok and slider then
                valFS:SetPoint("LEFT", slider, "RIGHT", 12, 0)
                refreshVal()
            else
                -- 2) Фолбэк: классический слайдер + стрелки.
                if slider then slider:Hide() end
                local s = CreateFrame("Slider", nil, dungeonPanel, "UISliderTemplate")
                s:SetSize(120, 16); s:SetPoint("LEFT", lbl, "RIGHT", 26, 0)
                s:SetOrientation("HORIZONTAL"); s:SetMinMaxValues(1, 5)
                s:SetValueStep(1); s:SetObeyStepOnDrag(true)
                if s.Low then s.Low:SetText("") end
                if s.High then s.High:SetText("") end
                if s.Text then s.Text:SetText("") end
                s:SetValue(getLead()); refreshVal()
                s:SetScript("OnValueChanged", function(_, v) setLead(v); refreshVal() end)
                local lb = CreateFrame("Button", nil, dungeonPanel, "UIPanelButtonTemplate")
                lb:SetSize(20, 18); lb:SetText("<"); lb:SetPoint("RIGHT", s, "LEFT", -4, 0)
                lb:SetScript("OnClick", function() s:SetValue(getLead() - 1) end)
                local rb = CreateFrame("Button", nil, dungeonPanel, "UIPanelButtonTemplate")
                rb:SetSize(20, 18); rb:SetText(">"); rb:SetPoint("LEFT", s, "RIGHT", 4, 0)
                rb:SetScript("OnClick", function() s:SetValue(getLead() + 1) end)
                valFS:SetPoint("LEFT", rb, "RIGHT", 6, 0)
            end
        end
        y = y - 34

        -- Строчка «Звук анонса»: галка слева + селектор в колонке справа (высота
        -- SELH, как у звуковых строк «Удобств»). Дефолт — «RainonUI: Босс».
        do
            local SELH = 39
            local probe = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            probe:SetText("Звук анонса"); probe:Hide()
            local COL_X = PAD + 26 + 4 + math.ceil(probe:GetStringWidth()) + 16
            local SELW = (PW - PAD) - COL_X

            local sndCB = ns.MakeCheckButton(dungeonPanel)
            sndCB:SetSize(26, 26)
            sndCB:SetPoint("TOPLEFT", PAD, y - (SELH - 26) / 2)
            sndCB.Text:SetText("Звук анонса")
            sndCB.Text:SetFontObject("GameFontHighlight")
            sndCB:SetChecked(ns.db.features.dungeonAnnounceSoundOn and true or false)
            sndCB:SetScript("OnClick", function(self)
                ns.db.features.dungeonAnnounceSoundOn = self:GetChecked() and true or false
            end)

            local function AnnSoundName()
                return (ns.Tools and ns.Tools.DungeonAnnounceSoundName
                    and ns.Tools.DungeonAnnounceSoundName()) or "None"
            end
            local function annOpts()
                local names = (ns.Tools and ns.Tools.GetSoundNames and ns.Tools.GetSoundNames()) or {}
                local opts = {}
                for i, n in ipairs(names) do opts[i] = { text = n, value = n } end
                if #opts == 0 then opts[1] = { text = "—", value = "None" } end
                return opts
            end
            local annSel = MakeArrowSelector(dungeonPanel, SELW, AnnSoundName,
                function(v)
                    ns.db.features.dungeonAnnounceSound = v
                    ns.db.features.dungeonAnnounceSoundOn = true
                    sndCB:SetChecked(true)
                end, annOpts,
                function(v)
                    ns.db.features.dungeonAnnounceSound = v
                    ns.db.features.dungeonAnnounceSoundOn = true
                    sndCB:SetChecked(true)
                    if ns.Tools and ns.Tools.PlayDungeonAnnouncePreview then
                        ns.Tools.PlayDungeonAnnouncePreview()
                    end
                end, SELH)
            annSel:SetPoint("TOPLEFT", dungeonPanel, "TOPLEFT", COL_X, y)
            y = y - SELH - 14
        end

        -- === Секция «Напоминание о талантах» (ТЕСТОВЫЙ модуль, только паладин) ===
        -- Идея из MythicPlusUtility: перед подземельем напоминаем про важные
        -- полезные таланты. Галка «Напоминание о талантах» + пояснение. Само окно
        -- (ButtonFrameTemplate) строит TalentReminder.lua; тест — из «Тестера»
        -- («Подземелья → Напоминание о талантах») или командой /rstalent.
        Header("Напоминание о талантах", y, "Тестовая функция"); y = y - 30

        local tdesc = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        tdesc:SetPoint("TOPLEFT", PAD, y)
        tdesc:SetPoint("TOPRIGHT", -PAD, y)
        tdesc:SetJustifyH("LEFT")
        tdesc:SetText("При входе в подземелье показывает окно с важными талантами " ..
            C("FFD100", "паладина") .. ", если чего-то не хватает. Открыть вручную — " ..
            C("FFFF00", "/rstalent") .. ".")
        y = y - math.ceil(tdesc:GetStringHeight()) - 8

        local talCB = ns.MakeCheckButton(dungeonPanel)
        talCB:SetSize(26, 26)
        talCB:SetPoint("TOPLEFT", PAD, y)
        talCB:SetChecked(ns.db.features.talentReminder and true or false)
        talCB.Text:SetText("Напоминание о талантах")
        talCB.Text:SetFontObject("GameFontHighlight")
        talCB:SetScript("OnClick", function(self)
            ns.db.features.talentReminder = self:GetChecked() and true or false
        end)
        y = y - 34

        -- === Секция «Опрос ключей» (ТЕСТОВЫЙ модуль) ===
        -- Ключи группы берём через LibKeystone (её тянет BigWigs). По кнопке
        -- «Опрос» окно рассылает список ключей, у всех с RainonUI оно авто-
        -- открывается и они голосуют. Галка = участвовать (авто-открытие).
        -- Само окно (ButtonFrameTemplate) строит KeystonePoll.lua; тест — из
        -- «Тестера» («Подземелья → Опрос ключей») или командой /rspoll.
        Header("Опрос ключей", y, "Тестовая функция"); y = y - 30

        local kdesc = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        kdesc:SetPoint("TOPLEFT", PAD, y)
        kdesc:SetPoint("TOPRIGHT", -PAD, y)
        kdesc:SetJustifyH("LEFT")
        kdesc:SetText("Собирает ключи группы (нужен " .. C("FFD100", "BigWigs") ..
            " у игроков) и голосует, какое подземелье бежать. Окно опроса — " ..
            C("FFFF00", "/rspoll") .. ".")
        y = y - math.ceil(kdesc:GetStringHeight()) - 8

        local pollCB = ns.MakeCheckButton(dungeonPanel)
        pollCB:SetSize(26, 26)
        pollCB:SetPoint("TOPLEFT", PAD, y)
        pollCB:SetChecked(ns.db.features.keystonePoll and true or false)
        pollCB.Text:SetText("Участвовать в опросах (авто-открытие)")
        pollCB.Text:SetFontObject("GameFontHighlight")
        pollCB:SetScript("OnClick", function(self)
            ns.db.features.keystonePoll = self:GetChecked() and true or false
        end)
        y = y - 34

        local pollBtn = CreateFrame("Button", nil, dungeonPanel, "UIPanelButtonTemplate")
        pollBtn:SetSize(200, 24)
        pollBtn:SetPoint("TOPLEFT", PAD, y)
        pollBtn:SetText("Открыть окно опроса")
        pollBtn:SetScript("OnClick", function()
            if ns.KeystonePoll and ns.KeystonePoll.Show then ns.KeystonePoll.Show() end
        end)
        y = y - 34

        -- === Секция «Напоминание: Сменить ключ?» (ТЕСТОВЫЙ модуль) ===
        -- Экранный текст после ключа: «Сменить ключ» (пройден в тайм и свой ключ
        -- ≤ пройденного) и «Этот ключ не нужен группе!» (по голосованию реролла).
        -- Окно «Нужно/Не нужно» — отдельное (KeyReroll.lua). Двигается в EditMode.
        Header("Напоминание: Сменить ключ?", y, "Тестовая функция"); y = y - 30

        local rrdesc = dungeonPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        rrdesc:SetPoint("TOPLEFT", PAD, y)
        rrdesc:SetPoint("TOPRIGHT", -PAD, y)
        rrdesc:SetJustifyH("LEFT")
        rrdesc:SetText("После ключа подскажет сменить его (пройден в тайм и ключ не вырос) " ..
            "и что подземелье не нужно группе. Окно голосования — " .. C("FFFF00", "/rsreroll") ..
            ". Текст двигается в режиме редактирования.")
        y = y - math.ceil(rrdesc:GetStringHeight()) - 8

        local rrCB = ns.MakeCheckButton(dungeonPanel)
        rrCB:SetSize(26, 26)
        rrCB:SetPoint("TOPLEFT", PAD, y)
        rrCB:SetChecked(ns.db.features.keyReroll and true or false)
        rrCB.Text:SetText("Напоминание о смене ключа")
        rrCB.Text:SetFontObject("GameFontHighlight")
        rrCB:SetScript("OnClick", function(self)
            ns.db.features.keyReroll = self:GetChecked() and true or false
            if ns.KeyReroll and ns.KeyReroll.UpdateChecks then ns.KeyReroll.UpdateChecks() end
        end)
        y = y - 34

        -- Тест-диагностика проверки ключа: на пройденном подземелье окошко с
        -- конвейером (событие → чтение нового ключа → вердикт), чтобы понять, где
        -- обрывается «Сменить ключ». По умолчанию ВЫКЛ.
        local rrTestCB = ns.MakeCheckButton(dungeonPanel)
        rrTestCB:SetSize(26, 26)
        rrTestCB:SetPoint("TOPLEFT", PAD, y)
        rrTestCB:SetChecked(ns.db.features.keyRerollEndTest and true or false)
        rrTestCB.Text:SetText("Тест: проверка ключа (диагностика)")
        rrTestCB.Text:SetFontObject("GameFontHighlight")
        rrTestCB:SetScript("OnClick", function(self)
            ns.db.features.keyRerollEndTest = self:GetChecked() and true or false
            if ns.KeyReroll and ns.KeyReroll.UpdateChecks then ns.KeyReroll.UpdateChecks() end
        end)
        y = y - 34

        local rrBtn = CreateFrame("Button", nil, dungeonPanel, "UIPanelButtonTemplate")
        rrBtn:SetSize(220, 24)
        rrBtn:SetPoint("TOPLEFT", PAD, y)
        rrBtn:SetText("Окно: Нужно / Не нужно")
        rrBtn:SetScript("OnClick", function()
            if ns.KeyReroll and ns.KeyReroll.ShowWindow then ns.KeyReroll.ShowWindow() end
        end)
        y = y - 34

        dungeonPanel:SetHeight(-y + 12)

        -- Серая «плёнка» ТОЛЬКО на MDT-часть (от галки «ВКЛ модуль» до конца
        -- «Недельных маршрутов»); секция «Оповещение танка» ниже — вне плёнки.
        local film = CreateFrame("Frame", nil, dungeonPanel)
        film:SetPoint("TOPLEFT", dungeonPanel, "TOPLEFT", 0, filmTopY)
        film:SetPoint("BOTTOMRIGHT", dungeonPanel, "TOPRIGHT", 0, mdtBottomY)
        film:SetFrameLevel(dungeonPanel:GetFrameLevel() + 20)
        film:EnableMouse(true)
        local ftex = film:CreateTexture(nil, "OVERLAY")
        ftex:SetAllPoints()
        ftex:SetColorTexture(0, 0, 0, 0.55)
        local flbl = film:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        flbl:SetPoint("TOP", film, "TOP", 0, -16)
        flbl:SetText(C("AAAAAA", "Модуль выключен"))

        local function ApplyModule()
            local on = ns.db.features.dungeonModule ~= false
            film:SetShown(not on)
            for _, b in ipairs(disableBtns) do
                if on then b:Enable() else b:Disable() end
            end
            if ns.MDTNotes and ns.MDTNotes.Refresh then ns.MDTNotes.Refresh() end
        end
        enableCB:SetScript("OnClick", function(self)
            ns.db.features.dungeonModule = self:GetChecked() and true or false
            ApplyModule()
        end)
        ApplyModule()
    end

    -- Панель «Звуки» (приглушение) строит модуль SoundMute. Модуль лежит в
    -- отдельном блоке .toc — если его отключить (#), вкладки просто не будет,
    -- а всё окно продолжит работать как прежде.
    -- Панель «Тест»: экспериментальные функции/оформление (в разработке).
    local testPanel = CreateFrame("Frame", nil, container)
    testPanel:SetSize(596, 200)
    testPanel:SetPoint("TOPLEFT")
    do
        local PAD = 12
        local y = -6
        local function Header(title, yy, note)
            local h = testPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            h:SetPoint("TOPLEFT", PAD, yy)
            h:SetText(C("FFD100", title))
            if note then
                local n = testPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
                n:SetPoint("LEFT", h, "RIGHT", 8, 0)
                n:SetText(note)
            end
            local line = testPanel:CreateTexture(nil, "ARTWORK")
            line:SetColorTexture(1, 1, 1, 0.15)
            line:SetPoint("TOPLEFT", PAD, yy - 20)
            line:SetPoint("TOPRIGHT", -PAD, yy - 20)
            line:SetHeight(1)
            return h
        end

        -- Заголовок: «[Божественный резонанс]» — в цвете спелл-линка (как способности),
        -- при наведении — игровая подсказка способности (ID 386738).
        local RES_SPELL = 386738
        local resName = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(RES_SPELL)) or "Божественный резонанс"
        local hFS = Header("Полоса танка для таланта " .. "|cff71d5ff[" .. resName .. "]|r", y, "Тестовая функция")
        y = y - 30
        if hFS then
            local hover = CreateFrame("Frame", nil, testPanel)
            hover:SetPoint("TOPLEFT", hFS, "TOPLEFT", 0, 0)
            hover:SetPoint("BOTTOMRIGHT", hFS, "BOTTOMRIGHT", 0, 0)
            hover:EnableMouse(true)
            hover:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetSpellByID(RES_SPELL)
                GameTooltip:Show()
            end)
            hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end

        local d = testPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        d:SetPoint("TOPLEFT", PAD, y); d:SetPoint("TOPRIGHT", -PAD, y); d:SetJustifyH("LEFT")
        d:SetText("Удобное отслеживание |cff71d5ff[Божественного резонанса]|r в виде полосы с засечками. " ..
            "Работает в специализациях Свет и Защита.")
        y = y - math.ceil(d:GetStringHeight()) - 10

        local cb = ns.MakeCheckButton(testPanel)
        cb:SetSize(26, 26)
        cb:SetPoint("TOPLEFT", PAD, y)
        cb:SetChecked(ns.db.features.testBar and true or false)
        cb.Text:SetText("ВКЛ полоску")
        cb.Text:SetFontObject("GameFontHighlight")
        cb:SetScript("OnClick", function(self)
            ns.db.features.testBar = self:GetChecked() and true or false
            if ns.TestBar and ns.TestBar.Refresh then ns.TestBar.Refresh() end
        end)
        y = y - 34

        -- Показывать/скрывать иконку полосы.
        local iconCB = ns.MakeCheckButton(testPanel)
        iconCB:SetSize(26, 26)
        iconCB:SetPoint("TOPLEFT", PAD, y)
        iconCB:SetChecked(not (ns.db.features.testBarIcon == false))
        iconCB.Text:SetText("Показывать иконку")
        iconCB.Text:SetFontObject("GameFontHighlight")
        iconCB:SetScript("OnClick", function(self)
            ns.db.features.testBarIcon = self:GetChecked() and true or false
            if ns.TestBar and ns.TestBar.Refresh then ns.TestBar.Refresh() end
        end)
        y = y - 34

        -- Цвет полосы — современное выпадающее меню (название в своём цвете).
        local function ColorHex(rgb)
            return string.format("%02x%02x%02x",
                math.floor(rgb[1] * 255 + 0.5), math.floor(rgb[2] * 255 + 0.5), math.floor(rgb[3] * 255 + 0.5))
        end
        local colorLabel = testPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        colorLabel:SetPoint("TOPLEFT", PAD, y - 4)
        colorLabel:SetText("Цвет полосы:")
        local okDD, colorDD = pcall(CreateFrame, "DropdownButton", nil, testPanel, "WowStyle1DropdownTemplate")
        if okDD and colorDD then
            colorDD:SetPoint("LEFT", colorLabel, "RIGHT", 10, 0)
            colorDD:SetWidth(160)
            colorDD:SetupMenu(function(_dd, root)
                for _, e in ipairs(ns.TestBar and ns.TestBar.COLORS or {}) do
                    local key = e.key
                    root:CreateRadio("|cff" .. ColorHex(e.rgb) .. e.name .. "|r",
                        function() return (ns.db.features.testBarColor or "pink") == key end,
                        function()
                            ns.db.features.testBarColor = key
                            if ns.TestBar and ns.TestBar.Refresh then ns.TestBar.Refresh() end
                            return MenuResponse.Refresh
                        end)
                end
            end)
        end
        y = y - 40

        local btn = CreateFrame("Button", nil, testPanel, "UIPanelButtonTemplate")
        btn:SetSize(220, 24)
        btn:SetPoint("TOPLEFT", PAD, y)
        btn:SetText("Предпросмотр полоски")
        btn:SetScript("OnClick", function()
            if ns.TestBar and ns.TestBar.Test then ns.TestBar.Test() end
        end)
        y = y - 34

        -- ── «Очередь заказов» (OrderQueue.lua, тестовый модуль) ──
        y = y - 10
        Header("Очередь заказов", y)
        y = y - 30
        local od = testPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        od:SetPoint("TOPLEFT", PAD, y); od:SetPoint("TOPRIGHT", -PAD, y); od:SetJustifyH("LEFT")
        od:SetText("Окно справа от окна профессии: заказы покровителей и кнопка «Дальше» " ..
            "для принятия и изготовления заказа. Без CraftSim; цены — из Auctionator.")
        y = y - math.ceil(od:GetStringHeight()) - 10

        -- (02.11) галка «включить» перенесена во вкладку «Профессии»
        local onote = testPanel:CreateFontString(nil, "OVERLAY", "GameFontDisable")
        onote:SetPoint("TOPLEFT", PAD, y)
        onote:SetText("Включается галкой «Очередь заказов» во вкладке «Профессии».")
        y = y - 24

        -- Пропуск кнопок заказа (как в No Mats No Make). Хранятся в RainonUIOrdersDB.settings.
        local function OQSet() RainonUIOrdersDB = RainonUIOrdersDB or {}; RainonUIOrdersDB.settings = RainonUIOrdersDB.settings or {}; return RainonUIOrdersDB.settings end
        for _, d in ipairs({
            { "skipOwnReagent", "Сам подтверждать «свои реагенты»" },
            { "skipComplete",   "Сам сдавать заказ (кнопка «Завершить заказ»)" },
        }) do
            local key = d[1]
            local scb = ns.MakeCheckButton(testPanel)
            scb:SetSize(26, 26)
            scb:SetPoint("TOPLEFT", PAD + 20, y)
            scb:SetChecked(OQSet()[key] ~= false)
            scb.Text:SetText(d[2])
            scb.Text:SetFontObject("GameFontHighlight")
            scb:SetScript("OnClick", function(self) OQSet()[key] = self:GetChecked() and true or false end)
            y = y - 28
        end
        y = y - 6

        local obtn = CreateFrame("Button", nil, testPanel, "UIPanelButtonTemplate")
        obtn:SetSize(220, 24)
        obtn:SetPoint("TOPLEFT", PAD, y)
        obtn:SetText("Открыть очередь")
        obtn:SetScript("OnClick", function()
            if ns.OrderQueue and ns.OrderQueue.Toggle then ns.OrderQueue.Toggle() end
        end)
        y = y - 34

        testPanel:SetHeight(-y + 12)
    end

    local mutePanel
    if ns.SoundMute and ns.SoundMute.BuildPanel then
        mutePanel = ns.SoundMute.BuildPanel(container)
        mutePanel:SetPoint("TOPLEFT")
    end

    local PANELS = {
        { panel = hidePanel,
          intro = "Отметь элементы интерфейса, которые нужно скрыть." },
        { panel = toolsPanel,
          intro = "Игровые инструменты: стикеры сбора рейда, напоминания и оповещения." },
        { panel = profPanel,
          intro = "" },
        { panel = featuresPanel,
          intro = "" },
        { panel = macroPanel,
          intro = "" },
        { panel = linksPanel,
          intro = "Приветствую всех пользователей аддона, на данный момент я активно тестирую функции и дизайн, если вы найдете ошибки, то присылайте по ссылке указанной ниже." },
        { panel = dungeonPanel,
          intro = "" },
    }
    if mutePanel then
        PANELS[#PANELS + 1] = { panel = mutePanel,
            intro = "Приглушение отдельных звуков. Действует на всех персонажей аккаунта." }
    end
    local testIndex = #PANELS + 1
    PANELS[testIndex] = { panel = testPanel,
        intro = "Тестовые функции и оформление — в разработке." }

    local tabs = {}
    local function SelectTab(index)
        f.selectedTab = index
        for i, tab in ipairs(tabs) do
            tab.SelectedTexture:SetShown(i == index)
        end
        for i, entry in ipairs(PANELS) do
            entry.panel:SetShown(i == index)
        end
        container:SetHeight(PANELS[index].panel:GetHeight())
        intro:SetText(PANELS[index].intro)
        -- Вводный текст на вкладке «Тест» — по центру, на остальных — слева.
        intro:SetJustifyH(PANELS[index].panel == testPanel and "CENTER" or "LEFT")
        -- На вкладке «Скрипты» сверху две кнопки, поэтому пояснение сдвигаем
        -- ниже них; на остальных вкладках кнопок нет и текст вверху.
        local isHide = (index == 1)
        setupBtn:SetShown(isHide)
        resetBtn:SetShown(isHide)
        intro:ClearAllPoints()
        if isHide then
            UpdateSetupBtn()
            intro:SetPoint("TOPLEFT", 16, -60)
            intro:SetPoint("TOPRIGHT", -16, -60)
        else
            intro:SetPoint("TOPLEFT", 16, -34)
            intro:SetPoint("TOPRIGHT", -16, -34)
        end
        local panel = PANELS[index].panel
        local topY = -78
        if panel == profPanel then
            topY = -24
        elseif panel == dungeonPanel or panel == macroPanel or panel == featuresPanel then
            topY = -44
        end
        scroll:SetPoint("TOPLEFT", 12, topY)
        if scroll.ScrollBar then
            scroll.ScrollBar:SetPoint("TOPLEFT", f, "TOPRIGHT", 6, topY)
        end
        scroll:SetVerticalScroll(0)
    end

    -- Боковые вкладки слева: квадратные ячейки вплотную к рамке окна,
    -- как вкладки гильдейского банка (чёрная подложка + иконка +
    -- слот-рамка UI-Quickslot2 + подсветка выбора CheckButtonHilight).
    -- index — логический (для PANELS/SelectTab), slot — номер иконки и место в ленте.
    local function MakeTab(index, tooltip, slot)
        slot = slot or index
        local tab = CreateFrame("Button", nil, f)
        tab:SetSize(36, 36)
        tab:SetPoint("TOPRIGHT", f, "TOPLEFT", 1, -56 - (slot - 1) * 42)
        tab:SetFrameLevel(f:GetFrameLevel() + 2)

        tab.bg = tab:CreateTexture(nil, "BACKGROUND")
        tab.bg:SetAllPoints()
        tab.bg:SetColorTexture(0, 0, 0, 0.85)

        tab.Icon = tab:CreateTexture(nil, "ARTWORK")
        tab.Icon:SetPoint("TOPLEFT", 2, -2)
        tab.Icon:SetPoint("BOTTOMRIGHT", -2, 2)
        tab.Icon:SetTexture(6033346 + slot - 1)
        tab.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        -- стандартная квадратная слот-рамка (рисуется с запасом 60х60,
        -- как у кнопок действий и вкладок гильд-банка)
        tab.Border = tab:CreateTexture(nil, "OVERLAY")
        tab.Border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
        tab.Border:SetSize(60, 60)
        tab.Border:SetPoint("CENTER")

        tab.SelectedTexture = tab:CreateTexture(nil, "OVERLAY", nil, 1)
        tab.SelectedTexture:SetTexture("Interface\\Buttons\\CheckButtonHilight")
        tab.SelectedTexture:SetBlendMode("ADD")
        tab.SelectedTexture:SetAllPoints()
        tab.SelectedTexture:Hide()

        local hl = tab:CreateTexture(nil, "HIGHLIGHT")
        hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
        hl:SetBlendMode("ADD")
        hl:SetAllPoints()

        tab:SetScript("OnClick", function()
            PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
            SelectTab(index)
        end)
        tab:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip)
            GameTooltip:Show()
        end)
        tab:SetScript("OnLeave", function() GameTooltip:Hide() end)
        tabs[index] = tab
        return tab
    end

    MakeTab(1, "Скрипты")
    MakeTab(2, "Инструменты")
    MakeTab(3, "Профессии")
    MakeTab(4, "Удобства")
    MakeTab(5, "Паладин")
    MakeTab(7, "Подземелья", 6)
    if mutePanel then
        MakeTab(8, "Звуки", 7)
    end
    MakeTab(testIndex, "Тест", 8)
    MakeTab(6, "Ссылки", 9)


    SelectTab(1)
    f.SelectTab = SelectTab   -- (02.11) для ns.OpenOptions(вкладка)
    f:Hide()
    return f
end

local function ToggleOptions()
    if not ns.db then return end
    -- Защита от сбоя: в бою окно настроек не открываем и не создаём.
    -- Переключение галочек скрытия могло прятать защищённые фреймы Blizzard
    -- и валить lua-ошибки, поэтому все настройки — только вне боя.
    if InCombatLockdown() then
        ns.Print("настройки недоступны в бою — открой их после боя.")
        return
    end
    if not optionsFrame then
        optionsFrame = CreateOptionsWindow()
    end
    optionsFrame:SetShown(not optionsFrame:IsShown())
end

-- (02.11) Открыть настройки сразу на нужной вкладке (3 = «Профессии»). Вызывают плашки у окна профессии.
function ns.OpenOptions(tabIndex)
    if not ns.db or InCombatLockdown() then return end
    if not optionsFrame then optionsFrame = CreateOptionsWindow() end
    optionsFrame:Show()
    if tabIndex and optionsFrame.SelectTab then optionsFrame.SelectTab(tabIndex) end
end

-- При входе в бой прячем окно настроек, если оно открыто.
ns.RegisterEvent("PLAYER_REGEN_DISABLED", function()
    if optionsFrame and optionsFrame:IsShown() then
        optionsFrame:Hide()
    end
end)

SLASH_RAINONUI1 = "/rainon"
SLASH_RAINONUI2 = "/rs"
SlashCmdList.RAINONUI = ToggleOptions

-- Если другой аддон перехватил /rs — забираем команду себе после входа
-- в мир (хэш слэш-команд перезаписывается напрямую).
ns.RegisterEvent("PLAYER_ENTERING_WORLD", function()
    local hash = _G.hash_SlashCmdList
    if SlashCmdList.RAINONUI == ToggleOptions and hash and hash["/RS"] == ToggleOptions
        and hash["/RAINON"] == ToggleOptions then return end
    SlashCmdList.RAINONUI = ToggleOptions
    if _G.hash_SlashCmdList then
        _G.hash_SlashCmdList["/RS"] = ToggleOptions
        _G.hash_SlashCmdList["/RAINON"] = ToggleOptions
    end
end)
