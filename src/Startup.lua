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

--- Build a fixed-slot row and its spell button during addon loading, outside combat.
--- WoW owns visibility; event callbacks only refresh text, never protected attributes.
local function createRow(unit, index)
    local row = CreateFrame("Button", nil, panel, "SecureUnitButtonTemplate")
    row:EnableMouse(false)
    row:SetSize(260, 40)
    row:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -28 - (index - 1) * 48)

    local name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    name:SetPoint("LEFT", row, "LEFT", 8, 0)
    name:SetWidth(120)
    name:SetJustifyH("LEFT")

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

    button:SetSize(120, 40)
    button:SetPoint("RIGHT", row, "RIGHT", 0, 0)

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(button)
    background:SetColorTexture(0.15, 0.25, 0.4, 1)

    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("CENTER", button, "CENTER", 0, 0)
    label:SetText("Holy Light")

    -- Register last: the watch may immediately show or hide the whole row.
    addon.PartyRow.watchUnit(row, unit, RegisterUnitWatch)
end

-- Allocate all slots once. Unit watches handle occupancy without rebuilding frames.
local units = { "player", "party1", "party2", "party3", "party4" }
for index, unit in ipairs(units) do
    createRow(unit, index)
end
