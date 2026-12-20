local f = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/novr.lua"))
local source = f:read("*a")
f:close()
local prompts = assert(source:match("(local function tutorialHint.-)function ShowInteractTutorial"))
local actor = {
    Attribute_GetIntValue = function() return 0 end,
    Attribute_SetIntValue = function() end,
    SetThink = function(_, fn) assert(fn() == 10) end
}
Entities = {GetLocalPlayer = function() return actor end}
local function run(name, expectedFallback)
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
    if expectedFallback then
        assert(fallback == "ent_fire " .. expectedFallback .. " ShowMessage")
        assert(not text and not display)
        return
    end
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
run("Ladder", "text_ladder")
INTERACT = "mouse4"
QUICK_SAVE, QUICK_LOAD, MAIN_MENU = "f5", "F9", "m"
run("QuickSave", "text_quicksave_tutorial")
QUICK_LOAD = "f6"
assert(run("QuickSave") == "[F5] Save, [F6] Load, [M] Main Menu")
QUICK_SAVE, QUICK_LOAD, MAIN_MENU = "mouse4", "F9", "home"
assert(run("QuickSave") == "[MOUSE4] Save, [F9] Load, [HOME] Main Menu")
function GetMapName() return "a3_hotel_street" end
JUMP, CROUCH = "space", "ctrl"
run("CrouchJump", "text_crouchjump")
JUMP = "mouse4"
assert(run("CrouchJump") == "[MOUSE4] Jump, then [CTRL] Crouch in midair")
CROUCH = "c"
assert(run("CrouchJump") == "[MOUSE4] Jump, then [C] Crouch in midair")
JUMP = "SPACE"
assert(run("CrouchJump") == "[SPACE] Jump, then [C] Crouch in midair")
JUMP = nil
run("CrouchJump", "text_crouchjump")
JUMP = "SPACE"
failSpawn = true
run("CrouchJump", "text_crouchjump")
run("QuickSave", "text_quicksave_tutorial")
run("Ladder", "text_ladder")
print("Tutorial key checks passed")
