local _, addon = ...

local SpellButton = {}

function SpellButton.create(parent, createFrame)
    local button = createFrame("Button", nil, parent, "SecureActionButtonTemplate")
    button:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
    return button
end

function SpellButton.configure(button, action)
    button:SetAttribute("type", action.type)
    button:SetAttribute("spell", action.spell)
    button:SetAttribute("unit", action.unit)
end

addon.SpellButton = SpellButton
