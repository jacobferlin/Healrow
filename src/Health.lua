local _, addon = ...

local Health = {}

--- Calculate a bar's filled fraction without calling WoW or changing the UI.
--- @param current number Current health, between zero and maximum.
--- @param maximum number Maximum health; must be greater than zero.
--- @return number fraction Filled proportion, from zero to one for valid inputs.
function Health.fraction(current, maximum)
    return current / maximum
end

addon.Health = Health
