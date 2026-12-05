local _, addon = ...

local ButtonSettings = {}
addon.ButtonSettings = ButtonSettings

--- Return fresh character defaults: three visible slots with no assigned spells.
function ButtonSettings.defaults()
    return { count = 3, spells = {} }
end

--- Preserve existing character settings, or return fresh defaults when saved is nil.
function ButtonSettings.load(saved)
    if saved == nil then
        return ButtonSettings.defaults()
    end

    return saved
end

--- Update the visible slot count in place, clearing assignments in removed slots.
--- Return true on success, or false without changes unless count is a whole number in 1–10.
function ButtonSettings.setCount(settings, count)
    if type(count) ~= "number" then
        return false
    end

    if count < 1 or count > 10 then
        return false
    end

    -- Only accept whole numbers: a fractional count has a nonzero remainder.
    if count % 1 ~= 0 then
        return false
    end

    for slot = count + 1, settings.count do
        settings.spells[slot] = nil
    end
    settings.count = count
    return true
end
