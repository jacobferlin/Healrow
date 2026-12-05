local loadModule = dofile("tests/support/loadModule.lua")

describe("Commands", function()
    it("rejects non-numeric count text without changing settings", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }

        local accepted = Commands.handle("buttons invalid", settings, ButtonSettings.setCount)

        assert.is_false(accepted)
        assert.are.same({
            count = 3,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
    end)

    it("changes the configured count from buttons command text", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = ButtonSettings.defaults()

        Commands.handle("buttons 4", settings, ButtonSettings.setCount)

        assert.are.equal(4, settings.count)
    end)
end)
