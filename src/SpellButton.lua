local _, addon = ...

local SpellButton = {}

function SpellButton.configure(button, action)
    button:SetAttribute("type", action.type)
    button:SetAttribute("spell", action.spell)
    button:SetAttribute("unit", action.unit)
end

addon.SpellButton = SpellButton
