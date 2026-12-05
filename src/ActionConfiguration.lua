local _, addon = ...

local ActionConfiguration = {}

--- Build one action per configured slot for a row's unit without calling WoW.
--- settings.spells maps slot numbers to spell IDs; unassigned slots have only a unit.
function ActionConfiguration.forSettings(settings, unit)
    local actions = {}
    for slot = 1, settings.count do
        local spellId = settings.spells[slot]
        if spellId ~= nil then
            actions[slot] = ActionConfiguration.forSpell(spellId, unit)
        else
            actions[slot] = { unit = unit }
        end
    end
    return actions
end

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
