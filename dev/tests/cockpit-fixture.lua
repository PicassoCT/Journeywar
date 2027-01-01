function gadget:GetInfo() return {name="Local direct control check",layer=99,enabled=true} end
if not gadgetHandler:IsSyncedCode() or Spring.GetModOptions().jwfixture~="cockpit" then return false end
local id,target
function gadget:Initialize()
    for _,w in ipairs(UnitDefNames.ccomender.weapons) do Script.SetWatchWeapon(w.weaponDef,true) end
end
function gadget:ProjectileCreated(pro,owner,weapon)
    if owner==id then Spring.Echo("DRIVE_SHOT",Spring.GetGameFrame(),WeaponDefs[weapon].name) end
end
function gadget:GameFrame(f)
    if f==30 then
        id=Spring.CreateUnit("ccomender",2420,Spring.GetGroundHeight(2420,2900),2900,0,0)
        Spring.SetUnitExperience(id,3)
        local env=Spring.UnitScript.GetScriptEnv(id)
        Spring.UnitScript.CallAsUnit(id,env.theActualUpgrade,"EJECTPOD")
        Spring.UnitScript.CallAsUnit(id,env.theActualUpgrade,"SNIPER")
        Spring.GiveOrderToUnit(id,CMD.FIRE_STATE,{1},{})
    elseif f==2150 then
        local x,_,z=Spring.GetUnitPosition(id)
        target=Spring.CreateUnit("comendbonker",x+200,Spring.GetGroundHeight(x+200,z),z,0,1)
        Spring.SetGameRulesParam("test_target",target)
    elseif f==2490 then Spring.DestroyUnit(target,false,true)
    elseif f>30 and f%30==0 then
        local p=GG.PilotControl[id]
        local x,y,z=Spring.GetUnitPosition(id)
        if f==480 or f==1800 or f==1980 then
            local data=Spring.GetUnitMoveTypeData(id)
            Spring.Echo("DRIVE_SPEED",f,data.maxSpeed,data.maxReverseSpeed,data.maxReverseDist,data.minReverseAngle,Spring.GetUnitStates(id).firestate)
        end
        if p and p.target then Spring.Echo("DRIVE_TARGET",f,p.target,target) end
        Spring.Echo("DRIVE",f,Spring.GetUnitRulesParam(id,"jw_pilot") or -1,math.floor(x),math.floor(y),math.floor(z),Spring.GetUnitHeading(id),p and p.drive or 0,p and p.turn or 0,p and p.fire and 1 or 0,p and p.mask or 0,Spring.GetUnitRulesParam(id,"jw_jump_ready") or 0,Spring.GetUnitRulesParam(id,"jw_sensor_mode") or 0)
    end
end
