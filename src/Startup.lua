local addonName, addon = ...

local settings

-- All rows share this anchor so dragging preserves their spacing.
-- Position persistence is intentionally deferred; reload starts at the default anchor.
local panel = CreateFrame("Frame", nil, UIParent)
panel:SetSize(260, 237)
panel:SetPoint("TOP", UIParent, "CENTER", 0, 40)
panel:SetMovable(true)
panel:SetClampedToScreen(true)

--- Move the shared anchor only while protected layout changes are allowed.
local function startMoving()
    if not InCombatLockdown() then
        panel:StartMoving()
    end
end

--- Finish dragging a health bar; spell buttons have no drag handlers.
local function stopMoving()
    addon.PanelMovement.stop(panel, InCombatLockdown)
end

-- One transparent custom rim serves square buttons and wide bars.
local frameTexture = "Interface\\AddOns\\Healrow\\media\\BronzeFrame"

--- Draw the custom rim on a 207x43 preview, preserving square-button corner size.
--- Eight slices omit the transparent center; call outside combat during startup.
local function drawHealthBorder(frame)
    local source = { 0, 0.16, 0.84, 1 }
    local corner = 43 * 0.16
    local targetX = { 0, corner, 207 - corner, 207 }
    local targetY = { 0, corner, 43 - corner, 43 }
    for column = 1, 3 do
        for line = 1, 3 do
            if column ~= 2 or line ~= 2 then
                local slice = frame:CreateTexture(nil, "OVERLAY", nil, 1)
                slice:SetTexture(frameTexture)
                slice:SetTexCoord(source[column], source[column + 1],
                    source[line], source[line + 1])
                slice:SetPoint("TOPLEFT", frame, "TOPLEFT",
                    targetX[column], -targetY[line])
                slice:SetSize(targetX[column + 1] - targetX[column],
                    targetY[line + 1] - targetY[line])
            end
        end
    end
end

--- Build a fixed-unit row and its configured spell slots after settings load, outside combat.
--- WoW owns visibility; row event callbacks refresh names/health, never protected attributes.
--- Return an updateSlots(settings) closure for later out-of-combat layout changes.
local function createRow(unit, index)
    local row = CreateFrame("Button", nil, panel, "SecureUnitButtonTemplate")
    row:EnableMouse(false)
    row:SetSize(212 + 48 * settings.count, 45)
    row:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -(index - 1) * 48)

    -- Read health on creation/show and on WoW-filtered changes for this token.
    -- BackdropTemplate supplies WoW's reusable background/border drawing methods.
    local healthPreview = CreateFrame("Frame", nil, row, "BackdropTemplate")
    healthPreview:SetSize(207, 43)
    healthPreview:SetPoint("LEFT", row, "LEFT", 0, 0)
    healthPreview:EnableMouse(true)
    healthPreview:RegisterForDrag("LeftButton")
    healthPreview:SetScript("OnDragStart", startMoving)
    healthPreview:SetScript("OnDragStop", stopMoving)
    healthPreview:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        tile = true,
        tileSize = 16,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })
    healthPreview:SetBackdropColor(0.06, 0.05, 0.04, 1)

    -- Native StatusBar handles protected health values inside WoW, not Lua math.
    local fill = CreateFrame("StatusBar", nil, healthPreview)
    fill:EnableMouse(false)
    fill:SetPoint("TOPLEFT", healthPreview, "TOPLEFT", 3, -2)
    fill:SetSize(201, 38)
    -- A gentle vertical shade avoids the stock status texture's strong center shine.
    fill:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    fill:GetStatusBarTexture():SetGradient("VERTICAL",
        CreateColor(0.07, 0.36, 0.04, 1),
        CreateColor(0.12, 0.52, 0.07, 1))

    -- Child frame keeps the rim and name above the native bar's fill region.
    local foreground = CreateFrame("Frame", nil, fill)
    foreground:SetAllPoints(healthPreview)
    drawHealthBorder(foreground)

    local name = foreground:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    name:SetPoint("LEFT", healthPreview, "LEFT", 8, 0)
    name:SetWidth(191)
    name:SetJustifyH("LEFT")
    name:SetShadowColor(0, 0, 0, 1)
    name:SetShadowOffset(1, -1)

    --- Read the current occupant of this token; do not cache character identity.
    local function refreshName()
        name:SetText(GetUnitName(unit, true))
    end

    --- Forward this token's health to WoW without inspecting protected values.
    local function refreshHealth()
        addon.Health.updateBar(unit, fill, UnitHealth, UnitHealthMax)
    end

    row:SetScript("OnShow", function()
        refreshName()
        refreshHealth()
    end)
    row:SetScript("OnEvent", function(_, event)
        if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
            refreshHealth()
        else
            refreshName()
        end
    end)
    -- WoW filters health notifications to this row's fixed unit token.
    row:RegisterUnitEvent("UNIT_HEALTH", unit)
    row:RegisterUnitEvent("UNIT_MAXHEALTH", unit)
    row:RegisterEvent("GROUP_ROSTER_UPDATE")
    row:RegisterEvent("UNIT_NAME_UPDATE")
    row:RegisterEvent("PLAYER_ENTERING_WORLD")
    refreshName()
    refreshHealth()

    -- Retain allocated buttons so shrinking/growing never duplicates secure frames.
    local slots = {}
    --- Apply current assignments and slot visibility; caller must be outside combat.
    local function updateSlots(updatedSettings)
        row:SetWidth(212 + 48 * updatedSettings.count)
        local actions = addon.ActionConfiguration.forSettings(updatedSettings, unit)
        for slot, action in ipairs(actions) do
            if slots[slot] == nil then
                local button = addon.SpellButton.create(row, CreateFrame)
                button:SetSize(43, 43)
                button:SetPoint("LEFT", row, "LEFT", 217 + (slot - 1) * 48, 0)

                -- Resolve artwork from the same spell ID used by the secure action.
                local icon = button:CreateTexture(nil, "BACKGROUND")
                icon:SetAllPoints(button)
                -- The mask includes padding: use its native atlas size, not the icon's size,
                -- so the visible cutout fills the rim rather than shrinking the spell artwork.
                local iconMask = button:CreateMaskTexture()
                iconMask:SetAtlas("UI-HUD-ActionBar-IconFrame-Mask", true)
                iconMask:SetPoint("CENTER", icon, "CENTER", 0, 0)
                iconMask:SetSize(iconMask:GetWidth() * 43 / 45, iconMask:GetHeight() * 43 / 45)
                icon:AddMaskTexture(iconMask)

                -- Custom rim shares height, material, and corner proportions with the bar.
                -- Keep separate feedback textures so the secure button still responds visually.
                button:SetNormalTexture(frameTexture)
                button:SetPushedTexture(frameTexture)
                button:SetHighlightTexture(frameTexture, "ADD")
                button:GetPushedTexture():SetVertexColor(0.65, 0.65, 0.65, 1)
                button:GetHighlightTexture():SetAlpha(0.25)
                slots[slot] = { button = button, icon = icon }
            end

            local entry = slots[slot]
            addon.SpellButton.configure(entry.button, action)
            if action.spell ~= nil then
                entry.icon:SetTexture(C_Spell.GetSpellTexture(action.spell))
                entry.icon:SetVertexColor(1, 1, 1, 1)
            else
                entry.icon:SetTexture("Interface\\Buttons\\WHITE8X8")
                entry.icon:SetVertexColor(0.06, 0.05, 0.04, 1)
            end
            entry.button:Show()
        end
        for slot = updatedSettings.count + 1, #slots do
            -- Removed assignments must not survive on a retained secure button.
            addon.SpellButton.configure(slots[slot].button, { unit = unit })
            slots[slot].button:Hide()
        end
    end
    updateSlots(settings)

    -- Register last: the watch may immediately show or hide the whole row.
    addon.PartyRow.watchUnit(row, unit, RegisterUnitWatch)
    return updateSlots
end

local rowUpdaters = {}

--- Resize existing rows after an accepted command, outside combat only.
--- Reuses buttons and refreshes secure attributes from the updated settings.
local function applyLayout(updatedSettings)
    panel:SetWidth(212 + 48 * updatedSettings.count)
    for _, updateSlots in ipairs(rowUpdaters) do
        updateSlots(updatedSettings)
    end
end

SLASH_HEALROW1 = "/healrow"
--- WoW supplies command text; this boundary supplies settings and real WoW dependencies.
--- Commands reject combat changes before modifying settings or protected UI.
SlashCmdList["HEALROW"] = function(message)
    local accepted = addon.Commands.handle(message, settings,
        addon.ButtonSettings.setCount, InCombatLockdown, applyLayout)

    if accepted then
        print("Healrow: button count set to " .. settings.count .. ".")
    elseif InCombatLockdown() then
        print("Healrow: button count cannot be changed during combat.")
    else
        print("Healrow: use /healrow buttons N, where N is a whole number from 1 to 10.")
    end
end

-- Saved variables are available after this addon's ADDON_LOADED event.
-- Keep the command's local reference and WoW's saved global on the same table.
local settingsLoader = CreateFrame("Frame")
settingsLoader:RegisterEvent("ADDON_LOADED")
settingsLoader:SetScript("OnEvent", function(self, event, loadedAddonName)
    if loadedAddonName ~= addonName then
        return
    end

    HealrowCharacterSettings = addon.ButtonSettings.load(HealrowCharacterSettings)
    settings = HealrowCharacterSettings
    -- 207px bar, 10px gap, then 43px buttons separated by 5px gaps.
    panel:SetWidth(212 + 48 * settings.count)
    -- Allocate rows once; unit watches handle occupancy without rebuilding frames.
    local units = { "player", "party1", "party2", "party3", "party4" }
    for index, unit in ipairs(units) do
        rowUpdaters[index] = createRow(unit, index)
    end
    self:UnregisterEvent("ADDON_LOADED")
end)
