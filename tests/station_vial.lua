-- Run the real station-vial branch without a game session.
local f = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/useextra.lua"))
local source = f:read("*a")
f:close()
local branch = assert(source:match('(%s+if class == "item_hlvr_health_station_vial" then%s+local entcharger.-)%s+elseif class == "item_hlvr_prop_battery"'))
local use = assert(loadstring(branch .. "\nend"))
class = "item_hlvr_health_station_vial"
thisEntity = { GetOrigin = function() return 7 end }
player = {}
local station, internals, action = {}, nil, nil
Entities = { FindByClassnameNearest = function(_, name, origin, distance)
    assert(origin == 7 and distance == 20)
    if name == "item_healthcharger_internals" then return internals end
    assert(name == "item_health_station_charger")
    return station
end }
function WristPockets_PickUpValuableItem(actor, vial)
    assert(not action and actor == player and vial == thisEntity)
    action = "store"
end
function DoEntFireByInstanceHandle(target, input, script)
    assert(not action and target and target == station and input == "RunScriptFile" and script == "useextra")
    action = "redirect"
end
local function check(sequence, expected)
    action = nil
    internals = sequence and { GetSequence = function() return sequence end }
    use()
    assert(action == expected, tostring(sequence) .. " expected " .. tostring(expected) .. ", got " .. tostring(action))
end
check(nil, "store")
check("empty", "store")
for _, seq in ipairs({"idle_deployed", "prepare_inject", "idle_retracted"}) do check(seq, "redirect") end
station = nil
check("idle_deployed", nil)
check("empty", "store")
print("Station vial routing passed")
