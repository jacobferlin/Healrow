local loadModule = dofile("tests/support/loadModule.lua")

describe("Commands", function()
    it("changes the configured count from buttons command text", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = ButtonSettings.defaults()

        Commands.handle("buttons 4", settings, ButtonSettings.setCount)

        assert.are.equal(4, settings.count)
    end)
end)
