local _, addon = ...

local ActionConfiguration = {}

function ActionConfiguration.forSpell(spellId, unit)
    return {
        type = "spell",
        spell = spellId,
        unit = unit,
    }
end

addon.ActionConfiguration = ActionConfiguration
