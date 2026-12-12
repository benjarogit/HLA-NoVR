local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = file:read("*a")
file:close()
local block = assert(source:match('(%-%- The chain%-link gate above the mine room.-)player:Attribute_SetIntValue%("used_gravity_gloves"'))
local use = assert(loadstring('local player = ...\n' .. block .. '\nreturn "fallback"'))
local map, yaw, health, hit, offset, valid, pending, used
local gate, player = {}, {}
function GetMapName() return map end
function IsValidEntity(p) return p == player and valid end
function player:GetHealth() return health end
function player:EyePosition() return 0 end
function player:EyeAngles() return {Forward=function() return 1 end} end
function TraceLine(t)
    assert(t.endpos == 72 and t.ignore == player and t.mask == -1)
    t.hit, t.enthit = hit, hit and gate or nil
end
function gate:GetClassname() return "prop_door_rotating_physics" end
function gate:GetModelName() return "models/props/chainlink_fence/chainlink_fence_gate_001_64_door.vmdl" end
function gate:GetAngles() return {y=yaw} end
function Vector(x,y,z) assert(x==-1364 and y==-3938 and z==280) return 0 end
function gate:GetOrigin()
    return setmetatable({}, {__sub=function() return {Length=function() return offset end} end})
end
function gate:SetThink(fn, name, delay)
    assert(name=="NoVRMineRoomGate" and delay>0)
    pending=fn
end
function DoEntFireByInstanceHandle(target, action, arg, delay, activator, caller)
    assert(target==gate and action=="Use" and activator==player and caller==player)
    used=used+1
end
local function reset()
    map, yaw, health, hit, offset, valid, pending, used = "a3_c17_processing_plant",180,100,true,0,true,nil,0
end
for _,change in ipairs({
    function() map="a3_distillery" end, function() yaw=-90 end,
    function() health=0 end, function() hit=false end, function() offset=32 end
}) do
    reset()
    change()
    assert(use(player)=="fallback" and not pending)
end
for _,change in ipairs({function() yaw=178 end, function() valid=false end, function() health=0 end}) do
    reset()
    use(player)
    change()
    pending()
    assert(used==0)
end
reset()
use(player)
pending()
assert(used==1)
print("Processing Plant gate checks passed")
