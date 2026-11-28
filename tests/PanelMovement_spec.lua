local loadModule = dofile("tests/support/loadModule.lua")

describe("PanelMovement", function()
    it("does not stop or resize the panel while combat is locked", function()
        local PanelMovement = loadModule("PanelMovement")
        local stopped = false
        local panel = {
            StopMovingOrSizing = function()
                stopped = true
            end,
        }
        local function inCombatLockdown()
            return true
        end

        PanelMovement.stop(panel, inCombatLockdown)

        assert.is_false(stopped)
    end)
end)
