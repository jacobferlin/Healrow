local _, addon = ...

local ButtonSettings = {}
addon.ButtonSettings = ButtonSettings

--- Return fresh character defaults: three visible slots with no assigned spells.
function ButtonSettings.defaults()
    return { count = 3, spells = {} }
end

--- Update the visible slot count in place; spell assignments are untouched.
--- Currently supports increasing to a valid count; shrinking/validation are pending.
function ButtonSettings.setCount(settings, count)
    settings.count = count
end
