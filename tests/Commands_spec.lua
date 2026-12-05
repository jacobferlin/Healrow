local loadModule = dofile("tests/support/loadModule.lua")

describe("Commands", function()
    local function outOfCombat()
        return false
    end

    it("does not request a layout update during combat", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = ButtonSettings.defaults()
        local layoutRequested = false
        local function applyLayout()
            layoutRequested = true
        end
        local function inCombatLockdown()
            return true
        end

        local accepted = Commands.handle("buttons 4", settings,
            ButtonSettings.setCount, inCombatLockdown, applyLayout)

        assert.is_false(accepted)
        assert.is_false(layoutRequested)
    end)

    it("does not request a layout update for an invalid count", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = ButtonSettings.defaults()
        local layoutRequested = false
        local function applyLayout()
            layoutRequested = true
        end

        local accepted = Commands.handle("buttons invalid", settings,
            ButtonSettings.setCount, outOfCombat, applyLayout)

        assert.is_false(accepted)
        assert.is_false(layoutRequested)
    end)

    it("requests a layout update after accepting the new count", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = ButtonSettings.defaults()
        local appliedSettings
        local countWhenApplied
        local function applyLayout(updatedSettings)
            appliedSettings = updatedSettings
            countWhenApplied = updatedSettings.count
        end

        local accepted = Commands.handle("buttons 4", settings,
            ButtonSettings.setCount, outOfCombat, applyLayout)

        assert.is_true(accepted)
        assert.are.equal(settings, appliedSettings)
        assert.are.equal(4, countWhenApplied)
    end)

    it("rejects count changes during combat without changing settings", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }
        local function inCombatLockdown()
            return true
        end

        local accepted = Commands.handle("buttons 4", settings,
            ButtonSettings.setCount, inCombatLockdown)

        assert.are.same({
            count = 3,
            spells = { [1] = 12345, [3] = 67890 },
        }, settings)
        assert.is_false(accepted)
    end)

    it("rejects non-numeric count text without changing settings", function()
        local ButtonSettings = loadModule("ButtonSettings")
        local Commands = loadModule("Commands")
        local settings = { count = 3, spells = { [1] = 12345, [3] = 67890 } }

        local accepted = Commands.handle("buttons invalid", settings,
            ButtonSettings.setCount, outOfCombat)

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

        Commands.handle("buttons 4", settings, ButtonSettings.setCount, outOfCombat)

        assert.are.equal(4, settings.count)
    end)
end)
