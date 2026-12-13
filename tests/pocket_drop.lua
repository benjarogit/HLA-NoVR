-- Invoke the actual X command with two occupied slots and a simulated trace.
local callbacks, slots, surface, spawned, failSpawn, kept = {}, {}
function DoIncludeScript() end
package.loaded.storage, package.loaded.bindings = true, true
Convars = {RegisterCommand=function(_,name,fn) callbacks[name]=fn end}
function GetMapName() return "a2_train_yard" end
function IsValidEntity(e) return e~=nil end
function StartSoundEventFromPosition() end
function DoEntFireByInstanceHandle() end
function SendToConsole() end
local pos = {x=0,y=0,z=0}
function pos:Normalized() return self end
local function vec() return pos end
setmetatable(pos,{__add=vec,__sub=vec,__mul=vec})
Vector,RotatePosition=vec,vec
local actor = {EyeAngles=vec,EyePosition=vec,
    Attribute_GetIntValue=function(_,key) return slots[key] end,
    Attribute_SetIntValue=function(_,key,val) slots[key]=val end}
Entities={GetLocalPlayer=function() return actor end, FindByName=function() return nil end}
Storage={LoadString=function() return kept and "missing" or "" end,
    LoadBoolean=function() return kept end,SaveString=function() end,SaveBoolean=function() end}
function TraceLine(t)
    t.pos=pos
    t.hit=surface~=nil
    if surface then t.enthit={GetModelName=function() return surface end} end
end
function SpawnEntityFromTableSynchronous(class)
    if failSpawn then return nil end
    spawned=class
    return {Attribute_SetIntValue=function() end}
end
dofile(arg[1] or "game/hlvr/scripts/vscripts/wristpockets.lua")
local battery="models/props_combine/combine_battery/combine_battery_post.vmdl"
local charger="models/props_combine/health_charger/combine_health_charger_guage.vmdl"
local function check(a,b,target,left,right,expected)
    slots.pocketslots_slot1,slots.pocketslots_slot2=a,b
    spawned,surface=nil,target
    callbacks.wristpockets_dropitem()
    assert(spawned==expected and slots.pocketslots_slot1==left and slots.pocketslots_slot2==right,
        string.format("slots %d/%d, expected %s, got %s",a,b,tostring(expected),tostring(spawned)))
end
check(3,5,battery,0,5,"item_hlvr_prop_battery")
check(5,3,battery,5,0,"item_hlvr_prop_battery")
check(3,5,charger,3,0,"item_hlvr_health_station_vial")
check(5,3,charger,0,3,"item_hlvr_health_station_vial")
check(3,3,battery,3,0,"item_hlvr_prop_battery")
check(3,5,nil,3,0,"item_hlvr_health_station_vial")
check(3,5,"wall",3,5,nil)
failSpawn=true
check(3,5,battery,3,5,nil)
check(1,0,nil,1,0,nil)
kept=true
check(4,0,nil,4,0,nil)
print("Pocket drop checks passed")
