local loadModule = dofile("tests/support/loadModule.lua")

describe("PartyUnits", function()
    it("keeps the player row when the party count is zero", function()
        local PartyUnits = loadModule("PartyUnits")

        local units = PartyUnits.forPartyCount(0)

        assert.are.same({ "player" }, units)
    end)

    it("includes the player and two others for a party count of three", function()
        local PartyUnits = loadModule("PartyUnits")

        local units = PartyUnits.forPartyCount(3)

        assert.are.same({ "player", "party1", "party2" }, units)
    end)
end)
