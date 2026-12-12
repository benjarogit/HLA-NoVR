local dir = arg[1] or "game/hlvr/scripts/vscripts"
dofile(dir .. "/bindings.lua")
local file = assert(io.open(dir .. "/novr.lua"))
local source = file:read("*a")
file:close()
assert(loadstring(assert(source:match("(function RebindKeysTo.-)function GoToMainMenu"))))()
local bindings = {}
function SendToConsole(cmd)
    local key, action = cmd:match('^bind (%S+) "(.+)"$')
    if key then bindings[key] = action end
end
function SendToServerConsole(cmd) assert(cmd=="unpause") end
function HUDHearts_StopUpdateLoop() end
function WristPockets_StopUpdateLoop() end
for _, deck in ipairs({true,false}) do
    STEAM_DECK = deck
    bindings = {}
    PlayerDied()
    assert(bindings[INTERACT] and bindings[MOVE_FORWARD] and not bindings[QUICK_LOAD])
    for key, action in pairs(bindings) do
        assert(action == 'vr_enable_fake_vr 0;vr_enable_fake_vr 0;load autosave', key .. " " ..action)
    end
end
print("Death load bindings passed")
