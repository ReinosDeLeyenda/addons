local addonName, NS = ...

local spellAreaIDs = {
    [27105]=true,[27769]=true,[30181]=true,[30550]=true,[30557]=true,
    [30562]=true,[30567]=true,[32096]=true,[32098]=true,[32407]=true,
    [32649]=true,[33836]=true,[34102]=true,[35480]=true,[35481]=true,
    [35482]=true,[35483]=true,[36216]=true,[36217]=true,[36218]=true,
    [36219]=true,[37475]=true,[39331]=true,[39960]=true,[40200]=true,
    [40214]=true,[40567]=true,[40568]=true,[40572]=true,[40573]=true,
    [40575]=true,[40576]=true,[40623]=true,[40624]=true,[40625]=true,
    [40626]=true,[40627]=true,[40628]=true,[41608]=true,[41609]=true,
    [41610]=true,[41611]=true,[41617]=true,[41618]=true,[41619]=true,
    [41620]=true,[42202]=true,[43889]=true,[44018]=true,[45087]=true,
    [45373]=true,[45614]=true,[45844]=true,[46079]=true,[46234]=true,
    [46302]=true,[46424]=true,[46837]=true,[46839]=true,[46999]=true,
    [47396]=true,[47418]=true,[47546]=true,[47917]=true,[48358]=true,
    [48761]=true,[48763]=true,[49416]=true,[49417]=true,[50012]=true,
    [50225]=true,[50226]=true,[50426]=true,[50735]=true,[51116]=true,
    [51671]=true,[51721]=true,[51852]=true,[51915]=true,[52214]=true,
    [52217]=true,[52351]=true,[52484]=true,[52485]=true,[52597]=true,
    [52598]=true,[52637]=true,[52707]=true,[52950]=true,[53081]=true,
    [53107]=true,[53405]=true,[54119]=true,[54502]=true,[54504]=true,
    [54635]=true,[55012]=true,[55164]=true,[55173]=true,[55782]=true,
    [55783]=true,[55858]=true,[55952]=true,[56057]=true,[56305]=true,
    [56526]=true,[56582]=true,[56617]=true,[56618]=true,[56771]=true,
    [56772]=true,[56773]=true,[56774]=true,[57569]=true,[57673]=true,
    [57674]=true,[57745]=true,[57940]=true,[58045]=true,[58139]=true,
    [58354]=true,[58361]=true,[58530]=true,[58551]=true,[58600]=true,
    [58730]=true,[58863]=true,[58932]=true,[59062]=true,[59073]=true,
    [59087]=true,[60027]=true,[60028]=true,[60194]=true,[60197]=true,
    [60778]=true,[60922]=true,[60943]=true,[60963]=true,[61209]=true,
    [64373]=true,[64576]=true,[66523]=true,[66855]=true,[67471]=true,
    [68085]=true,[68132]=true,[68719]=true,[68720]=true,
    [70056]=true,[70057]=true,[70193]=true,[71313]=true,[71314]=true,
    [72293]=true,[73001]=true,[74092]=true,[74276]=true,[74310]=true,
    [74410]=true,[74411]=true,[74982]=true,[75434]=true
}

-- Hechizos que solo aplican cambio de fase en Conquista del Invierno (MapID 4197 / 502)
local wintergraspSpells = {
    [57940] = true,
    [58045] = true,
}

local function IsInWintergrasp()
    local mapID = GetCurrentMapAreaID()
    -- 502 es el MapID interno de Conquista del Invierno en WotLK 3.3.5a (4197 es AreaID)
    if mapID == 502 or GetRealZoneText() == "Wintergrasp" or GetRealZoneText() == "Conquista del Invierno" then
        return true
    end
    return false
end

local function IsValidPhaseSpell(id)
    if not spellAreaIDs[id] then
        return false
    end
    if wintergraspSpells[id] and not IsInWintergrasp() then
        return false
    end
    return true
end

function NS.InitPhasingTracker()
    local frame = CreateFrame("Frame", "ModernUI_PhasingFrame", UIParent)
    frame:SetSize(160, 32)
    frame:SetFrameStrata("MEDIUM")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")

    -- Estilo Azul Hielo nativo de ModernUI
    NS.ApplyIceBackdrop(frame, 0.90, 0.05, 0.14, 0.25, 14, 4)
    NS.AddTopGlow(frame, 22, 0.32, 4)

    -- Restaurar posición guardada o colocar junto al minimapa
    local function RestorePosition()
        frame:ClearAllPoints()
        local pos = ModernCharacterUI_GlobalDB and ModernCharacterUI_GlobalDB.phasingPos
        if pos and pos.point then
            frame:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
        else
            frame:SetPoint("TOPRIGHT", Minimap, "TOPLEFT", -12, -4)
        end
    end
    RestorePosition()

    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relPoint, x, y = self:GetPoint()
        ModernCharacterUI_GlobalDB = ModernCharacterUI_GlobalDB or {}
        ModernCharacterUI_GlobalDB.phasingPos = {
            point = point, relPoint = relPoint, x = x, y = y
        }
    end)

    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER", frame, "CENTER", 0, 0)
    text:SetJustifyH("CENTER")
    local cBody = NS.Theme.TEXT_BODY
    text:SetTextColor(cBody[1], cBody[2], cBody[3])

    local function UpdatePhaseDisplay()
        local activas = {}

        for i = 1, 40 do
            local nombre, _, _, _, _, _, _, _, _, _, id = UnitBuff("player", i)
            if not id then break end
            if IsValidPhaseSpell(id) then
                table.insert(activas, string.format("|cff7dd3fc%s|r |cff99d6ff[%d]|r", nombre, id))
            end
        end

        for i = 1, 40 do
            local nombre, _, _, _, _, _, _, _, _, _, id = UnitDebuff("player", i)
            if not id then break end
            if IsValidPhaseSpell(id) then
                table.insert(activas, string.format("|cffff7777%s|r |cff99d6ff[%d]|r", nombre, id))
            end
        end

        if #activas > 0 then
            text:SetText("|cffbae6fdFase Activa:|r\n" .. table.concat(activas, "\n"))
            frame:SetHeight(math.max(36, text:GetStringHeight() + 16))
            frame:SetWidth(math.max(150, text:GetStringWidth() + 24))
            frame:Show()
        else
            frame:Hide()
        end
    end

    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText("|cff66ccffModernUI - Detector de Fase|r")
        GameTooltip:AddLine("Muestra las auras de área o cambio de fase activas.", 0.85, 0.94, 1.0)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("|cffffffffArrastrar (Clic Izq):|r Mover recuadro", 0.65, 0.85, 1.0)
        GameTooltip:Show()
    end)

    frame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("UNIT_AURA")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:SetScript("OnEvent", function(self, event, unit)
        if event == "PLAYER_ENTERING_WORLD" then
            RestorePosition()
            UpdatePhaseDisplay()
        elseif event == "ZONE_CHANGED_NEW_AREA" then
            UpdatePhaseDisplay()
        elseif unit == "player" then
            UpdatePhaseDisplay()
        end
    end)

    UpdatePhaseDisplay()
end
