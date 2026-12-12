-- Simulate a near trace that disagrees with the engine picker.
local use = assert(loadfile(arg[1] or "game/hlvr/scripts/vscripts/check_useextra_distance.lua"))
local function entity(name, class)
    return {
        GetName = function() return name end,
        GetClassname = function() return class end
    }
end
local actor = {EyePosition=function() return 0 end, GetAngles=function() return 0 end,
    SetThink=function(_, callback) callback() end}
local door = entity("2_203_elev_anim_door", "prop_animinteractable")
local button = entity("2_203_inside_elevator_button", "func_physical_button")
local pose = entity("2_203_elev_button_elevator_handpose", "prop_handpose")
local target, distance, calls, available
Entities = {
    GetLocalPlayer=function() return actor end,
    FindByName=function(_,_,name)
        assert(name == button:GetName())
        return available
    end
}
vlua = {find=string.find}
function Vector(x) return x end
function RotatePosition(_,_,x) return x end
function TraceLine(trace) trace.hit=true; trace.enthit=target; trace.pos=distance end
function VectorDistance(a,b) return math.abs(a-b) end
function cvar_getf(key) assert(key=="player_use_radius"); return 40 end
function IsValidEntity(e) return e~=nil end
function DoEntFireByInstanceHandle(obj, action, script)
    assert(action=="RunScriptFile")
    calls[#calls+1] = obj:GetName() .. "/" .. script
end
local function check(picked, hit, range, expected)
    thisEntity, target, distance, calls = picked, hit, range, {}
    use()
    assert(table.concat(calls,",")==expected, "got "..table.concat(calls,",").." expected "..expected)
end
available=button
check(door,button,25,button:GetName().."/useextra")
check(door,pose,25,button:GetName().."/useextra")
check(door,door,25,door:GetName().."/useextra")
check(button,button,25,button:GetName().."/useextra")
check(door,pose,50,"")
check(door,button,50,"")
check(door,button,40,button:GetName().."/useextra")
check(door,entity("unrelated", "prop_handpose"),25,"")
available=nil
check(door,pose,25,"")
check(door,nil,25,"")
print("Hotel elevator picker and trace checks passed")
