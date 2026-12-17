-- Run the actual post-activation axis commands for each saved preference.
local f = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = f:read("*a")
f:close()
local handlers = {}
Convars = {RegisterCommand = function(_, name, callback) handlers[name] = callback end}
for block in source:gmatch('Convars:RegisterCommand%("mouse_invert_[xy]".-end, "", 0%)') do
    assert(loadstring(block))()
end
local commands = {}
for line in source:gmatch('[^\n]+') do
    if line:match('^%s*SendToConsole%("mouse_invert_[xy] ') then
        commands[#commands+1] = line
    end
end
local activate = assert(loadstring(table.concat(commands,"\n")))
local bound = {}
function SendToConsole(cmd)
    local axis, action = cmd:match("^bind (MOUSE_[XY]) (%S+)$")
    if axis then bound[axis] = action; return end
    local name, flag = cmd:match("^(mouse_invert_[xy]) (%S+)$")
    assert(handlers[name], cmd)(name,flag)
end
for _, x in ipairs({false,true,false}) do
    for _, y in ipairs({true,false}) do
        INVERT_MOUSE_X, INVERT_MOUSE_Y = x,y
        bound = {}
        activate()
        assert(bound.MOUSE_X == (x and "!iv_yaw" or "iv_yaw"), "missing or wrong horizontal binding")
        assert(bound.MOUSE_Y == (y and "!iv_pitch" or "iv_pitch"))
    end
end
print("Horizontal and vertical activation checks passed")
