local _, ns = ...
local hooked
local VELLUM = 38682

local function FillVellum(page)
    if not ns.db or ns.db.features.autoVellum == false
        or not ns.ProfEnabled() or InCombatLockdown() or not page:IsVisible()
        or not Professions.InLocalCraftingMode() or C_TradeSkillUI.IsRuneforging() then return end
    local form = page.SchematicForm
    local info, slot = form:GetRecipeInfo(), form.enchantSlot
    local transaction = form:GetTransaction()
    if not (info and info.learned and slot and slot:IsShown() and transaction)
        or not transaction:IsRecipeType(Enum.TradeskillRecipeType.Enchant)
        or transaction:GetEnchantAllocation() then return end
    if C_Item.GetItemCount(VELLUM, false, false, false, false) == 0 then return end
    local reagents = transaction:CreateCraftingReagentInfoTbl()
    for _, guid in ipairs(C_TradeSkillUI.GetEnchantItems(info.recipeID, reagents) or {}) do
        local item = Item:CreateFromItemGUID(guid)
        if item:GetItemID() == VELLUM then
            transaction:SetEnchantAllocation(item)
            slot:SetItem(item)
            form:TriggerEvent(ProfessionsRecipeSchematicFormMixin.Event.AllocationsModified)
            return
        end
    end
end

ns.RegisterEvent("TRADE_SKILL_SHOW", function()
    local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
    if not page then return end
    if page ~= hooked then
        hooksecurefunc(page, "SelectRecipe", FillVellum)
        hooked = page
    end
    C_Timer.After(0, function() FillVellum(page) end)
end)
