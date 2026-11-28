local _, addon = ...

local PartyUnits = {}

function PartyUnits.forPartyCount(count)
    local units = { "player" }
    for index = 1, count - 1 do
        units[#units + 1] = "party" .. index
    end
    return units
end

addon.PartyUnits = PartyUnits
