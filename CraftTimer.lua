local _, ns = ...

local function Number(value)
    if issecretvalue and issecretvalue(value) then return nil end
    if type(value) == "number" then return value end
end

local craftTimer, craftText, craftAnchor
local hookedProfessionsFrame
local currentCast, queuedCrafts, craftDuration

local function HideCraftTimer()
    currentCast, queuedCrafts = nil, nil
    if craftTimer then craftTimer:Hide() end
end

local function PositionCraftTimer()
    local profession = ProfessionsFrame
    if profession and profession ~= hookedProfessionsFrame then
        hookedProfessionsFrame = profession
        profession:HookScript("OnShow", function()
            craftAnchor = nil
            if craftTimer:IsShown() then PositionCraftTimer() end
        end)
    end

    local anchor = profession
    if not anchor or not anchor:IsVisible() then anchor = ERB_CastBarFrame end
    if not anchor or not anchor:IsVisible() then anchor = PlayerCastingBarFrame end
    if not anchor or not anchor:IsVisible() then anchor = UIParent end
    if anchor == craftAnchor then return end

    craftAnchor = anchor
    craftTimer:StopMovingOrSizing()
    craftTimer:ClearAllPoints()
    if anchor == profession then
        craftTimer:SetPoint("BOTTOMRIGHT", profession, "TOPRIGHT", -4, 6)
    elseif anchor == UIParent then
        craftTimer:SetPoint("CENTER", UIParent, "CENTER", 0, -140)
    else
        craftTimer:SetPoint("BOTTOM", anchor, "TOP", 0, 8)
    end
end

local function RefreshCraftTimer()
    local _, _, _, startMS, endMS, isCraft, castID = UnitCastingInfo("player")
    startMS, endMS = Number(startMS), Number(endMS)
    local now = GetTime()
    if (issecretvalue and issecretvalue(isCraft)) or not isCraft or not startMS or not endMS or endMS <= startMS or endMS <= now * 1000 then
        HideCraftTimer()
        return
    end

    if issecretvalue and issecretvalue(castID) then castID = nil end
    castID = castID or startMS
    if castID ~= currentCast then
        currentCast = castID
        -- The client counts only the repeats after the current cast.
        queuedCrafts = math.max(0, Number(C_TradeSkillUI.GetRemainingRecasts()) or 0)
        craftDuration = (endMS - startMS) / 1000
    end
    local remaining = math.ceil(endMS / 1000 - now + queuedCrafts * craftDuration)
    craftText:SetFormattedText("До конца крафта %d:%02d", math.floor(remaining / 60), remaining % 60)
    PositionCraftTimer()
    craftTimer:Show()
end

local function CreateTimerBox()
    local box = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    box:SetSize(218, 32)
    box:SetFrameStrata("HIGH")
    box:SetClampedToScreen(true)
    box:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    box:SetBackdropColor(0.04, 0.03, 0.02, 0.94)
    local label = box:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    label:SetPoint("CENTER")
    return box, label
end

function ns.ApplyCraftTimer()
    if not (ns.ProfEnabled() and ns.db.features.craftTimer) then
        if craftTimer then craftTimer:UnregisterAllEvents() end
        HideCraftTimer()
        return
    end
    if not C_TradeSkillUI or not C_TradeSkillUI.GetRemainingRecasts then return end

    if not craftTimer then
        craftTimer, craftText = CreateTimerBox()
        craftTimer:SetMovable(true)
        craftTimer:EnableMouse(true)
        craftTimer:RegisterForDrag("LeftButton")
        craftTimer:SetScript("OnDragStart", craftTimer.StartMoving)
        craftTimer:SetScript("OnDragStop", craftTimer.StopMovingOrSizing)
        craftTimer:SetScript("OnHide", craftTimer.StopMovingOrSizing)
        craftTimer:SetScript("OnEvent", RefreshCraftTimer)
        local elapsedSinceUpdate = 0
        craftTimer:SetScript("OnUpdate", function(_, elapsed)
            elapsedSinceUpdate = elapsedSinceUpdate + elapsed
            if elapsedSinceUpdate < 0.1 then return end
            elapsedSinceUpdate = 0
            RefreshCraftTimer()
        end)
    end
    craftTimer:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
    craftTimer:RegisterEvent("UPDATE_TRADESKILL_CAST_STOPPED")
    RefreshCraftTimer()
end

ns.RegisterMessage("RAINON_DB_READY", ns.ApplyCraftTimer)
ns.RegisterMessage("RAINON_PROFESSIONS_TOGGLED", ns.ApplyCraftTimer)
