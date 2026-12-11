-- =========================================================================
-- RainonUI / GameMenu: кнопка «Перезагрузить интерфейс» сверху ESC-меню.
--
-- Пул кнопок игрового меню (GameMenuFrame.buttonPool) Blizzard раскладывает
-- заново при каждом открытии через метод Layout. Мы вешаем хук на Layout,
-- сдвигаем родные кнопки вниз и вставляем свою кнопку в самый верх, увеличив
-- высоту рамки. Перезагрузку запускает защищённая кнопка с /reload.
-- Кнопка находится на UIParent, чтобы само игровое меню не стало защищённым.
-- =========================================================================
local _, ns = ...

local function Enabled()
    return not (ns.db and ns.db.features and ns.db.features.reloadMenuButton == false)
end

local reloadBtn

local function Layout()
    if not reloadBtn or InCombatLockdown() then return end
    if not Enabled() or not GameMenuFrame:IsShown() then
        reloadBtn:Hide()
        return
    end
    local pool = GameMenuFrame and GameMenuFrame.buttonPool
    if not (pool and pool.EnumerateActive) then return end

    -- Самая верхняя активная кнопка меню (по ней берём размер и точку вставки)
    local ref, topY
    for b in pool:EnumerateActive() do
        local t = b:GetTop()
        if t and (not topY or t > topY) then topY = t; ref = b end
    end
    if not ref then reloadBtn:Hide(); return end

    local w, h = ref:GetWidth(), ref:GetHeight()
    if w and w > 0 then reloadBtn:SetSize(w, h or 35) end
    local extraH = (h or 35) + 12

    -- Сдвигаем ВСЕ родные кнопки вниз, освобождая верхний слот
    for b in pool:EnumerateActive() do
        local p, rel, rp, x, y = b:GetPoint(1)
        if p and (not rel or rel == GameMenuFrame) then
            b:ClearAllPoints()
            b:SetPoint(p, rel, rp, x, (y or 0) - extraH)
        end
    end

    GameMenuFrame:SetHeight(GameMenuFrame:GetHeight() + extraH)

    -- Позиционируем относительно UIParent по месту первой кнопки меню.
    reloadBtn:SetScale(ref:GetEffectiveScale() / UIParent:GetEffectiveScale())
    reloadBtn:ClearAllPoints()
    reloadBtn:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", ref:GetLeft(), ref:GetTop() + 12)
    reloadBtn:SetAttribute("statehidden", nil)
    reloadBtn:Show()
end

local function EnsureButton()
    if reloadBtn or InCombatLockdown() or not (GameMenuFrame and GameMenuFrame.Layout) then return end
    reloadBtn = CreateFrame("Button", "RainonUI_ReloadMenuButton",
        UIParent, "MainMenuFrameButtonTemplate,SecureActionButtonTemplate")
    reloadBtn:SetFrameStrata("FULLSCREEN_DIALOG")
    reloadBtn:SetSize(200, 35)
    reloadBtn:SetText("Перезагрузить UI")
    reloadBtn:SetAttribute("type", "macro")
    reloadBtn:SetAttribute("macrotext", "/reload")
    reloadBtn:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
    reloadBtn:Hide()
    RegisterStateDriver(reloadBtn, "visibility", "[combat] hide")
    GameMenuFrame:HookScript("OnHide", function()
        if not InCombatLockdown() then reloadBtn:Hide() end
    end)
    hooksecurefunc(GameMenuFrame, "Layout", Layout)
end

local function RefreshAfterLoginOrCombat()
    EnsureButton()
    if reloadBtn and GameMenuFrame:IsShown() and not InCombatLockdown() then
        GameMenuFrame:Layout()
    end
end

ns.RegisterEvent("PLAYER_LOGIN", RefreshAfterLoginOrCombat)
ns.RegisterEvent("PLAYER_REGEN_ENABLED", RefreshAfterLoginOrCombat)
