local loadModule = dofile("tests/support/loadModule.lua")

describe("SpellButton", function()
    it("creates and returns a secure spell button under the supplied parent", function()
        local parent = {}
        local createdButton = {}
        function createdButton:RegisterForClicks() end
        local request

        local function createFrame(frameType, name, frameParent, template)
            request = {
                frameType = frameType,
                name = name,
                parent = frameParent,
                template = template,
            }
            return createdButton
        end

        local SpellButton = loadModule("SpellButton")
        local button = SpellButton.create(parent, createFrame)

        assert.is_table(request)
        assert.are.equal("Button", request.frameType)
        assert.is_nil(request.name)
        assert.are.equal(parent, request.parent)
        assert.are.equal("SecureActionButtonTemplate", request.template)
        assert.are.equal(createdButton, button)
    end)

    it("registers the spell button for left-button press and release", function()
        local button = {}
        local registeredClicks

        function button:RegisterForClicks(...)
            registeredClicks = { ... }
        end

        local function createFrame()
            return button
        end

        local SpellButton = loadModule("SpellButton")
        SpellButton.create({}, createFrame)

        assert.are.same({ "LeftButtonDown", "LeftButtonUp" }, registeredClicks)
    end)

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
