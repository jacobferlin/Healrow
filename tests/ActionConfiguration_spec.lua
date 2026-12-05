local loadModule = dofile("tests/support/loadModule.lua")

describe("ActionConfiguration", function()
    it("builds three empty actions for a row with default settings", function()
        local ActionConfiguration = loadModule("ActionConfiguration")
        local ButtonSettings = loadModule("ButtonSettings")

        local actions = ActionConfiguration.forSettings(ButtonSettings.defaults(), "party1")

        assert.are.same({
            { unit = "party1" },
            { unit = "party1" },
            { unit = "party1" },
        }, actions)
    end)

    it("A Holy Light button targets the player", function()
        local ActionConfiguration = loadModule("ActionConfiguration")

        -- An opaque fixture, not a verified Forever Holy Light spell ID.
        local holyLightSpellId = 12345

        local action = ActionConfiguration.forSpell(holyLightSpellId, "player")

        assert.are.equal("spell", action.type)
        assert.are.equal(holyLightSpellId, action.spell)
        assert.are.equal("player", action.unit)
    end)
end)
