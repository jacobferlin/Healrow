local loadModule = dofile("tests/support/loadModule.lua")

describe("ButtonSettings", function()
    it("loads defaults when the character has no saved settings", function()
        local ButtonSettings = loadModule("ButtonSettings")

        local settings = ButtonSettings.load(nil)

        assert.are.same({ count = 3, spells = {} }, settings)
    end)

    it("retains existing character settings when loading", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local saved = { count = 5, spells = { [1] = 12345, [3] = 67890 } }

        local settings = ButtonSettings.load(saved)

        assert.are.equal(saved, settings)
        assert.are.same({
            count = 5,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
    end)

    it("starts with three empty spell slots", function()
        local ButtonSettings = loadModule("ButtonSettings")

        local settings = ButtonSettings.defaults()

        assert.are.same({ count = 3, spells = {} }, settings)
    end)

    it("returns true when accepting a valid slot count", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local settings = ButtonSettings.defaults()

        local accepted = ButtonSettings.setCount(settings, 4)

        assert.is_true(accepted)
    end)

    it("rejects zero slots without changing settings", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }

        local accepted = ButtonSettings.setCount(settings, 0)

        assert.are.same({
            count = 3,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
        assert.is_false(accepted)
    end)

    it("rejects a non-numeric slot count without changing settings", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }

        local accepted = ButtonSettings.setCount(settings, "invalid")

        assert.are.same({
            count = 3,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
        assert.is_false(accepted)
    end)

    it("rejects a fractional slot count without changing settings", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }

        local accepted = ButtonSettings.setCount(settings, 3.5)

        assert.are.same({
            count = 3,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
        assert.is_false(accepted)
    end)

    it("rejects eleven slots without changing settings", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }

        local accepted = ButtonSettings.setCount(settings, 11)

        assert.are.same({
            count = 3,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
        assert.is_false(accepted)
    end)

    it("clears removed assignments when reducing from five to three slots", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local settings = {
            count = 5,
            spells = { [1] = 12345, [3] = 67890, [4] = 23456, [5] = 34567 },
        }

        ButtonSettings.setCount(settings, 3)

        assert.are.same({
            count = 3,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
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
