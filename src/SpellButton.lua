local _, addon = ...

local SpellButton = {}

--- Create a secure spell button; call outside combat.
--- @param parent table WoW frame that will contain the button.
--- @param createFrame function Injected WoW CreateFrame, or a test fake.
--- @return table button The created button, registered for left press/release.
function SpellButton.create(parent, createFrame)
    local button = createFrame("Button", nil, parent, "SecureActionButtonTemplate")
    button:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
    return button
end

--- Apply spell-action attributes to an existing button; call outside combat.
--- Mutates the button through SetAttribute; does not cast a spell itself.
--- @param button table WoW button or a fake supporting SetAttribute.
--- @param action table Spell-action attributes: type, spell, and unit.
function SpellButton.configure(button, action)
    button:SetAttribute("type", action.type)
    button:SetAttribute("spell", action.spell)
    button:SetAttribute("unit", action.unit)
end

addon.SpellButton = SpellButton
