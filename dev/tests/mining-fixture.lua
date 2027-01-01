function gadget:GetInfo() return {name="Mine test",layer=101,enabled=true} end
if not gadgetHandler:IsSyncedCode() or Spring.GetModOptions().jwfixture~="mining" then return false end
local tree,rig
local function unit(key) return Spring.GetTeamUnitsByDefs(0,UnitDefNames[key].id)[1] end
local function spawn(name,x,z,t) return Spring.CreateUnit(name,x,Spring.GetGroundHeight(x,z),z,0,t) end
local function show(stage)
    local fixed=unit("mdiggmex")
    local moving=unit("cmdigg")
    local id=fixed or moving
    local hp,max=Spring.GetUnitHealth(id or -1)
    Spring.Echo("MINE",stage,fixed or 0,moving or 0,Spring.GetUnitIsActive(tree),Spring.GetGroundHeight(2200,1400),Spring.GetGroundHeight(3800,1400),hp and hp/max or -1,id and Spring.GetUnitExperience(id) or -1)
end
function gadget:GameFrame(f)
    if f==30 then
        tree=spawn("jdrilltree",3800,1400,1)
        rig=spawn("cmdigg",2200,1400,0)
        Spring.SetUnitExperience(rig,1)
        Spring.SetUnitHealth(rig,select(2,Spring.GetUnitHealth(rig))*0.5)
    elseif f==75 then
        show("start")
        Spring.GiveOrderToUnit(rig,CMD.ONOFF,{1},{})
    elseif f==180 or f==450 or f==720 then GG.boolForceLandLordUpdate=true
    elseif f==300 then
        show("active")
        Spring.GiveOrderToUnit(tree,CMD.ONOFF,{0},{})
        local mine=unit("mdiggmex")
        if mine then Spring.GiveOrderToUnit(mine,CMD.ONOFF,{0},{}) end
    elseif f==600 then
        show("paused")
        Spring.GiveOrderToUnit(tree,CMD.ONOFF,{1},{})
    elseif f==900 then show("resumed")
    elseif f==3900 then show("mature") end
end
