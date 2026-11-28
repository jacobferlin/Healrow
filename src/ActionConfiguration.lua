local _, addon = ...

local ActionConfiguration = {}

--- Build spell-action attributes without calling WoW or modifying a button.
--- @param spellId number Client-specific spell ID supplied by the caller.
--- @param unit string WoW unit token, such as "player" or "party1".
--- @return table action A fresh table containing type, spell, and unit.
function ActionConfiguration.forSpell(spellId, unit)
    return {
        type = "spell",
        spell = spellId,
        unit = unit,
    }
end

addon.ActionConfiguration = ActionConfiguration
