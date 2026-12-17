-- Exercise activation and the temporary rebind used for death and menu transitions.
local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = file:read("*a")
file:close()
dofile("game/hlvr/scripts/vscripts/bindings.lua")
local activate = assert(loadstring(assert(source:match('SendToConsole%("mouse_invert_y [^\n]+(.-)\n    end, nil%)'))))
assert(loadstring(assert(source:match("(function RebindKeysTo.-)function PlayerDied"))))()
local sent
function SendToConsole(command)
    assert(not command:find("^unbind"))
    assert(not command:find("^bind%s%s"), command)
    sent[#sent+1] = command
end
local function run(key)
    CONSOLE, sent = key, {}
    activate()
    local count = #sent
    RebindKeysTo("probe")
    local found = false
    for _, cmd in ipairs(sent) do
        if cmd == "bind " .. MOVE_FORWARD .. " probe" then found = true end
    end
    assert(found)
    return count, table.concat(sent, "\n")
end
local count, baseline = run("")
assert(count == 0)
for _, key in ipairs({"C", "F10"}) do
    local n, commands = run(key)
    assert(n == 1)
    assert(commands:find("bind " .. key .. " +toggleconsole", 1, true))
    assert(commands:find("bind " .. key .. " probe", 1, true))
end
for _, key in ipairs({"   ", false}) do
    local n, commands = run(key)
    assert(n == 0 and commands == baseline)
end
print("Optional console key checks passed")
