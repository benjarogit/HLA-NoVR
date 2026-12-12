local function loadBlock(path,pattern)
    local f=assert(io.open((arg[1] or "game/hlvr/scripts/vscripts").."/"..path))
    local code=assert(f:read("*a"):match(pattern))
    f:close()
    return assert(loadstring(code))
end
local use=loadBlock("novr.lua",'elseif GetMapName%(%) == "a3_distillery" then(.-)elseif GetMapName%(%) == "a4_c17_tanker_yard" then')
local direct=loadBlock("useextra.lua",'(if name == "larry_ladder" then.-\n    end)')
name="larry_ladder"
local distance,z,pulled,events,climbs,ladder
function Vector(x,y,h) return {x=x,y=y,z=h} end
player={
    GetOrigin=function() return Vector(-24+distance,-151,z) end,
    Attribute_GetIntValue=function() return pulled end,
    Attribute_SetIntValue=function(_,key,n) assert(key=="pulled_larry_ladder");pulled=n end
}
Entities={
    FindAllInSphere=function(_,pos,r)
        if pos.x==-24 and distance<=r and z<=pos.z and z+72>=pos.z then return {player} end
        return {}
    end,
    FindByName=function(_,_,k) assert(k==name);return ladder end
}
vlua={find=function(t,p) return t[1]==p end}
function DoEntFireByInstanceHandle(t) assert(t);direct() end
function SendToConsole(cmd) assert(cmd:find("larry_ladder",1,true));events=events+1 end
function ClimbLadder(h) assert(h==560); climbs=climbs+1 end
distance,z,pulled,events,climbs,ladder=14,410,0,0,0,{}
use()
assert(pulled==1 and events==2 and climbs==0,"missed lower approach")
direct()
assert(events==2,"duplicate lowering")
use()
assert(climbs==1)
distance=60
use()
assert(climbs==1)
distance,pulled,z=0,0,560
direct()
assert(pulled==0 and events==2,"lowered from upper landing")
z,ladder=410,nil
use()
assert(pulled==0 and events==2 and climbs==1)
print("Distillery lower approach, climb, distance, top, duplicate and absent ladder passed")
