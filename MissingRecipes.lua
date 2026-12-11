local _, ns = ...
local win

-- Verified vendor costs that cannot be included in the gold total.
local currencyCosts = {
    [247500] = {
        caption = "150 пыли + 1 500 мергеля",
        detail = "Найнар в Харандаре. 150 пыли искусного алхимика и 1 500 мракозарного мергеля.",
    },
    [246671] = {
        caption = "150 пыли",
        detail = "Меларис или Лирендал. 150 пыли искусного алхимика.",
    },
    [247499] = {
        caption = "150 пыли",
        detail = "Меларис или Лирендал. 150 пыли искусного алхимика.",
    },
}

local function RecipeItem(id, source)
    local item = ns.MissingRecipeItems and ns.MissingRecipeItems[id]
    if item or type(source) ~= "string" then return item end
    for linkID in source:gmatch("|Hitem:(%d+)") do
        local candidate = tonumber(linkID)
        if select(6, C_Item.GetItemInfoInstant(candidate)) == Enum.ItemClass.Recipe then
            if item and item ~= candidate then return end
            item = candidate
        end
    end
    return item
end

local function GoldPrice(item)
    if currencyCosts[item] then return end
    local api = Auctionator and Auctionator.API and Auctionator.API.v1
    if not item or not api or not api.GetAuctionPriceByItemID then return end
    local ok, price = pcall(api.GetAuctionPriceByItemID, "RainonUI", item)
    if ok and (not issecretvalue or not issecretvalue(price)) and type(price) == "number" and price > 0 then
        return price, "Последняя цена Auctionator"
    end
end

local function FindMissing(player, ids)
    local db = RainonUIOrdersDB or {}
    local candidates = {}
    for _, order in pairs(db.seen or {}) do
        if order.who and order.who ~= player and order.crafted and order.done and order.recipeID then
            candidates[order.recipeID] = true
        end
    end
    for _, entry in ipairs(db.log or {}) do
        if entry.who and entry.who ~= player and entry.orderID and entry.recipeID
            and (entry.resultItem or entry.fulfilled) then
            candidates[entry.recipeID] = true
        end
    end
    local rows = {}
    for _, id in ipairs(ids) do
        if candidates[id] then
            local info = C_TradeSkillUI.GetRecipeInfo(id)
            if not info or type(info.learned) ~= "boolean" or not info.name then return end
            if not info.learned then
                local source = C_TradeSkillUI.GetRecipeSourceText and C_TradeSkillUI.GetRecipeSourceText(id)
                if (issecretvalue and issecretvalue(source)) or type(source) ~= "string" then source = nil end
                local item = RecipeItem(id, source)
                local price, priceSource = GoldPrice(item)
                rows[#rows + 1] = {
                    id = id, name = info.name, item = item, source = source,
                    price = price, priceSource = priceSource,
                }
            end
        end
    end
    return rows
end

local function BuildWindow()
    win = CreateFrame("Frame", nil, UIParent, "ButtonFrameTemplate")
    win:SetSize(638, 414)
    win:SetPoint("CENTER")
    win:SetTitle("Недостающие рецепты для заказов")
    win:SetFrameStrata("DIALOG")
    win:SetClampedToScreen(true)
    win:SetMovable(true)
    ButtonFrameTemplate_HidePortrait(win)

    local grip = CreateFrame("Frame", nil, win)
    grip:SetPoint("TOPLEFT", 12, 0)
    grip:SetPoint("TOPRIGHT", -40, 0)
    grip:SetHeight(26)
    grip:EnableMouse(true)
    grip:RegisterForDrag("LeftButton")
    grip:SetScript("OnDragStart", function() win:StartMoving() end)
    local function StopDrag() win:StopMovingOrSizing(); win:SetUserPlaced(false) end
    grip:SetScript("OnDragStop", StopDrag)
    win:HookScript("OnHide", StopDrag)

    local scroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -58)
    scroll:SetPoint("BOTTOMRIGHT", -34, 68)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(581, 1)
    scroll:SetScrollChild(content)
    win.scroll, win.content, win.rows = scroll, content, {}

    local title = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 20, -38)
    title:SetText("Персонаж и рецепт")
    local price = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    price:SetPoint("TOPRIGHT", -36, -38)
    price:SetText("Цена или способ получить")
    win.footer = win:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    win.footer:SetPoint("BOTTOMLEFT", 20, 42)
    win.note = win:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    win.note:SetPoint("BOTTOMLEFT", 20, 24)
end

local function RowTooltip(self)
    local row = self.recipe
    if not row then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if row.item then GameTooltip:SetItemByID(row.item) else GameTooltip:SetText(row.name) end
    if row.detail then GameTooltip:AddLine(row.detail, 1, 0.82, 0.4, true) end
    if row.priceSource then GameTooltip:AddLine(row.priceSource, 0.8, 0.8, 0.8, true) end
    GameTooltip:Show()
end

local function DisplayRow(index, label, cost, heading, recipe)
    local line = win.rows[index]
    if not line then
        line = CreateFrame("Frame", nil, win.content)
        line:SetSize(581, 23)
        line:SetPoint("TOPLEFT", 0, -(index - 1) * 23)
        line.name = line:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        line.name:SetPoint("LEFT", 3, 0)
        line.name:SetWidth(350)
        line.name:SetJustifyH("LEFT")
        line.name:SetWordWrap(false)
        line.cost = line:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        line.cost:SetPoint("RIGHT", -2, 0)
        line:SetScript("OnEnter", RowTooltip)
        line:SetScript("OnLeave", function() GameTooltip:Hide() end)
        win.rows[index] = line
    end
    line.recipe = recipe
    line:EnableMouse(recipe ~= nil)
    line.name:SetTextColor(1, heading and 0.82 or 1, heading and 0 or 1)
    line.name:SetText(label)
    line.cost:SetText(cost or "")
    line:Show()
end

local function SavedChecks()
    RainonUIOrdersDB = RainonUIOrdersDB or {}
    RainonUIOrdersDB.recipeChecks = RainonUIOrdersDB.recipeChecks or {}
    return RainonUIOrdersDB.recipeChecks
end

local function ReadCharacterRows(character, professions)
    local result, seen = {}, {}
    for _, check in pairs(professions) do
        for _, row in ipairs(check.rows) do
            if not seen[row.id] then
                seen[row.id] = true
                local price, source = row.price, row.priceSource
                if character.realm == GetNormalizedRealmName() and row.item then
                    local current, currentSource = GoldPrice(row.item)
                    if current then price, source = current, currentSource
                    elseif price then source = (source or "Цена") .. " на момент проверки" end
                elseif price then
                    source = (source or "Цена") .. " на момент проверки"
                end
                local currency = currencyCosts[row.item]
                result[#result + 1] = {
                    id = row.id, name = row.name, item = row.item,
                    price = price, priceSource = source, currency = currency,
                    detail = currency and currency.detail or row.source,
                }
            end
        end
    end
    table.sort(result, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    return result
end

local function ShowChecks(characters)
    if not win then BuildWindow() end
    local count, total, unknown, currencyCount = 0, 0, 0, 0
    local function Add(...)
        count = count + 1
        DisplayRow(count, ...)
    end
    table.sort(characters, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.realm < b.realm
    end)
    for _, character in ipairs(characters) do
        local rows = ReadCharacterRows(character, character.professions)
        local subtotal = 0
        for _, row in ipairs(rows) do subtotal = subtotal + (row.price or 0) end
        total = total + subtotal
        local label = character.name .. " · " .. character.realm
        if #rows == 0 then
            Add(label, "Ничего не найдено", true)
        else
            Add(label, subtotal > 0 and ("По известным: " .. GetMoneyString(subtotal, true)) or "", true)
        end
        for _, row in ipairs(rows) do
            local cost
            if row.currency then
                cost, currencyCount = row.currency.caption, currencyCount + 1
            elseif row.price then
                cost = GetMoneyString(row.price, true)
            else
                cost, unknown = "Цена неизвестна", unknown + 1
            end
            Add("   " .. row.name, cost, false, row)
        end
    end
    for i = count + 1, #win.rows do win.rows[i]:Hide() end
    win.content:SetHeight(math.max(1, count * 23))
    win.scroll:SetVerticalScroll(0)
    win.footer:SetText(total > 0 and ("Итого по известным ценам: " .. GetMoneyString(total, true)) or "Известных цен в золоте нет")
    local coverage = "Проверено персонажей: " .. #characters
    if currencyCount > 0 then coverage = coverage .. "   ·   За валюту: " .. currencyCount end
    if unknown > 0 then coverage = coverage .. "   ·   Без цены: " .. unknown end
    win.note:SetText(#characters == 0 and "Сначала проверь нужную профессию на каждом персонаже." or coverage)
    win:Show()
end

function ns.ShowAllMissingRecipes()
    if not ns.ProfEnabled() then return end
    local characters = {}
    for _, check in pairs(SavedChecks()) do characters[#characters + 1] = check end
    ShowChecks(characters)
end

function ns.ScanMissingRecipes(silent)
    local trade = C_TradeSkillUI
    local ready = ns.ProfEnabled() and ProfessionsFrame and ProfessionsFrame:IsShown()
        and trade.IsTradeSkillReady() and Professions.InLocalCraftingMode()
    local profession = ready and trade.GetBaseProfessionInfo()
    local key = profession and (profession.profession or profession.professionID)
    local name, realm, guid = UnitName("player"), GetNormalizedRealmName(), UnitGUID("player")
    local ids = key and trade.GetAllRecipeIDs()
    local rows = name and realm and guid and ids and #ids > 0 and FindMissing(name .. "-" .. realm, ids)
    if not rows then
        if not silent then ns.Print("Открой свою профессию и дождись загрузки рецептов.") end
        return
    end
    local checks = SavedChecks()
    local character = checks[guid] or { professions = {} }
    checks[guid] = character
    character.name, character.realm = name, realm
    character.professions[key] = {rows = rows, checkedAt = time()}
    ShowChecks({{name = name, realm = realm, professions = {[key] = character.professions[key]}}})
    return true
end

local pending
local function ScanOnOpen()
    if pending and ns.db.features.missingRecipesAuto and ns.ScanMissingRecipes(true) then pending = nil end
end
ns.RegisterEvent("TRADE_SKILL_SHOW", function()
    pending = ns.ProfEnabled() and ns.db.features.missingRecipesAuto
    if pending then C_Timer.After(0, ScanOnOpen) end
end)
ns.RegisterEvent("TRADE_SKILL_LIST_UPDATE", ScanOnOpen)
ns.RegisterEvent("TRADE_SKILL_CLOSE", function() pending = nil end)
SLASH_RAINONMISSINGRECIPES1 = "/rsrecipes"
SlashCmdList.RAINONMISSINGRECIPES = function() ns.ScanMissingRecipes() end

