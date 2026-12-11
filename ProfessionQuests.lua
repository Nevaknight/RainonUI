local _, ns = ...

local CAPTAIN = 243283
local CAMBERON = 243357
local DOLOTHOS = 243349
local DANWE = 241452
local TALMAR = 243500
local AMIN = 243345
local BEMARRIN = 241450
local CHEL = {
    [257633] = true, -- Леса Вечной Песни
    [241928] = true, -- Зул'Аман
    [248658] = true, -- Харандар
    [257632] = true, -- Буря Бездны
}

local reagents = {
    { questID = 93697, label = "Вечнопоющая пыль", items = { 243599, 243600 }, count = 20 },
    { questID = 93698, label = "Лучистый осколок", items = { 243602, 243603 }, count = 10 },
    { questID = 93699, label = "Кристалл зари", items = { 243605, 243606 }, count = 1 },
}

local quests = {
    [93690] = { accept = { [CAMBERON] = true, [CAPTAIN] = true }, turnIn = { [CAPTAIN] = true } },
    [93691] = { accept = { [BEMARRIN] = true, [CAPTAIN] = true }, turnIn = { [CAPTAIN] = true } },
    [93694] = { accept = { [AMIN] = true, [CAPTAIN] = true }, turnIn = { [CAPTAIN] = true } },
    [93695] = { accept = { [TALMAR] = true, [CAPTAIN] = true }, turnIn = { [CAPTAIN] = true } },
    [93724] = { accept = { [CAPTAIN] = true }, turnIn = { [CAMBERON] = true } },
    [93692] = { accept = { [DANWE] = true, [CAPTAIN] = true }, turnIn = { [CAPTAIN] = true } },
    [93727] = { accept = { [CAPTAIN] = true }, turnIn = { [DANWE] = true } },
    [89507] = { accept = CHEL, turnIn = CHEL },
}
for _, reagent in ipairs(reagents) do
    quests[reagent.questID] = { accept = { [DOLOTHOS] = true }, turnIn = { [DOLOTHOS] = true }, reagent = reagent }
end
local questNPCs = {}
for _, quest in pairs(quests) do
    for npcID in pairs(quest.accept) do questNPCs[npcID] = true end
    for npcID in pairs(quest.turnIn) do questNPCs[npcID] = true end
end
ns.ProfessionQuests = { reagents = reagents }

local function NPCID(guid)
    if (issecretvalue and issecretvalue(guid)) or not guid then return end
    return tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
end

local function CanAccept(questID, npcID)
    local quest = quests[questID]
    return quest and quest.accept[npcID] and not C_QuestLog.IsOnQuest(questID)
end

local function CanTurnIn(questID, npcID)
    local quest = quests[questID]
    if not quest or not quest.turnIn[npcID] then return false end
    local allowed = ns.db.features.profQuestReagents
    return not quest.reagent or (type(allowed) == "table" and allowed[questID] == true)
end

local function ReadyInList(questID, complete, npcID)
    if not CanTurnIn(questID, npcID) then return false end
    if complete or C_QuestLog.ReadyForTurnIn(questID) or C_QuestLog.IsComplete(questID) then return true end
    -- Для заданий на предметы отметка списка может отставать от сумок.
    -- Окончательно наличие и нужное качество проверяет IsQuestCompletable().
    local reagent = quests[questID].reagent
    return reagent and C_Item.GetItemCount(reagent.items[1]) >= reagent.count
end

local function SelectGossipQuest(npcID, justTurnedIn)
    for _, quest in ipairs(C_GossipInfo.GetActiveQuests() or {}) do
        if quest.questID ~= justTurnedIn and ReadyInList(quest.questID, quest.isComplete, npcID) then
            C_GossipInfo.SelectActiveQuest(quest.questID)
            return true
        end
    end
    for _, quest in ipairs(C_GossipInfo.GetAvailableQuests() or {}) do
        if CanAccept(quest.questID, npcID) then
            C_GossipInfo.SelectAvailableQuest(quest.questID)
            return true
        end
    end
end

local function SelectGreetingQuest(npcID, justTurnedIn)
    for index = 1, GetNumActiveQuests() do
        local _, complete = GetActiveTitle(index)
        local questID = GetActiveQuestID(index)
        if questID ~= justTurnedIn and ReadyInList(questID, complete, npcID) then
            SelectActiveQuest(index)
            return true
        end
    end
    for index = 1, GetNumAvailableQuests() do
        local _, _, _, _, questID = GetAvailableQuestInfo(index)
        if CanAccept(questID, npcID) then
            SelectAvailableQuest(index)
            return true
        end
    end
end

local function AbundanceEnabled()
    return ns.db and ns.db.features.abundanceAuto == true
end

local function Enabled(npcID)
    if not ns.db or InCombatLockdown() then return false end
    if CHEL[npcID] then return AbundanceEnabled() end
    return ns.db.features.profQuestAuto and ns.ProfEnabled()
end

local function CurrentNPC(event)
    local guid = UnitGUID(event == "GOSSIP_SHOW" and "npc" or "questnpc")
    if issecretvalue and issecretvalue(guid) then return end
    guid = guid or UnitGUID("npc")
    return NPCID(guid), guid
end

local function CanPayQuestCost(reagent)
    if GetQuestMoneyToGet() ~= 0 or GetNumQuestCurrencies() ~= 0 then return false end
    local items = GetNumQuestItems()
    if not reagent then return items == 0 end
    if items ~= 1 then return false end
    local _, _, count, _, _, itemID = GetQuestItemInfo("required", 1)
    return count == reagent.count and tContains(reagent.items, itemID)
end

-- Список и требования могут обновиться после первого показа страницы.
local waiting, refreshQueued
local function CheckPage(event, npcID, guid, justTurnedIn)
    waiting = nil
    if event == "QUEST_PROGRESS" then
        local questID = GetQuestID()
        if not CanTurnIn(questID, npcID) then return end
        if IsQuestCompletable() and CanPayQuestCost(quests[questID].reagent) then
            CompleteQuest()
            return
        end
        waiting = { event = event, guid = guid, questID = questID }
        return
    end
    local selectQuest = event == "GOSSIP_SHOW" and SelectGossipQuest or SelectGreetingQuest
    if not selectQuest(npcID, justTurnedIn) then
        waiting = { event = event, guid = guid, justTurnedIn = justTurnedIn }
    end
end

local function RefreshWaitingPage()
    if not waiting or refreshQueued then return end
    refreshQueued = true
    C_Timer.After(0, function()
        refreshQueued = nil
        local page = waiting
        if not page then return end
        local npcID, guid = CurrentNPC(page.event)
        if page.guid ~= guid or not Enabled(npcID) then return end
        local panel
        if page.event == "QUEST_PROGRESS" then
            if page.questID ~= GetQuestID() then return end
            panel = QuestFrameProgressPanel
        elseif page.event == "GOSSIP_SHOW" then
            panel = GossipFrame
        else
            panel = QuestFrameGreetingPanel
        end
        if panel and panel:IsVisible() then CheckPage(page.event, npcID, guid, page.justTurnedIn) end
    end)
end
ns.RegisterEvent("QUEST_ITEM_UPDATE", RefreshWaitingPage)
ns.RegisterEvent("QUEST_LOG_UPDATE", RefreshWaitingPage)

local dialogVersion = 0
local frame = CreateFrame("Frame")
for _, event in ipairs({
    "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_FINISHED",
    "QUEST_ACCEPTED", "QUEST_TURNED_IN", "GOSSIP_CLOSED",
}) do
    frame:RegisterEvent(event)
end

frame:SetScript("OnEvent", function(_, event, eventID)
    if event == "QUEST_FINISHED" then waiting = nil; return end
    local questUpdated = event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN"
    if not questUpdated then
        waiting = nil
        dialogVersion = dialogVersion + 1
    end
    if event == "GOSSIP_CLOSED" or not ns.db or InCombatLockdown() then return end

    local npcID, guid = CurrentNPC(event)
    if not questNPCs[npcID] then return end
    if not Enabled(npcID) then return end

    if event == "GOSSIP_SHOW" or event == "QUEST_GREETING" or event == "QUEST_PROGRESS" then
        CheckPage(event, npcID, guid)
        return
    elseif questUpdated then
        local quest = quests[eventID]
        local turnedIn = event == "QUEST_TURNED_IN"
        if not quest or not (turnedIn and quest.turnIn or quest.accept)[npcID] then return end
        dialogVersion = dialogVersion + 1
        local version = dialogVersion
        C_Timer.After(0, function()
            -- Некоторые NPC оставляют список открытым и обновляют его после события.
            -- Если игра уже показала следующий диалог, его обработает своё событие.
            if version ~= dialogVersion or not Enabled(npcID) then return end
            local justTurnedIn = turnedIn and eventID or nil
            if GossipFrame and GossipFrame:IsVisible() then
                local currentNPC, currentGUID = CurrentNPC("GOSSIP_SHOW")
                if currentNPC and currentGUID == guid then CheckPage("GOSSIP_SHOW", npcID, guid, justTurnedIn) end
            elseif QuestFrameGreetingPanel and QuestFrameGreetingPanel:IsVisible() then
                local currentNPC, currentGUID = CurrentNPC("QUEST_GREETING")
                if currentNPC and currentGUID == guid then CheckPage("QUEST_GREETING", npcID, guid, justTurnedIn) end
            end
        end)
        return
    end

    local questID = GetQuestID()
    if event == "QUEST_DETAIL" then
        if (eventID or 0) == 0 and CanAccept(questID, npcID) then AcceptQuest() end
        return
    end
    if not CanTurnIn(questID, npcID) or not CanPayQuestCost(quests[questID].reagent) then return end

    if event == "QUEST_COMPLETE" then
        local choices = GetNumQuestChoices()
        if choices <= 1 then GetQuestReward(choices) end
    end
end)

-- У вариантов с фрагментами заголовок «Сбор изобилия» с множителем.
-- Бесплатный вариант называется «Сбор» и в этот список не входит.
local ABUNDANCE_COSTS = {}
for _, name in ipairs({ "Сбор изобилия", "Abundant Harvest" }) do
    ABUNDANCE_COSTS[name] = 1
    for _, cost in ipairs({ 2, 4, 8 }) do
        ABUNDANCE_COSTS[name .. " x" .. cost] = cost
    end
end

local function HarvestCost(text)
    if (issecretvalue and issecretvalue(text)) or type(text) ~= "string" then return end
    text = text:gsub("×", "x"):gsub("х", "x"):gsub("%s*x%s*(%d+)%s*$", " x%1")
    return ABUNDANCE_COSTS[strtrim(text)]
end

local harvestSent = false
ns.RegisterEvent("PLAYER_CHOICE_CLOSE", function() harvestSent = false end)
ns.RegisterEvent("PLAYER_CHOICE_UPDATE", function()
    if harvestSent or not AbundanceEnabled() or InCombatLockdown() then return end

    local choice = C_PlayerChoice.GetCurrentPlayerChoiceInfo()
    local title = choice and choice.questionText
    if (issecretvalue and issecretvalue(title)) or type(title) ~= "string" then return end
    if not (title:match("^%s*Изобилие%s*:") or title:match("^%s*Abundance%s*:")) then return end

    local shards = C_CurrencyInfo.GetCurrencyInfo(3376)
    local quantity = shards and shards.quantity
    if (issecretvalue and issecretvalue(quantity)) or type(quantity) ~= "number" or quantity < 1 then return end

    local bestID, bestCost = nil, 0
    for _, option in ipairs(choice.options) do
        local button = #option.buttons == 1 and option.buttons[1]
        if not option.disabledOption and button
            and not (button.disabled or button.selected or button.hideButtonShowText or button.showCheckmark) then
            local cost = HarvestCost(option.header) or HarvestCost(button.text)
            if cost and cost > bestCost and cost <= quantity then
                bestID, bestCost = button.id, cost
            end
        end
    end
    if bestID then
        harvestSent = true
        C_PlayerChoice.SendPlayerChoiceResponse(bestID)
    end
end)
