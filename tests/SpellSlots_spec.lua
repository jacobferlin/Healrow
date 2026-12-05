local loadModule = dofile("tests/support/loadModule.lua")

describe("SpellSlots", function()
    it("reuses the original buttons after shrinking and growing again", function()
        local SpellSlots = loadModule("SpellSlots")
        local slots = {}
        local created = {}
        local function createButton()
            local button = {}
            created[#created + 1] = button
            return button
        end
        local function configureButton() end
        local threeActions = {
            { unit = "party1" },
            { unit = "party1" },
            { unit = "party1" },
        }

        SpellSlots.update(slots, threeActions, createButton, configureButton)
        local first, second, third = slots[1], slots[2], slots[3]
        SpellSlots.update(slots, { { unit = "party1" } }, createButton, configureButton)
        SpellSlots.update(slots, threeActions, createButton, configureButton)

        assert.are.equal(3, #created)
        assert.are.equal(first, slots[1])
        assert.are.equal(second, slots[2])
        assert.are.equal(third, slots[3])
    end)
end)
