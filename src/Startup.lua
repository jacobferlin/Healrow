local _, addon = ...

local function createRow(unit, index)
    local row = CreateFrame("Frame", nil, UIParent)
    row:SetSize(340, 40)
    row:SetPoint("CENTER", UIParent, "CENTER", 0, -(index - 1) * 48)

    local name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    name:SetPoint("LEFT", row, "LEFT", 8, 0)
    name:SetWidth(200)
    name:SetJustifyH("LEFT")
    name:SetText(GetUnitName(unit, true))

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
end

-- Raid units use different tokens; keep the solo prototype in raids for now.
local count = IsInRaid() and 0 or GetNumGroupMembers()
local units = addon.PartyUnits.forPartyCount(count)
for index, unit in ipairs(units) do
    createRow(unit, index)
end
