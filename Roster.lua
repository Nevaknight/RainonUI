-- =========================================================================
-- RainonUI / Roster: мультиперсонажное хранилище для окна знаний/зарядов
-- и кнопка миникарты.
--
-- Игра отдаёт данные профессий/рецептов только когда открыто окно
-- профессии, поэтому пишем текущего персонажа в аккаунтные сохранёнки
-- (ns.db.roster[GUID]) при каждом открытии профессии / сдаче квеста, а окно
-- показывает из запомненного. Чужих альтов «на расстоянии» игра не отдаёт —
-- на каждого надо разок зайти и открыть профессию.
--
-- Заряды рецептов («Available Crafts X/Y») читаем через
-- C_TradeSkillUI.GetRecipeCooldown(recipeID) → charges, maxCharges.
-- =========================================================================
local _, ns = ...

local Roster = {}
ns.Roster = Roster

-- Рецепты алхимии с зарядами (ID выверены по Wowhead, Midnight 12.0)
Roster.HERBS_RECIPE    = 1230892 -- Bouquet of Herbs
Roster.WONDROUS_RECIPE = 1230856 -- Wondrous Synergist
local CHARGE_RECIPES = { Roster.HERBS_RECIPE, Roster.WONDROUS_RECIPE }

-- Валюта концентрации по базовому ID линии профессии (Midnight). ID выверены
-- по WeeklyKnowledge (Data\SkillLineVariants.lua). У собирателей (травы 182,
-- горное 186, шкуры 393) концентрации нет.
local CONC_CURRENCY = {
    [171] = 3161, [164] = 3162, [333] = 3163, [202] = 3164,
    [773] = 3165, [755] = 3166, [165] = 3167, [197] = 3168,
}

-- Период восстановления заряда определяется по МАКС. числу зарядов (оно
-- отражает прокачанные таланты): 4/4 → 9ч10м (талант снижения уже взят),
-- 1/1 → 18ч (без таланта). Прочее (2/2 и т.п.) — пока по умолчанию 18ч,
-- точное время подтвердим позже.
local function PeriodForMax(maxCharges)
    if maxCharges == 4 then return 9 * 3600 + 10 * 60 end  -- 9ч10м
    if maxCharges == 2 then return 12 * 3600 + 50 * 60 end -- 12ч50м
    if maxCharges == 1 then return 18 * 3600 end           -- 18ч
    return 18 * 3600                                        -- по умолчанию 18ч
end

-- =========================================================================
-- ТОЧНЫЙ период по таланту «Синергичный синтез» (Synthesis Synergy).
-- Раньше период угадывали по числу зарядов (PeriodForMax) — но пороги СКОРОСТИ
-- у таланта (5 и 15 очков) не меняют число зарядов, поэтому heuristics не
-- различала, например, 4 очка и 5 очков (заряды те же, а скорость уже другая).
-- Читаем реальный ранг узла таланта — как это делает CraftSim («Информация о
-- специализации»): по configID линии профессии и ID узла. Берём УЗЕЛ ПО ID
-- (не по названию — язык клиента не важен). Работает и без открытого окна.
--
-- Пороги таланта: 5 оч → скорость; 10 оч → +1 заряд; 15 оч → скорость; 20 оч →
-- +2 заряда. На число зарядов (10/20) не смотрим — его читаем напрямую из
-- GetRecipeCooldown; период зависит только от порогов скорости (5 и 15).
-- Времена — те, что выписывали раньше: 18ч → 12ч50м → 9ч10м.
local SYNTH_NODE = 107255   -- «Синергичный синтез»: база, maxRank 20 (Wowhead 107255)
local ALCH_SKILLLINE = 2906 -- Алхимия Midnight (CraftSim TRADESKILLLINEIDS[Alchemy][11]=2906)

local function PeriodForSynthRank(rank)
    if rank >= 15 then return 9 * 3600 + 10 * 60 end   -- 9ч10м (взяты оба порога скорости)
    if rank >= 5  then return 12 * 3600 + 50 * 60 end  -- 12ч50м (один порог скорости)
    return 18 * 3600                                    -- 18ч (талант не вложен)
end

-- Ранг узла таланта 0..20, либо nil если дерево ещё не прочиталось / нет API.
local function ReadSynthRank()
    if not (C_ProfSpecs and C_ProfSpecs.GetConfigIDForSkillLine
            and C_Traits and C_Traits.GetNodeInfo) then return nil end
    local ok, configID = pcall(C_ProfSpecs.GetConfigIDForSkillLine, ALCH_SKILLLINE)
    if not ok or not configID then return nil end
    local ok2, info = pcall(C_Traits.GetNodeInfo, configID, SYNTH_NODE)
    if not ok2 or type(info) ~= "table" or type(info.activeRank) ~= "number" then return nil end
    -- у прокачанного до конца узла activeRank = maxRanks+1, поэтому -1 = вложено очков
    local rank = info.activeRank - 1
    if rank < 0 then rank = 0 end
    return rank
end
Roster.ReadSynthRank = ReadSynthRank

function Roster.GetRechargePeriod(recipeID)
    if recipeID == Roster.HERBS_RECIPE then return 18 * 3600 end
    if recipeID == Roster.WONDROUS_RECIPE then
        local rank = ReadSynthRank()
        if rank then return PeriodForSynthRank(rank) end
    end
end

local function ReadCharges(recipeID)
    if not (C_TradeSkillUI and C_TradeSkillUI.GetRecipeCooldown) then return nil end
    -- Рецепт должен быть ИЗУЧЕН. Но поле learned доступно не всегда (данные
    -- рецепта подгружаются позже открытия окна), поэтому отсекаем ТОЛЬКО когда
    -- learned явно false. Иначе просто пробуем прочитать заряды — нет данных,
    -- GetRecipeCooldown вернёт пусто, и мы выйдем ниже.
    if C_TradeSkillUI.GetRecipeInfo then
        local iok, info = pcall(C_TradeSkillUI.GetRecipeInfo, recipeID)
        if iok and info and info.learned == false then return nil end
    end
    local ok, cooldown, _, charges, maxCharges = pcall(C_TradeSkillUI.GetRecipeCooldown, recipeID)
    if not ok then return nil end
    if not maxCharges or maxCharges == 0 then return nil end
    return {
        cur = charges or 0,
        max = maxCharges,
        cd = cooldown, -- секунд до следующего заряда на момент скана
        ts = (GetServerTime and GetServerTime()) or 0,
        period = PeriodForMax(maxCharges),
    }
end

-- Записать текущего персонажа в ростер (не затираем то, что не готово).
function Roster.ScanCurrent()
    if not ns.db or not ns.db.roster then return end
    local guid = UnitGUID and UnitGUID("player")
    if not guid then return end

    local e = ns.db.roster[guid] or {}
    ns.db.roster[guid] = e
    e.name = UnitName("player") or e.name
    e.realm = (GetRealmName and GetRealmName()) or e.realm or ""
    e.classFile = select(2, UnitClass("player")) or e.classFile
    e.lastUpdate = (GetServerTime and GetServerTime()) or 0

    -- Профессии + недельный квест/трактат (name, icon, base, weeklyDone, treatiseDone)
    -- и концентрация по каждой профессии.
    local freshProfs = false  -- достоверно ли прочитали список профессий в этот скан
    if ns.Tools and ns.Tools.GetWeeklyKnowledge then
        local oldProfs = e.profs
        local profs = ns.Tools.GetWeeklyKnowledge()
        if profs and #profs > 0 then
            freshProfs = true
            for _, p in ipairs(profs) do
                local cid = p.base and CONC_CURRENCY[p.base]
                if cid and C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
                    local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, cid)
                    if ok and info and (info.maxQuantity or 0) > 0 then
                        p.conc = {
                            cur = info.quantity or 0,
                            max = info.maxQuantity or 0,
                            cycleMs = info.rechargingCycleDurationMS or 0,
                            perCycle = info.rechargingAmountPerCycle or 0,
                            ts = (GetServerTime and GetServerTime()) or 0,
                        }
                    end
                end
                -- если валюта не прочиталась — сохраняем прежнюю концентрацию
                if not p.conc and oldProfs then
                    for _, op in ipairs(oldProfs) do
                        if op.base == p.base and op.conc then p.conc = op.conc; break end
                    end
                end
            end
            e.profs = profs
        end
    end

    -- Abundant Offerings (общий объектив)
    if ns.Tools and ns.Tools.GetGlobalKnowledge then
        local g = ns.Tools.GetGlobalKnowledge()
        e.abundant = (g[1] and g[1].done) or false
        e.abundantProgress = (g[1] and not g[1].done and g[1].progress) or nil   -- (04.11) взят, не сдан → жёлтый «?»
    end

    -- Заряды рецептов алхимии. Снапшот зарядов хранится в аккаунтном ростере и
    -- показывается в окне ВСЕГДА (по времени, ns.Knowledge оценивает накопление),
    -- независимо от того, открыто ли окно алхимии и на каком персонаже мы сейчас.
    -- Поэтому здесь мы ТОЛЬКО обновляем данные, когда есть свежие, и НИКОГДА не
    -- стираем снапшот из-за того, что данные сейчас недоступны (окно закрыто,
    -- рецепт ещё не подгрузился). Стираем лишь когда достоверно знаем, что у
    -- персонажа нет алхимии (список профессий прочитан в этот скан).
    e.charges = e.charges or {}
    local hasAlchemy = false
    if e.profs then
        for _, p in ipairs(e.profs) do
            if p.base == 171 then hasAlchemy = true; break end
        end
    end
    if hasAlchemy then
        -- Точный период по таланту (если дерево спеки прочиталось). Читаем ОДИН
        -- раз на скан и применяем к снапшоту зарядов вместо угадывания по числу.
        local synthRank = ReadSynthRank()
        if synthRank then e.alchSynthRank = synthRank end
        for _, rid in ipairs(CHARGE_RECIPES) do
            local c = ReadCharges(rid)
            if c then
                if synthRank then
                    c.period = PeriodForSynthRank(synthRank)  -- точно по таланту
                    c.synthRank = synthRank
                end
                e.charges[rid] = c   -- есть свежие данные → обновляем
            end
            -- нет данных → оставляем прежний снапшот (он и так показывается)
        end
    elseif freshProfs then
        -- профессии прочитаны достоверно, алхимии нет → чистим фантомные заряды
        wipe(e.charges)
    end
end

-- Список всех записанных персонажей, свежие сверху.
function Roster.GetAll()
    local list = {}
    if not ns.db or not ns.db.roster then return list end
    for guid, e in pairs(ns.db.roster) do
        e.guid = guid
        -- Профессии показываем по алфавиту (Алхимия, Наложение чар, …), а не в
        -- порядке слотов персонажа. Сорт по локализованному имени (кириллица в
        -- UTF-8 идёт по алфавиту), стабильно для колонок Проф.1/Проф.2.
        if type(e.profs) == "table" then
            table.sort(e.profs, function(x, y) return (x.name or "") < (y.name or "") end)
        end
        list[#list + 1] = e
    end
    table.sort(list, function(a, b)
        return (a.lastUpdate or 0) > (b.lastUpdate or 0)
    end)
    return list
end

-- Удалить персонажа из ростера (для контекстного меню окна).
function Roster.Delete(guid)
    if ns.db and ns.db.roster then ns.db.roster[guid] = nil end
end

-- -------------------------------------------------------------------------
-- Кнопка миникарты
-- -------------------------------------------------------------------------
ns.MinimapGestures = {
    { key = "LeftButton", text = "ЛКМ", default = "settings" },
    { key = "RightButton", text = "ПКМ", default = "knowledge" },
    { key = "MiddleButton", text = "Нажатие колеса" },
    { key = "Shift-LeftButton", text = "Shift + ЛКМ", default = "poll" },
    { key = "Shift-RightButton", text = "Shift + ПКМ", default = "reroll" },
    { key = "Alt-LeftButton", text = "Alt + ЛКМ", default = "tester" },
    { key = "Alt-RightButton", text = "Alt + ПКМ", default = "knowledge" },
}
local minimapActions = {
    settings = { text = "Настройки", run = function()
        if SlashCmdList.RAINONUI then SlashCmdList.RAINONUI("") end
    end },
    knowledge = { text = "Знания и заряды", run = function()
        if ns.Knowledge and ns.Knowledge.Toggle then ns.Knowledge:Toggle() end
    end },
    poll = { text = "Опрос ключей", run = function()
        if ns.KeystonePoll and ns.KeystonePoll.Show then ns.KeystonePoll.Show() end
    end },
    reroll = { text = "Смена ключа", run = function()
        if ns.KeyReroll and ns.KeyReroll.ToggleWindow then ns.KeyReroll.ToggleWindow() end
    end },
    tester = { text = "Тестовое окно", run = function()
        if ns.Tester and ns.Tester.Toggle then ns.Tester.Toggle() end
    end },
}

function ns.GetMinimapBinding(key)
    local bindings = ns.db.knowledge.minimapBindings
    if type(bindings) == "table" then
        local saved = bindings[key]
        if saved == "none" or minimapActions[saved] then return saved end
    end
    for _, gesture in ipairs(ns.MinimapGestures) do
        if gesture.key == key then return gesture.default or "none" end
    end
    return "none"
end

function ns.SetMinimapBinding(key, action)
    if type(ns.db.knowledge.minimapBindings) ~= "table" then ns.db.knowledge.minimapBindings = {} end
    ns.db.knowledge.minimapBindings[key] = action
end

function ns.GetMinimapOptions()
    local options = { { text = "Не назначено", value = "none" } }
    for _, key in ipairs({ "settings", "knowledge", "poll", "reroll", "tester" }) do
        options[#options + 1] = { text = minimapActions[key].text, value = key }
    end
    return options
end

local minimapButton

-- Оранжевый «в стиле лого» для названий действий в подсказке.
local LOGO_HEX = "FFD100"

-- Заглушка: контекстное меню для Shift+клика. Функционал повесим позже —
-- пока просто открываем меню-заготовку, чтобы клики уже были заняты.
local function OpenStubMenu(anchor, label)
    if not (MenuUtil and MenuUtil.CreateContextMenu) then return end
    MenuUtil.CreateContextMenu(anchor, function(_, root)
        root:CreateTitle("RainonUI — " .. label)
        root:CreateButton("Здесь появится функционал", function() end)
    end)
end

local function UpdatePosition()
    if not minimapButton or not ns.db or not Minimap then return end
    local angle = math.rad(ns.db.knowledge.minimapAngle or 205)
    -- радиус от текущего размера миникарты — чтобы кнопка липла к границе
    -- при любом её размере (а не висела в стороне при фиксированных 80)
    local r = (Minimap:GetWidth() / 2) + 5
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER",
        r * math.cos(angle), r * math.sin(angle))
end

local function CreateMinimapButton()
    if minimapButton then return minimapButton end
    if not Minimap then return nil end

    local b = CreateFrame("Button", "RainonUIMinimapButton", Minimap)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:SetSize(31, 31)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetMovable(true)

    local icon = b:CreateTexture(nil, "BACKGROUND")
    icon:SetSize(20, 20)
    icon:SetTexture("Interface\\AddOns\\RainonUI\\Media\\logo")
    icon:SetPoint("TOPLEFT", 7, -6)
    b.icon = icon

    local overlay = b:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    b:SetScript("OnClick", function(_, button)
        if not ns.ProfEnabled() then return end
        local gesture = button
        if IsAltKeyDown() and (button == "LeftButton" or button == "RightButton") then
            gesture = "Alt-" .. button
        elseif IsShiftKeyDown() and (button == "LeftButton" or button == "RightButton") then
            gesture = "Shift-" .. button
        end
        local action = minimapActions[ns.GetMinimapBinding(gesture)]
        if action then action.run() end
    end)
    b:SetScript("OnDragStart", function()
        b:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            if not (mx and px and scale and scale > 0) then return end
            px, py = px / scale, py / scale
            ns.db.knowledge.minimapAngle = math.deg(math.atan2(py - my, px - mx))
            UpdatePosition()
        end)
    end)
    b:SetScript("OnDragStop", function() b:SetScript("OnUpdate", nil) end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("RainonUI", 1, 1, 1)
        if not ns.ProfEnabled() then
            GameTooltip:AddLine("Модуль профессий отключён. Настройки — /rs.", 1, 1, 1)
            GameTooltip:Show()
            return
        end
        -- Название действия — оранжевым «в стиле лого», описание — белым.
        local function Row(key, desc)
            GameTooltip:AddLine(ns.C(LOGO_HEX, key) .. " — " .. desc, 1, 1, 1)
        end
        for _, gesture in ipairs(ns.MinimapGestures) do
            local action = minimapActions[ns.GetMinimapBinding(gesture.key)]
            if action then Row(gesture.text, action.text) end
        end
        Row("Удерживайте ЛКМ", "двигать кнопку.")
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    minimapButton = b
    UpdatePosition()
    return b
end

-- Значок остаётся на миникарте, даже когда модуль профессий выключен.
function Roster.UpdateMinimap()
    if ns.db and CreateMinimapButton() then
        UpdatePosition()
        minimapButton:Show()
    end
end

-- -------------------------------------------------------------------------
-- События: скан при открытии профессии / обновлении рецептов / квестах
-- -------------------------------------------------------------------------
local function scanAndRefresh()
    Roster.ScanCurrent()
    if ns.Knowledge and ns.Knowledge.Refresh then ns.Knowledge:Refresh() end
end

ns.RegisterEvent("TRADE_SKILL_SHOW", scanAndRefresh)
ns.RegisterEvent("TRADE_SKILL_LIST_UPDATE", scanAndRefresh)
ns.RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED", scanAndRefresh)
ns.RegisterEvent("QUEST_TURNED_IN", scanAndRefresh)

-- Флаг «недельное задание выполнено» у C_QuestLog проставляется чуть ПОЗЖЕ, чем
-- приходит QUEST_TURNED_IN, поэтому одиночного скана по сдаче не хватало —
-- иногда таблица обновлялась только после релога. Досканируем по
-- QUEST_LOG_UPDATE (момент реальной смены флага) с дебаунсом, как это делает
-- WeeklyKnowledge (bucket QUEST_COMPLETE+QUEST_LOG_UPDATE+QUEST_TURNED_IN).
local qluScheduled = false
ns.RegisterEvent("QUEST_LOG_UPDATE", function()
    if qluScheduled then return end
    qluScheduled = true
    C_Timer.After(0.5, function()
        qluScheduled = false
        scanAndRefresh()
    end)
end)

ns.RegisterEvent("PLAYER_ENTERING_WORLD", function()
    C_Timer.After(2, function()
        Roster.ScanCurrent()
        Roster.UpdateMinimap()
    end)
end)
ns.RegisterMessage("RAINON_REAPPLY", function()
    Roster.ScanCurrent()
    Roster.UpdateMinimap()
end)







SLASH_RAINONSYNTH1 = "/rssynth"
SlashCmdList.RAINONSYNTH = function()
    local haveAPI = C_ProfSpecs and C_ProfSpecs.GetConfigIDForSkillLine
        and C_Traits and C_Traits.GetNodeInfo
    ns.Print("|cFFFFD100=== Тест: талант «Синергичный синтез» ===|r")
    ns.Print("API C_ProfSpecs/C_Traits: " .. (haveAPI and "есть" or "НЕТ"))
    local configID
    if haveAPI then
        local ok, cid = pcall(C_ProfSpecs.GetConfigIDForSkillLine, ALCH_SKILLLINE)
        configID = ok and cid or nil
    end
    ns.Print(("линия Алхимии=%d, configID=%s, узел=%d"):format(
        ALCH_SKILLLINE, tostring(configID), SYNTH_NODE))
    local rank = ReadSynthRank()
    if rank == nil then
        ns.Print("|cFFFF5555ранг не прочитан (дерево спеки не готово / нет данных).|r")
        return
    end
    local period = PeriodForSynthRank(rank)
    ns.Print(("ранг таланта: %d/20  →  период заряда: %dч %02dм"):format(
        rank, math.floor(period / 3600), math.floor((period % 3600) / 60)))
end
