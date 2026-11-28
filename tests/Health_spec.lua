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
end)
