local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = file:read("*a")
file:close()
local block = assert(source:match('(%-%- The introductory sliding door.-)player:Attribute_SetIntValue%("used_gravity_gloves"'))
local use = assert(loadstring('local player = ...\n' .. block .. '\nreturn "fallback"'))
local map, target, latch, calls, used, cycle
local player = {}
function player:GetHealth() return 100 end
function player:EyePosition() return 0 end
function player:EyeAngles() return {Forward=function() return 1 end} end
function GetMapName() return map end
function TraceLine(t)
    assert(t.endpos == 60 and t.ignore == player and t.mask == -1)
    t.hit, t.enthit = target ~= nil, {GetName=function() return target end}
end
Entities = {FindByName=function(_,_,id)
    assert(id=="5628_2901_barricade_door_hook")
    return latch
end}
function DoEntFireByInstanceHandle(ent, action, arg, delay, activator, caller)
    assert(ent==latch and action=="RunScriptFile" and arg=="useextra" and activator==player and caller==player)
    calls=calls+1
end
local function reset()
    map,target,calls,used,cycle="a3_distillery","5628_2901_barricade_door",0,0,1
    latch={GetCycle=function() return cycle end, Attribute_GetIntValue=function() return used end}
end
for _,change in ipairs({
    function() map="a3_c17_processing_plant" end, function() target="barricade_door" end,
    function() target=nil end, function() latch=nil end, function() used=1 end, function() cycle=0.25 end
}) do
    reset()
    change()
    assert(use(player)=="fallback" and calls==0)
end
reset()
use(player)
target="5628_2901_door_frame_mesh_handle"
use(player)
assert(calls==2)
print("Distillery latch checks passed")
