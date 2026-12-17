-- Execute the actual ammo and grenade handlers without an engine.
local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/useextra.lua"))
local source = file:read("*a")
file:close()
local start = assert(source:find('elseif class == "item_hlvr_clip_energygun"', 1, true))
local stop = assert(source:find('elseif class == "item_healthvial"', start, true))
local pickup = assert(loadstring("if false then\n" .. source:sub(start, stop-1) .. "end"))
local count = 0
for _, kind in ipairs({"clip_energygun", "clip_generic_pistol", "clip_energygun_multiple",
    "clip_generic_pistol_multiple", "clip_shotgun_multiple", "clip_shotgun_single",
    "clip_rapidfire", "grenade_xen", "grenade_frag"}) do
    local grenade = kind:find("grenade") ~= nil
    for _, present in ipairs({true, false}) do
        local function check(free, armed, tutorial, used)
            local events, removed, shown, stored = 0, 0, 0, 0
            local commands = {}
            local function stash() stored = stored + 1 end
            local model = {RemoveEffects = function(_, flag)
                assert(flag == 32)
                shown = shown + 1
            end}
            setfenv(pickup, {
                class = "item_hlvr_" .. kind, name = tutorial and "pistol_clip_1" or "ordinary",
                Entities = {
                    FindByName = function() end,
                    FindByClassname = function(_, _, key)
                        assert(key == "viewmodel")
                        if present then return model end
                    end,
                },
                player = {
                    Attribute_GetIntValue = function() return 2 end,
                    Attribute_SetIntValue = function() end, EyePosition = function() end,
                    SetThink = function(_, _, id) assert(id == "ShowShootTutorial") end,
                },
                thisEntity = {
                    Kill = function() removed = removed + 1 end,
                    Attribute_GetIntValue = function() return used and 1 or 0 end,
                    GetSequence = function() return armed and "armed" or "vr_grenade_unarmed_idle" end,
                },
                WristPockets_PlayerHasFreePocketSlot = function() return free end,
                WristPockets_PickUpXenGrenade = stash, WristPockets_PickUpGrenade = stash,
                FireGameEvent = function(id) assert(id == "item_pickup"); events = events + 1 end,
                SendToConsole = function(cmd) commands[cmd] = true end,
                StartSoundEventFromPosition = function() end,
            })
            pickup()
            local expected = (used or armed or not free) and 0 or 1
            assert(events == expected and removed == expected)
            assert(shown == (present and expected or 0))
            assert(stored == (grenade and expected or 0))
            if tutorial then
                assert(commands["give weapon_pistol"] and commands["ent_fire_output ammo_insert_listener OnEventFired"])
                assert(not commands["hlvr_addresources 10 0 0 0"])
            end
            count = count + 1
        end
        check(true)
        if grenade then check(false) end
        if kind == "grenade_frag" then check(true, true) end
        if kind == "clip_energygun" then check(true, false, true) end
        if kind == "clip_energygun_multiple" then check(true, false, false, true) end
    end
end
print(count .. " viewmodel pickup cases passed")
