local _, addon = ...

local ButtonSettings = {}
addon.ButtonSettings = ButtonSettings

--- Return fresh character defaults: three visible slots with no assigned spells.
function ButtonSettings.defaults()
    return { count = 3, spells = {} }
end
