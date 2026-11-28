local _, addon = ...

local Health = {}

--- Calculate a fraction from ordinary numbers only, not WoW secret health values.
--- @param current number Current health, between zero and maximum.
--- @param maximum number Nonnegative maximum health; zero produces an empty bar.
--- @return number fraction Filled proportion, from zero to one for valid inputs.
function Health.fraction(current, maximum)
    if maximum == 0 then
        return 0
    end
    return current / maximum
end

--- Read a fraction from ordinary-number readers only; does not modify UI.
--- Do not pass Forever's UnitHealth APIs here: their results may be secret.
--- @param unit string WoW unit token, such as "player" or "party2".
--- @param unitHealth function Reader returning ordinary current health for the token.
--- @param unitHealthMax function Reader returning ordinary maximum health for the token.
--- @return number fraction Uses the same input contract as Health.fraction.
function Health.readFraction(unit, unitHealth, unitHealthMax)
    return Health.fraction(unitHealth(unit), unitHealthMax(unit))
end

--- Display health without inspecting values that WoW may mark secret.
--- @param unit string Fixed WoW unit token.
--- @param bar table StatusBar supporting secret-safe SetMinMaxValues and SetValue.
--- @param unitHealth function Injected UnitHealth; its result is forwarded unchanged.
--- @param unitHealthMax function Injected UnitHealthMax; forwarded unchanged.
function Health.updateBar(unit, bar, unitHealth, unitHealthMax)
    bar:SetMinMaxValues(0, unitHealthMax(unit))
    bar:SetValue(unitHealth(unit))
end

addon.Health = Health
