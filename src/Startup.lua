local _, addon = ...

--- Build a fixed-slot row and its spell button during addon loading, outside combat.
--- WoW owns visibility; event callbacks only refresh text, never protected attributes.
local function createRow(unit, index)
    local row = CreateFrame("Button", nil, UIParent, "SecureUnitButtonTemplate")
    row:EnableMouse(false)
    row:SetSize(340, 40)
    row:SetPoint("CENTER", UIParent, "CENTER", 0, -(index - 1) * 48)

    local name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    name:SetPoint("LEFT", row, "LEFT", 8, 0)
    name:SetWidth(200)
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
