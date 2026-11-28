-- Run from the repository root: lua tests/run.lua
package.path = "./src/?.lua;" .. package.path

local function holy_light_button_targets_player()
    -- An opaque fixture: the client-specific Holy Light ID is supplied by callers.
    local holyLightSpellId = 12345
    local ActionConfiguration = require("ActionConfiguration")

    local action = ActionConfiguration.forSpell(holyLightSpellId, "player")

    assert(action.type == "spell", "expected a spell action")
    assert(action.spell == holyLightSpellId, "expected the supplied Holy Light spell ID")
    assert(action.unit == "player", "expected the player as the target")
end

local ok, failure = pcall(holy_light_button_targets_player)
if not ok then
    io.stderr:write("FAIL: A Holy Light button targets the player\n", tostring(failure), "\n")
    os.exit(1)
end
print("PASS: A Holy Light button targets the player")
