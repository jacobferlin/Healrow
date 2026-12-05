local _, addon = ...

local Commands = {}
addon.Commands = Commands

--- Apply a buttons command to settings through the supplied count updater.
--- message excludes the /healrow prefix; setCount(settings, count) mutates settings.
--- inCombatLockdown is WoW's combat check (or a test replacement); reject while locked.
--- Optional applyLayout(settings) updates UI after acceptance; called outside combat.
--- Command feedback and WoW registration are handled separately.
function Commands.handle(message, settings, setCount, inCombatLockdown, applyLayout)
    if inCombatLockdown() then
        return false
    end

    local countText = message:match("^buttons%s+(%S+)$")
    local accepted = setCount(settings, tonumber(countText))
    if accepted and applyLayout then
        applyLayout(settings)
    end
    return accepted
end
