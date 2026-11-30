local loadModule = dofile("tests/support/loadModule.lua")

describe("ButtonSettings", function()
    it("starts with three empty spell slots", function()
        local ButtonSettings = loadModule("ButtonSettings")

        local settings = ButtonSettings.defaults()

        assert.are.same({ count = 3, spells = {} }, settings)
    end)
end)
