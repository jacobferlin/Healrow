local _, addon = ...

local Health = {}

--- Calculate a bar's filled fraction without calling WoW or changing the UI.
--- @param current number Current health, between zero and maximum.
--- @param maximum number Nonnegative maximum health; zero produces an empty bar.
--- @return number fraction Filled proportion, from zero to one for valid inputs.
function Health.fraction(current, maximum)
    if maximum == 0 then
        return 0
    end
    return current / maximum
end

addon.Health = Health
