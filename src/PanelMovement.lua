local _, addon = ...

local PanelMovement = {}

--- Finish a drag only when protected panel movement is allowed.
--- @param panel table WoW frame supporting StopMovingOrSizing and GetPoint, or a test fake.
--- @param inCombatLockdown function Injected WoW InCombatLockdown, or a test fake.
--- @param settings table Optional character settings; records the final position when supplied.
--- Assumes screen-relative movement; saves anchor names/offsets, never the frame object.
--- Does not stop movement during combat; mid-drag combat entry is unresolved.
function PanelMovement.stop(panel, inCombatLockdown, settings)
    if not inCombatLockdown() then
        panel:StopMovingOrSizing()
        if settings then
            local point, _, relativePoint, x, y = panel:GetPoint(1)
            settings.position = { point = point, relativePoint = relativePoint, x = x, y = y }
        end
    end
end

addon.PanelMovement = PanelMovement
