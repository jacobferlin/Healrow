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

--- Read a unit's current fill through injected health APIs; does not modify UI.
--- @param unit string WoW unit token, such as "player" or "party2".
--- @param unitHealth function WoW UnitHealth or a test fake, accepting the token.
--- @param unitHealthMax function WoW UnitHealthMax or a test fake, accepting the token.
--- @return number fraction Uses the same input contract as Health.fraction.
function Health.readFraction(unit, unitHealth, unitHealthMax)
    return Health.fraction(unitHealth(unit), unitHealthMax(unit))
end

addon.Health = Health
