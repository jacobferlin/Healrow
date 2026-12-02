local _, addon = ...

local ButtonSettings = {}
addon.ButtonSettings = ButtonSettings

--- Return fresh character defaults: three visible slots with no assigned spells.
function ButtonSettings.defaults()
    return { count = 3, spells = {} }
end

--- Update the visible slot count in place, clearing assignments in removed slots.
--- Assumes valid counts; input validation is not implemented yet.
function ButtonSettings.setCount(settings, count)
    for slot = count + 1, settings.count do
        settings.spells[slot] = nil
    end
    settings.count = count
end
