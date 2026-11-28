local _, addon = ...

local PanelMovement = {}

--- Finish a drag only when protected panel movement is allowed.
--- @param panel table WoW frame supporting StopMovingOrSizing, or a test fake.
--- @param inCombatLockdown function Injected WoW InCombatLockdown, or a test fake.
--- Does not stop movement during combat; mid-drag combat entry is unresolved.
function PanelMovement.stop(panel, inCombatLockdown)
    if not inCombatLockdown() then
        panel:StopMovingOrSizing()
    end
end

addon.PanelMovement = PanelMovement
