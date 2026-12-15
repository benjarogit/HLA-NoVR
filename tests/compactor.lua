-- Simulate only the animation branch and its map-specific relay.
local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/useextra.lua"))
local source = file:read("*a"):gsub("\r\n","\n")
file:close()
local animation = assert(source:match('(elseif %(name == "barricade_door_hook".-\nend)\n\nif vlua.find%(model, "doorhandle"%)'))
local relay = assert(source:match('(if name == "tc_door_control" then.-\n    end)'))
local use = assert(loadstring('if false then return\n' .. animation ..
    '\nif map == "a3_distillery" then\n' .. relay .. '\nend'))
map, name = "a3_distillery", "tc_door_control"
vlua = {find=string.find}
local now, calls, completion = 0, 0, 0
local function control(used)
    return {
        used=used,
        Attribute_GetIntValue=function(self,k,d) return self[k] or d end,
        Attribute_SetIntValue=function(self,k,v) self[k]=v end,
        GetCycle=function() return 1 end,
        SetThink=function(self,fn) self.tick=fn end,
        GetContext=function(self,k) if self[k] and now < self[k] then return 1 end end,
        SetContextNum=function(self,k,v,d) assert(v==1 and d>0); self[k]=now+d end,
        FireOutput=function(_,event) assert(event=="OnCompletionA_Backward"); completion=completion+1 end
    }
end
function DoEntFireByInstanceHandle(_,action) assert(action=="SetCompletionValue") end
function SendToConsole(cmd)
    assert(cmd=="ent_fire relay_close_compactor_doors Trigger")
    calls=calls+1
end
thisEntity=control(0)
use()
use()
assert(calls==1,"repeated input during movement")
for i=1,110 do if not thisEntity.tick() then break end end
assert(completion==1)
now=10
use()
assert(calls==2,"control is permanently locked after first attempt")
thisEntity=control(1)
use()
assert(calls==3,"old save retains the used flag")
now=20
use()
assert(calls==4,"interrupted animation prevents retry")
name="5628_2901_barricade_door_hook"
thisEntity=control(1)
use()
assert(not thisEntity.tick and calls==4,"unrelated latch changed")
print("Compactor retry checks passed")
