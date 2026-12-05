local _, addon = ...

local SpellSlots = {}
addon.SpellSlots = SpellSlots

--- Create or reuse buttons for a dense list of actions; call outside combat.
--- slots retains allocated buttons, including slots beyond the current action count.
--- createButton(slot) returns a button; configureButton(button, action) applies its action.
--- Both callbacks are injected by the UI boundary. Visibility/clearing are not handled yet.
function SpellSlots.update(slots, actions, createButton, configureButton)
    for slot, action in ipairs(actions) do
        if slots[slot] == nil then
            slots[slot] = createButton(slot)
        end
        configureButton(slots[slot], action)
    end
end
