local loadModule = dofile("tests/support/loadModule.lua")

describe("Health", function()
    it("fills half the bar when current health is half of maximum health", function()
        local Health = loadModule("Health")

        local fraction = Health.fraction(320, 640)

        assert.are.equal(0.5, fraction)
    end)

    it("leaves the bar empty when maximum health is zero", function()
        local Health = loadModule("Health")

        local fraction = Health.fraction(0, 0)

        assert.are.equal(0, fraction)
    end)

    it("reads the requested unit's health instead of the player's health", function()
        local Health = loadModule("Health")
        local current = { player = 640, party2 = 150 }
        local maximum = { player = 640, party2 = 600 }
        local function unitHealth(unit)
            return current[unit]
        end
        local function unitHealthMax(unit)
            return maximum[unit]
        end

        local fraction = Health.readFraction("party2", unitHealth, unitHealthMax)

        assert.are.equal(0.25, fraction)
    end)
end)
