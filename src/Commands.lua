local _, addon = ...

local Commands = {}
addon.Commands = Commands

--- Apply a buttons command to settings through the supplied count updater.
--- message excludes the /healrow prefix; setCount(settings, count) mutates settings.
--- inCombatLockdown is WoW's combat check (or a test replacement); reject while locked.
--- Command feedback and WoW registration are handled separately.
function Commands.handle(message, settings, setCount, inCombatLockdown)
    if inCombatLockdown() then
        return false
    end

    local countText = message:match("^buttons%s+(%S+)$")
    return setCount(settings, tonumber(countText))
end
