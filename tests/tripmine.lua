-- Exercise the registered multitool callback, including competing targets.
local f = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = f:read("*a")
f:close()
local action = assert(source:match('(Convars:RegisterCommand%("usemultitool".-\n    end, "", 0%))'))
local use, model, target, effects, events
local actor, view = {}, {}
Convars, Entities = {}, {}
function Convars:RegisterCommand(name, cb) use = cb end
function Entities:GetLocalPlayer() return actor end
function Entities:FindByClassname(_, class) assert(class == "viewmodel"); return view end
function Entities:FindByClassnameNearest(_, class) return nil end
function actor:EyePosition() return 0 end
function actor:GetAngles() return 0 end
function view:GetModelName() return model end
function Vector() return 0 end
function RotatePosition(_,_,pos) return pos end
function SendToConsole() end
function TraceLine(trace)
    trace.hit = target ~= nil
    trace.enthit, trace.pos = target, 0
end
function IsValidEntity(e) return e ~= nil end
function GetMapName() return "a3_hotel_street" end
function UnlockTripmineAchievement() events=events+1 end
function DoEntFireByInstanceHandle(entity, input)
    assert(entity == target and input == "DeactivateMine")
    effects=effects+1
end
local function entity(class)
    return {
        GetClassname=function() return class end,
        Attribute_GetIntValue=function(self,k,d) return self[k] or d end,
        Attribute_SetIntValue=function(self,k,v) self[k]=v end,
    }
end
assert(loadstring(action))()
effects,events=0,0
model = "models/weapons/v_multitool.vmdl"
use()
target=entity("prop_dynamic")
use()
target=entity("item_hlvr_weapon_tripmine")
model="models/weapons/v_pistol.vmdl"
use()
assert(effects==0 and events==0)
model = "models/weapons/v_multitool.vmdl"
use()
assert(effects==1, "direct hit did not request deactivation")
use()
assert(effects==1 and events<=1)
target=entity("item_hlvr_weapon_tripmine")
use()
assert(effects==2)
print("Multitool direct hit checks passed")
local door = assert(source:match("(function ExplodeFirstDoorMine%(%).-\n    end)"))
assert(loadstring(door))()
local explosions = 0
function Entities:FindByClassnameNearest(class)
    if class == "item_hlvr_weapon_tripmine" then return target end
end
local function onOutput(_,name)
    assert(name == "OnExplode")
    explosions = explosions+1
end
target.FireOutput = onOutput
ExplodeFirstDoorMine()
assert(explosions == 0)
target=entity("item_hlvr_weapon_tripmine")
target.FireOutput = onOutput
ExplodeFirstDoorMine()
assert(explosions == 1)
function GetMapName() return "a3_c17_processing_plant" end
use()
assert(effects == 2 and target.novr_disarmed == nil)
target = nil
ExplodeFirstDoorMine()
assert(explosions == 1)
print("Door callback and other-map checks passed")

-- Only the marked mines should lose their beams when restoring a saved map.
local street = assert(source:match('elseif GetMapName%(%) == "a3_hotel_street" then(.-)elseif GetMapName%(%) == "a3_c17_processing_plant"'))
local restore = assert(street:match("(if loading_save_file then.-\n                        end)"))
local run = assert(loadstring("local loading_save_file = ...\n" .. restore))
local mines = {}
for i=1,4 do
    local m = entity("item_hlvr_weapon_tripmine")
    m.index = i
    if i == 2 or i == 3 then m.novr_disarmed = 1 end
    function m:Kill()
        assert(self.novr_disarmed == 1 and not self.removed)
        self.removed = true
    end
    mines[i] = m
end
function Entities:FindByClassname(previous, class)
    assert(class == "item_hlvr_weapon_tripmine")
    assert(not previous or not previous.removed)
    return mines[previous and previous.index + 1 or 1]
end
run(false)
for _, m in ipairs(mines) do assert(not m.removed) end
run(true)
assert(not mines[1].removed and mines[2].removed and mines[3].removed and not mines[4].removed)
mines = {}
run(true)
print("Restore filters passed")
