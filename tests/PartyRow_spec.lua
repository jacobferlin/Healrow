local loadModule = dofile("tests/support/loadModule.lua")

describe("PartyRow", function()
    it("assigns a fixed unit before registering the row for unit watching", function()
        local row = { attributes = {} }
        function row:SetAttribute(name, value)
            self.attributes[name] = value
        end

        local watchedRow
        local unitWhenRegistered
        local function registerUnitWatch(frame)
            watchedRow = frame
            unitWhenRegistered = frame.attributes.unit
        end

        local PartyRow = loadModule("PartyRow")
        PartyRow.watchUnit(row, "party1", registerUnitWatch)

        assert.are.equal("party1", row.attributes.unit)
        assert.are.equal(row, watchedRow)
        assert.are.equal("party1", unitWhenRegistered)
    end)
end)
