local _, addon = ...

local ButtonSettings = {}
addon.ButtonSettings = ButtonSettings

--- Return fresh character defaults: three visible slots with no assigned spells.
function ButtonSettings.defaults()
    return { count = 3, spells = {} }
end

--- Update the visible slot count in place, clearing assignments in removed slots.
--- Return false without changes for counts outside 1–10; other validation is pending.
function ButtonSettings.setCount(settings, count)
    if count < 1 or count > 10 then
        return false
    end

    for slot = count + 1, settings.count do
        settings.spells[slot] = nil
    end
    settings.count = count
end
