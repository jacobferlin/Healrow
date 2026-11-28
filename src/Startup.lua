local _, addon = ...

-- All rows share this anchor so dragging preserves their spacing.
-- Position persistence is intentionally deferred; reload starts at the default anchor.
local panel = CreateFrame("Frame", nil, UIParent)
panel:SetSize(260, 260)
panel:SetPoint("TOP", UIParent, "CENTER", 0, 40)
panel:SetMovable(true)
panel:SetClampedToScreen(true)

local handle = CreateFrame("Frame", nil, panel)
handle:SetSize(260, 24)
handle:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
handle:EnableMouse(true)
handle:RegisterForDrag("LeftButton")

local handleBackground = handle:CreateTexture(nil, "BACKGROUND")
handleBackground:SetAllPoints(handle)
handleBackground:SetColorTexture(0.08, 0.1, 0.15, 0.85)

local handleLabel = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
handleLabel:SetPoint("CENTER", handle, "CENTER", 0, 0)
handleLabel:SetText("Healrow - drag to move")

--- Start moving the shared anchor only while protected layout changes are allowed.
handle:SetScript("OnDragStart", function()
    if not InCombatLockdown() then
        panel:StartMoving()
    end
end)

--- Finish an active drag; spell buttons have no drag handlers.
handle:SetScript("OnDragStop", function()
    panel:StopMovingOrSizing()
end)

-- One transparent custom rim serves square buttons and wide bars.
local frameTexture = "Interface\\AddOns\\Healrow\\media\\BronzeFrame"

--- Draw the custom rim on a 207x43 preview, preserving square-button corner size.
--- Eight slices omit the transparent center; call outside combat during startup.
local function drawHealthBorder(frame)
    local source = { 0, 0.16, 0.84, 1 }
    local corner = 43 * 0.16
    local targetX = { 0, corner, 207 - corner, 207 }
    local targetY = { 0, corner, 43 - corner, 43 }
    for column = 1, 3 do
        for line = 1, 3 do
            if column ~= 2 or line ~= 2 then
                local slice = frame:CreateTexture(nil, "OVERLAY", nil, 1)
                slice:SetTexture(frameTexture)
                slice:SetTexCoord(source[column], source[column + 1],
                    source[line], source[line + 1])
                slice:SetPoint("TOPLEFT", frame, "TOPLEFT",
                    targetX[column], -targetY[line])
                slice:SetSize(targetX[column + 1] - targetX[column],
                    targetY[line + 1] - targetY[line])
            end
        end
    end
end

--- Build a fixed-slot row and its spell button during addon loading, outside combat.
--- WoW owns visibility; event callbacks only refresh text, never protected attributes.
local function createRow(unit, index)
    local row = CreateFrame("Button", nil, panel, "SecureUnitButtonTemplate")
    row:EnableMouse(false)
    row:SetSize(260, 45)
    row:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -28 - (index - 1) * 48)

    -- Appearance preview only: a full green texture, not a live health reading.
    -- BackdropTemplate supplies WoW's reusable background/border drawing methods.
    local healthPreview = CreateFrame("Frame", nil, row, "BackdropTemplate")
    healthPreview:SetSize(207, 43)
    healthPreview:SetPoint("LEFT", row, "LEFT", 0, 0)
    healthPreview:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        tile = true,
        tileSize = 16,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    healthPreview:SetBackdropColor(0.06, 0.05, 0.04, 1)

    local fill = healthPreview:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", healthPreview, "TOPLEFT", 3, -2)
    fill:SetPoint("BOTTOMRIGHT", healthPreview, "BOTTOMRIGHT", -3, 3)
    -- A gentle vertical shade avoids the stock status texture's strong center shine.
    fill:SetColorTexture(1, 1, 1, 1)
    fill:SetGradient("VERTICAL",
        CreateColor(0.07, 0.36, 0.04, 1),
        CreateColor(0.12, 0.52, 0.07, 1))

    drawHealthBorder(healthPreview)

    local name = healthPreview:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    name:SetPoint("LEFT", healthPreview, "LEFT", 8, 0)
    name:SetWidth(191)
    name:SetJustifyH("LEFT")
    name:SetShadowColor(0, 0, 0, 1)
    name:SetShadowOffset(1, -1)

    --- Read the current occupant of this token; do not cache character identity.
    local function refreshName()
        name:SetText(GetUnitName(unit, true))
    end

    row:SetScript("OnShow", refreshName)
    row:SetScript("OnEvent", refreshName)
    row:RegisterEvent("GROUP_ROSTER_UPDATE")
    row:RegisterEvent("UNIT_NAME_UPDATE")
    row:RegisterEvent("PLAYER_ENTERING_WORLD")
    refreshName()

    -- Temporary prototype: Holy Light ID confirmed on the development character.
    local action = addon.ActionConfiguration.forSpell(647, unit)
    local button = addon.SpellButton.create(row, CreateFrame)
    addon.SpellButton.configure(button, action)

    button:SetSize(43, 43)
    button:SetPoint("RIGHT", row, "RIGHT", 0, 0)

    -- Resolve artwork from the same spell ID used by the secure action.
    local icon = button:CreateTexture(nil, "BACKGROUND")
    icon:SetAllPoints(button)
    icon:SetTexture(C_Spell.GetSpellTexture(action.spell))

    -- The mask includes padding: use its native atlas size, not the icon's size,
    -- so the visible cutout fills the rim rather than shrinking the spell artwork.
    local iconMask = button:CreateMaskTexture()
    iconMask:SetAtlas("UI-HUD-ActionBar-IconFrame-Mask", true)
    iconMask:SetPoint("CENTER", icon, "CENTER", 0, 0)
    iconMask:SetSize(iconMask:GetWidth() * 43 / 45, iconMask:GetHeight() * 43 / 45)
    icon:AddMaskTexture(iconMask)

    -- Custom rim shares height, material, and corner proportions with the bar.
    -- Keep separate feedback textures so the secure button still responds visually.
    button:SetNormalTexture(frameTexture)
    button:SetPushedTexture(frameTexture)
    button:SetHighlightTexture(frameTexture, "ADD")
    button:GetPushedTexture():SetVertexColor(0.65, 0.65, 0.65, 1)
    button:GetHighlightTexture():SetAlpha(0.25)

    -- Register last: the watch may immediately show or hide the whole row.
    addon.PartyRow.watchUnit(row, unit, RegisterUnitWatch)
end

-- Allocate all slots once. Unit watches handle occupancy without rebuilding frames.
local units = { "player", "party1", "party2", "party3", "party4" }
for index, unit in ipairs(units) do
    createRow(unit, index)
end
