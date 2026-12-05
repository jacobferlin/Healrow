local loadModule = dofile("tests/support/loadModule.lua")

describe("PanelMovement", function()
    it("preserves the saved position without reading the panel during combat", function()
        local PanelMovement = loadModule("PanelMovement")
        local settings = {
            position = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 120, y = -80 },
        }
        local panel = {}
        function panel:GetPoint()
            error("Panel position must not be read during combat")
        end
        function panel:StopMovingOrSizing()
            error("Panel movement must not be changed during combat")
        end
        local function inCombatLockdown()
            return true
        end

        PanelMovement.stop(panel, inCombatLockdown, settings)

        assert.are.same({
            position = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 120, y = -80 },
        }, settings)
    end)

    it("records the final panel position after stopping a drag outside combat", function()
        local PanelMovement = loadModule("PanelMovement")
        local settings = { count = 3, spells = {} }
        local stopped = false
        local relativeFrame = {}
        local panel = {}
        function panel:StopMovingOrSizing()
            stopped = true
        end
        function panel:GetPoint()
            assert.is_true(stopped)
            return "TOPLEFT", relativeFrame, "TOPLEFT", 120, -80
        end
        local function outOfCombat()
            return false
        end

        PanelMovement.stop(panel, outOfCombat, settings)

        assert.are.same({
            count = 3,
            spells = {},
            position = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 120, y = -80 },
        }, settings)
    end)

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
