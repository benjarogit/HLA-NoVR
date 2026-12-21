local dir = arg[1] or "game/hlvr/scripts/vscripts"
dofile(dir .. "/bindings.lua")
local file = assert(io.open(dir .. "/novr.lua"))
local source = file:read("*a")
file:close()
assert(loadstring(assert(source:match("(function RebindKeysTo.-)function GoToMainMenu"))))()
local bindings = {}
local held = {}
function SendToConsole(cmd)
    local key, action = cmd:match('^bind (%S+) "(.+)"$')
    if cmd == "-attack" then held[PRIMARY_ATTACK] = nil end
    if cmd == "-attack2" then held[SECONDARY_ATTACK] = nil end
    if key then
        assert(not held[key], "attack still held at rebind: " .. key)
        bindings[key] = action
    end
end
function SendToServerConsole(cmd) assert(cmd=="unpause") end
function HUDHearts_StopUpdateLoop() end
function WristPockets_StopUpdateLoop() end
-- Exercise the actual death branch. The engine repeats it twice to unpause.
local branch = assert(source:match("if info.health == 0 then(.-)elseif player:Attribute_GetIntValue"))
local onDeath = assert(loadstring("local player = ... " .. branch))
local quick = assert(loadstring(assert(source:match('SendToConsole%("bind " %.%. QUICK_LOAD %.%. [^\n]+'))))
local reset = "vr_enable_fake_vr 0;vr_enable_fake_vr 0;load "
for _, deck in ipairs({true,false}) do
    STEAM_DECK = deck
    local pending = {}
    local player = {}
    function player:SetThink(callback, name, delay)
        assert(not pending[name])
        pending[name] = {run=callback, delay=delay}
    end
    local function checkBindings()
        assert(bindings[INTERACT] and bindings[MOVE_FORWARD])
        for key, action in pairs(bindings) do
            local slot = key == QUICK_LOAD and "quick" or "autosave"
            assert(action == reset .. slot, key .. " " .. action)
        end
        assert(bindings[QUICK_LOAD] == reset .. "quick")
        -- A repeat must restore the bindings even if another handler changed them.
        bindings = {[QUICK_LOAD]=bindings[QUICK_LOAD]}
    end
    bindings = {}
    quick()
    held = {[PRIMARY_ATTACK]=true, [SECONDARY_ATTACK]=true}
    onDeath(player)
    checkBindings()
    for i, delay in ipairs({0, 0.02}) do
        local task = assert(pending["UnpauseOnDeath" .. i])
        assert(task.delay == delay)
        task.run()
        checkBindings()
    end
end
print("Death load retries and quick load bindings passed")
