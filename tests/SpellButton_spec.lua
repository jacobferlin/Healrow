local loadModule = dofile("tests/support/loadModule.lua")

describe("SpellButton", function()
    it("applies the spell action attributes to the button", function()
        local action = {
            type = "spell",
            spell = 12345,
            unit = "player",
        }
        local button = { attributes = {} }

        function button:SetAttribute(name, value)
            self.attributes[name] = value
        end

        local SpellButton = loadModule("SpellButton")
        SpellButton.configure(button, action)

        assert.are.same(action, button.attributes)
    end)
end)
