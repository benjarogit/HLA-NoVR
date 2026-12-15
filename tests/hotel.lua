-- Run the actual map helper with synthetic trace results and map entities.
local file = assert(io.open("game/hlvr/scripts/vscripts/novr.lua"))
local source = file:read("*a")
file:close()
local fn = assert(source:match("(local function interactWithHotelControlRoom.-\n    end)"))
local interact = assert(loadstring(fn .. "\nreturn interactWithHotelControlRoom"))()
local props, clips, target, events = {}, {}, nil, 0
local mt = {}
function Vector() return setmetatable({x=1,y=0,Normalized=Vector,Forward=Vector},mt) end
mt.__add, mt.__mul = Vector, Vector
function RotatePosition() return Vector() end
function VectorDistanceSq() return 0 end
function TraceLine(t) t.enthit = target end
function IsValidEntity(e) return e ~= nil end
function DoEntFireByInstanceHandle(e, action)
    assert(e == props.x_rapidfiregun1_pickup_relay and action == "Trigger")
    events = events + 1
end
Entities = {
    FindByName = function(_, _, key) return props[key] end,
    FindAllByClassnameWithin = function() return clips end
}
local player = { EyePosition=Vector, EyeAngles=Vector, GetAngles=Vector }
local function entity(name)
    local obj = {GetName=function() return "x_"..name end,GetCenter=Vector,
        GetClassname=function() return "prop_physics" end,
        GetMoveParent=function() return nil end, EnableMotion=function() end,
        ApplyAbsVelocityImpulse=function(self) self.moved=true end}
    props["x_"..name] = obj
    return obj
end
assert(not interact(player))
target=entity("other")
assert(not interact(player))
target=entity("controlroom_table")
assert(not interact(player))
entity("controlroom_table_blockbrush")
entity("rapidfire_crate_ammogone_trigger")
entity("rapidfiregun1_pickup_relay")
entity("rapidfiregun1")
assert(not interact(player))
props.x_rapidfiregun1=nil
clips={entity("controlroom_smg_clips")}
assert(not interact(player) and events==0)
clips={}
assert(interact(player) and events==1)
props.x_controlroom_table_blockbrush=nil
local crate=entity("controlroom_guncrate")
assert(interact(player) and target.moved and crate.moved and events==1)
print("Hotel control room checks passed")
