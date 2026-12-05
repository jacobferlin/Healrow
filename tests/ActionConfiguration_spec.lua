local loadModule = dofile("tests/support/loadModule.lua")

describe("ActionConfiguration", function()
    it("builds exactly five row actions when the configured count is five", function()
        local ActionConfiguration = loadModule("ActionConfiguration")
        local settings = { count = 5, spells = {} }

        local actions = ActionConfiguration.forSettings(settings, "party1")

        assert.are.same({
            { unit = "party1" },
            { unit = "party1" },
            { unit = "party1" },
            { unit = "party1" },
            { unit = "party1" },
        }, actions)
    end)

    it("keeps an assigned spell in its slot and targets the row's unit", function()
        local ActionConfiguration = loadModule("ActionConfiguration")
        local settings = { count = 3, spells = { [2] = 12345 } }

        local actions = ActionConfiguration.forSettings(settings, "party2")

        assert.are.same({
            { unit = "party2" },
            { type = "spell", spell = 12345, unit = "party2" },
            { unit = "party2" },
        }, actions)
    end)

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
