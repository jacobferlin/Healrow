describe("Addon loading", function()
    it("registers both modules on the shared addon table", function()
        local addon = {}

        local loadActionConfiguration = assert(loadfile("src/ActionConfiguration.lua"))
        local loadSpellButton = assert(loadfile("src/SpellButton.lua"))

        loadActionConfiguration("Healrow", addon)
        loadSpellButton("Healrow", addon)

        assert.is_table(addon.ActionConfiguration)
        assert.is_function(addon.ActionConfiguration.forSpell)
        assert.is_table(addon.SpellButton)
        assert.is_function(addon.SpellButton.configure)
    end)
end)
