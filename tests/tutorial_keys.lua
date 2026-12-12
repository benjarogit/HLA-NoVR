local f = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = f:read("*a")
f:close()
local prompts = source:match("(local function tutorialHint.-)function ShowInteractTutorial") or ""
local actor = {
    Attribute_GetIntValue = function() return 0 end,
    Attribute_SetIntValue = function() end,
    SetThink = function(_, fn) assert(fn() == 10) end
}
Entities = {GetLocalPlayer = function() return actor end}
local function run(name)
    local cb = assert(source:match("(function Show" .. name .. "Tutorial%(%).-\n    end)"))
    local text, sound, fallback, display, cleanup
    function SpawnEntityFromTableSynchronous(class, props)
        if class == "env_message" then return {} end
        assert(class == "game_text" and props.channel == 5)
        if not failSpawn then return {} end
    end
    function DoEntFireByInstanceHandle(target, input, value)
        assert(target)
        if input == "SetText" then text = value end
        if input == "Display" then display = true end
        if input == "Kill" then cleanup = true end
    end
    function SendToConsole(cmd)
        if cmd:find("Instructor.StartLesson", 1, true) then sound = true end
        if cmd:find("ShowMessage",1,true) then fallback = cmd end
    end
    assert(loadstring(prompts .. cb .. "\nShow" .. name .. "Tutorial()"))()
    assert(sound)
    if failSpawn or INTERACT == "e" then assert(fallback == "ent_fire text_ladder ShowMessage"); return end
    assert(text and display and cleanup and not fallback, name .. " still uses a fixed hint")
    return text
end
INTERACT, SPRINT, CROUCH = "mouse4", "alt", "c"
assert(run("Ladder"):find("[MOUSE4]",1,true))
assert(run("Interact"):find("[MOUSE4]",1,true))
assert(run("PickUp"):find("[MOUSE4]",1,true))
assert(run("Sprint"):find("[ALT]",1,true))
assert(run("Crouch"):find("[C]",1,true))
COVER_MOUTH = "mouse5"
assert(run("GravityGloves"):find("[MOUSE4]",1,true))
assert(run("BreakBoards"):find("[MOUSE4]",1,true))
assert(run("HoldInteract"):find("[MOUSE4]",1,true))
assert(run("CoverMouth"):find("[MOUSE5]",1,true))
INTERACT = "e"
run("Ladder")
INTERACT = "mouse4"
failSpawn = true
run("Ladder")
print("Tutorial key checks passed")
