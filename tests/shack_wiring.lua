local file = assert(io.open(arg[1] or "game/hlvr/scripts/vscripts/multitool.lua"))
local source = file:read("*a")
file:close()
local block = assert(source:match('(%-%- The first shack circuit.-\nend)\n\nif class == "info_hlvr_toner_port"'))
local run = assert(loadstring(block .. '\nreturn "normal"'))
local pending,draws,complete,disabled,redraw,used
function DebugDrawClear() draws=0 end
function DrawTonerJunction() draws=draws+1 end
function DrawTonerPath() draws=draws+1 end
function QAngle() return {} end
player={StopThink=function(_,k) assert(k=="TonerComplete") pending=false end,
        Attribute_GetIntValue=function() return complete end}
thisEntity={Attribute_GetIntValue=function(_,key) return ({used=used,disabled=disabled,redraw_toner=redraw})[key] end}
Entities={FindByName=function() return {GetAngles=function() return {} end,Attribute_GetIntValue=function() return 0 end} end}
local function reset()
    pending,draws,complete,disabled,redraw,used=true,0,0,0,0,1
    map,name,class="a3_c17_processing_plant","shack_path_1_port_1","info_hlvr_toner_port"
    toner_start_junction="shack_path_1_junction_1"
    toner_junctions={[toner_start_junction]={}}
    toner_paths={shack_path_1={}}
end
for _,change in ipairs({
    function() map="a3_distillery" end,function() name="shack_path_6_port_1" end,
    function() complete=1 end,function() disabled=1 end,function() toner_start_junction="shack_path_6_junction_1" end
}) do
    reset()
    change()
    assert(run()=="normal" and pending and draws==0)
end
reset()
assert(run()==nil and not pending and draws==2)
reset()
class,name="info_hlvr_toner_junction",toner_start_junction
assert(run()=="normal" and not pending and draws==0)
reset()
redraw=1
assert(run()=="normal" and not pending and draws==0)
print("Shack wiring checks passed")
