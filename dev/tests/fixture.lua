-- Installed only by tests/scenario.sh inside the isolated development game.
function gadget:GetInfo()
    return {name="Local fixture",layer=99,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end
local case=Spring.GetModOptions().jwfixture
if not case then return false end
local function unit(name)
    return Spring.GetTeamUnitsByDefs(1,UnitDefNames[name].id)[1]
end
local seen=false
local tree
local function morph(f)
    if f==30 then
        local x,y,z=Spring.GetTeamStartPosition(1)
        tree=Spring.CreateUnit("jtree1",x+300,y,z+300,0,1)
        Spring.CreateUnit("jdrilltree",x+600,y,z+600,0,1)
        GG.boolForceLandLordUpdate=true
    elseif f==650 then
        Spring.GiveOrderToUnit(tree,CMD.ONOFF,{1},{})
    elseif f==1800 then
        local hq=unit("beanstalk")
        local x,y,z=Spring.GetUnitPosition(hq)
        Spring.SetUnitHealth(hq,2250)
        local def=UnitDefNames.jbeanstalkunroot.id
        Spring.GiveOrderToUnit(hq,CMD.STOP,{},{})
        for i=1,20 do
            local px=x-80*i
            local py=Spring.GetGroundHeight(px,z-400)
            if Spring.TestBuildOrder(def,px,py,z-400,0)==2 then
                Spring.Echo("JW_ORDER",def,Spring.GiveOrderToUnit(hq,-def,{px,py,z-400,0},{}))
                break
            end
        end
        Spring.Echo("JW_TREE",Spring.ValidUnitID(tree))
    elseif f>1800 and f%30==0 then
        local id=unit("mbeanstalk")
        if f==1830 and unit("beanstalk") then Spring.Echo("JW_COMMAND",Spring.GetUnitCurrentCommand(unit("beanstalk"))) end
        if id and not seen then
            local hp,max=Spring.GetUnitHealth(id)
            Spring.Echo("JW_MOBILE",f,hp/max)
            seen=f
        end
        if id and seen and f==seen+600 then Spring.GiveOrderToUnit(id,CMD.ONOFF,{0},{}) end
        if id and seen and f==seen+690 then Spring.GiveOrderToUnit(id,CMD.ONOFF,{1},{}) end
        if id and seen and f==seen+1200 then
            Spring.Echo("JW_CANCELLED",f)
            Spring.GiveOrderToUnit(id,CMD.ONOFF,{0},{})
        end
        local root=unit("dbeanstalk")
        if root and f>seen+1750 then
            local hp,max=Spring.GetUnitHealth(root)
            Spring.Echo("JW_ROOTED",f,hp/max,#UnitDefs[Spring.GetUnitDefID(root)].buildOptions)
            Spring.KillTeam(0)
            return true
        end
    end
end
local done
function gadget:GameFrame(f)
    if not done and case=="morph" then done=morph(f) end
end
