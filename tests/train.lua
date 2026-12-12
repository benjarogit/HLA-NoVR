local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = file:read("*a")
file:close()
local block = assert(source:match('elseif GetMapName%(%) == "a2_train_yard" then(.-)if not loading_save_file then'))
local run = assert(loadstring('local ent\n' .. block))
local expected = {
    train_arrival_trigger = {"OnTrigger","EnableTrainLeverReleaseDialogue"},
    relay_train_will_crash = {"OnTrigger","DisableTrainLever"},
    mission_fail_relay = {"OnTrigger","FailMission"},
    trainwreck_endfade_relay = {"OnTrigger","TeleportAfterTrainCrash"},
    eli_rescue_3 = {"OnCompletion","ReachForEli"}
}
for mask=0,31 do
    local pending = {}
    local bit = 1
    for name,pair in pairs(expected) do
        if math.floor(mask/bit)%2 == 1 then pending[name]=pair end
        bit = bit*2
    end
    Entities = {FindByName=function(_,_,name)
        if not pending[name] then return nil end
        return {RedirectOutput=function(self,output,fn,owner)
            assert(self == owner)
            assert(output == pending[name][1] and fn == pending[name][2])
            pending[name]=nil
        end}
    end}
    run()
    assert(next(pending)==nil)
end
print("Train Yard checks passed for all 32 entity combinations")
