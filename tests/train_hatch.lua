-- Run the real picker script and the existing hatch's one-shot handler.
local dir = arg[1] or "game/hlvr/scripts/vscripts"
local pick = assert(loadfile(dir .. "/check_useextra_distance.lua"))
local file = assert(io.open(dir .. "/useextra.lua"))
local handler = assert(loadstring('local name = thisEntity:GetName()\n' ..
    assert(file:read("*a"):match('(if name == "traincar_01_hatch".-\nend)'))))
file:close()
local function entity(id, kind)
    return {GetName=function() return id end, GetClassname=function() return kind end,
        Attribute_GetIntValue=function(self, k, default) return self[k] or default end,
        Attribute_SetIntValue=function(self, k, v) self[k]=v end}
end
local hatch = entity("traincar_01_hatch", "prop_dynamic")
local port = entity("traincar_01_hackplug", "info_hlvr_holo_hacking_plug")
local world = entity("", "worldent")
local portCenter = 31
function port:GetCenter() return portCenter end
local wall = entity("other", "prop_static")
local map, hit, distance, available, sent, successes
local player = {EyePosition=function() return 0 end, GetAngles=function() return 0 end,
    SetThink=function(_, callback) callback() end}
Entities={GetLocalPlayer=function() return player end,
    FindByName=function(_,_,id) assert(id==hatch:GetName()) return available end}
vlua={find=string.find}
function GetMapName() return map end
function Vector(x) return x end
function RotatePosition(_,_,x) return x end
function TraceLine(trace) trace.hit=true; trace.enthit=hit; trace.pos=distance end
function VectorDistance(a,b) return math.abs(a-b) end
function cvar_getf(key) assert(key=="player_use_radius") return 40 end
function IsValidEntity(e) return e~=nil end
function SendToConsole(cmd)
    assert(cmd=="ent_fire_output traincar_01_hackplug OnHackSuccess")
    successes=successes+1
end
function DoEntFireByInstanceHandle(obj, action, script)
    assert(action=="RunScriptFile" and script=="useextra")
    assert(not sent, "duplicate use")
    sent=obj
    local previous=thisEntity
    thisEntity=obj
    handler()
    thisEntity=previous
end
local function run(picker, target, expected, radius)
    thisEntity, hit, sent, distance = picker, target, nil, radius or 30
    pick()
    assert(sent==expected, "unexpected recipient for " .. picker:GetName() .. " / " .. target:GetName())
end
map,available,successes="a2_train_yard",hatch,0
run(port,world,hatch,30.6)
assert(successes==1)
run(port,world,nil,20)
portCenter=41
run(port,world,nil,39)
portCenter=31
hatch.used,successes=0,0
run(port,world,nil,24)
run(port,port,hatch,40)
assert(successes==1)
run(port,port,nil)
assert(successes==1)
hatch.used=0
run(port,hatch,hatch)
assert(successes==2)
hatch.used=0
run(hatch,port,hatch)
assert(successes==3)
hatch.used=0
run(port,port,nil,41)
run(port,wall,nil)
available=nil
run(port,port,nil)
run(hatch,hatch,hatch)
assert(successes==4)
map="a3_distillery"
available=hatch
run(port,port,port)
run(wall,wall,wall)
assert(successes==4)
print("Train hatch routing and one-shot checks passed")
