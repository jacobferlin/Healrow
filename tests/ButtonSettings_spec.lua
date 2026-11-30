local loadModule = dofile("tests/support/loadModule.lua")

describe("ButtonSettings", function()
    it("starts with three empty spell slots", function()
        local ButtonSettings = loadModule("ButtonSettings")

        local settings = ButtonSettings.defaults()

        assert.are.same({ count = 3, spells = {} }, settings)
    end)

    it("preserves assigned spells when increasing from three to five slots", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }

        ButtonSettings.setCount(settings, 5)

        assert.are.same({
            count = 5,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
    end)
end)
