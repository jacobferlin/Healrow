local _, addon = ...

local PartyUnits = {}

--- List party unit tokens, player first; count includes the player.
--- A solo count of zero preserves the player row. Not suitable for raid counts.
--- @param count number Total party size, or zero when solo.
--- @return table units An ordered sequence of unit tokens.
function PartyUnits.forPartyCount(count)
    local units = { "player" }
    for index = 1, count - 1 do
        units[#units + 1] = "party" .. index
    end
    return units
end

addon.PartyUnits = PartyUnits
