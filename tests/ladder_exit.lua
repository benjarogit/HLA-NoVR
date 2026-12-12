local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = file:read("*a")
file:close()
assert(loadstring(assert(source:match("(function ClimbLadder%(height, push_direction%).-\n    end)"))))()
local mt = {}
function Vector(x,y,z) return setmetatable({x=x,y=y,z=z},mt) end
mt.__mul = function(v,k) return Vector(v.x*k, v.y*k, v.z*k) end
mt.__index = {Normalized=function(v) return v end}
function SendToConsole() end
local actor = {
    GetOrigin=function() return Vector(0,0,20) end,
    GetForwardVector=function() return Vector(1,0,0) end,
    Attribute_GetIntValue=function(self) return self.busy or 0 end,
    Attribute_SetIntValue=function(self,k,v) assert(k=="disable_unstuck"); self.busy=v end,
    SetThink=function(self,fn) assert(self.busy==1); fn() end,
    SetVelocity=function(self,v) self.velocity=v end
}
Entities = {GetLocalPlayer=function() return actor end}
local function check(direction,x,y,z)
    actor.velocity=nil
    ClimbLadder(19,direction)
    local v=actor.velocity
    assert(actor.busy==0 and v.x==x and v.y==y and v.z==z, ("Unexpected velocity %g %g %g"):format(v.x,v.y,v.z))
end
check(nil,150,0,0)
check(Vector(0,0,-1),0,0,-150)
check(Vector(0,0,0.5),0,0,75)
check(Vector(-1,0,0),-150,0,0)
check(Vector(0,-1,0),0,-150,0)
check(Vector(0,0,0),0,0,0)
print("Six ladder exit cases passed")
