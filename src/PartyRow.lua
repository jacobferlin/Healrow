local _, addon = ...

local PartyRow = {}

--- Assign a fixed roster token and delegate row visibility to WoW's unit watch.
--- Call outside combat on a row prepared for secure unit watching.
--- Child healing buttons must target the same unit; name updates are separate.
--- @param row table WoW row frame or a fake supporting SetAttribute.
--- @param unit string Fixed unit token, such as "player" or "party1".
--- @param registerUnitWatch function Injected WoW RegisterUnitWatch, or a test fake.
function PartyRow.watchUnit(row, unit, registerUnitWatch)
    row:SetAttribute("unit", unit)
    registerUnitWatch(row)
end

addon.PartyRow = PartyRow
