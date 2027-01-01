function gadget:GetInfo() return {name="ComEnder test",layer=100,enabled=true} end
if not gadgetHandler:IsSyncedCode() then return false end
local mode=Spring.GetModOptions().jwfixture
if mode~="comender" and mode~="panel" and mode~="tractor" then return false end
local hangar,id,target,dancer
local peak=0
local actions={"SPEED","ARMOR","STABILITY","AMMO","SENSORS","EJECTPOD","AMMOFAC","SHOTGUN","SUBMG","SNIPER","GRENADE","SLICER","STEALTH","RADAR","RAZOR","FLARE","TANGLE","AROCKET","GROCKET","EATER","LAZARUS"}
local function spawn(name,x,z,t) return Spring.CreateUnit(name,x,Spring.GetGroundHeight(x,z),z,1,t) end
local function upgrade(key)
    local e=Spring.UnitScript.GetScriptEnv(id)
    local before=Spring.GetUnitExperience(id)
    Spring.UnitScript.CallAsUnit(id,e.theActualUpgrade,key)
    Spring.Echo("COM_BUY",key,before-Spring.GetUnitExperience(id))
end
local slots,shots={},{}
function gadget:Initialize()
    Script.SetWatchWeapon(WeaponDefNames.jfiredancerproj.id,true)
    for i,w in ipairs(UnitDefNames.ccomender.weapons) do
        slots[w.weaponDef]=i
        Script.SetWatchWeapon(w.weaponDef,true)
    end
end
function gadget:ProjectileCreated(projectile,owner,weapon)
    if dancer and owner==dancer and weapon==WeaponDefNames.jfiredancerproj.id then
        Spring.Echo("COM_SALVO",Spring.GetGameFrame(),projectile)
    end
    if owner==id and slots[weapon] then
        local n=slots[weapon]
        shots[n]=(shots[n] or 0)+1
        if shots[n]==1 then Spring.Echo("COM_FIRED",n,WeaponDefs[weapon].name) end
    end
end
local function attack(name,distance)
    local x,y,z=Spring.GetUnitPosition(id)
    target=spawn(name,x+distance,z,1)
    if name=="conair" then
        -- Keep the aircraft above terrain and clear of ground dummies.
        Spring.MoveCtrl.Enable(target)
        Spring.MoveCtrl.SetPosition(target,x+distance,y+185,z+330)
    end
    Spring.SetUnitMaxHealth(target,100000)
    Spring.SetUnitHealth(target,100000)
    Spring.GiveOrderToUnit(target,CMD.FIRE_STATE,{0},{})
    Spring.GiveOrderToUnit(id,CMD.ATTACK,{target},{})
    Spring.Echo("COM_TARGET",name,id,target,x,y,z)
end
function gadget:GameFrame(f)
    if mode=="tractor" then
        if f==30 then
            id=spawn("ccomender",2600,1400,0)
            Spring.SetUnitExperience(id,4)
            Spring.GiveOrderToUnit(id,CMD.FIRE_STATE,{0},{})
        elseif f==75 then
            upgrade("SHOTGUN")
            attack("cit",72)
        elseif f==330 then
            local x,y,z=Spring.GetUnitPosition(id)
            Spring.GiveOrderToUnit(id,CMD.ATTACK,{x+280,y,z},{})
        elseif f==480 then
            dancer=spawn("jfiredancer",3000,3500,1)
            Spring.GiveOrderToUnit(dancer,CMD.FIRE_STATE,{0},{})
            local air=spawn("conair",3200,3500,0)
            Spring.MoveCtrl.Enable(air)
            Spring.MoveCtrl.SetPosition(air,3200,420,3500)
        elseif f==540 then
            Spring.GiveOrderToUnit(dancer,CMD.ONOFF,{1},{})
        elseif f==730 then
            Spring.Echo("COM_SACRIFICE",Spring.GetUnitIsDead(dancer)~=false)
        elseif f==340 or (f>75 and f%30==0) then
            local state=Spring.GetUnitRulesParam(id,"jw_tractor")
            -- A killed unit can retain its team and position during its death animation.
            local dead=Spring.GetUnitIsDead(target)~=false
            Spring.Echo("COM_TRACTOR",f,state or 0,dead and -1 or Spring.GetUnitTeam(target),Spring.GetUnitPosition(target))
        end
        return
    end
    if mode=="panel" then
        if f==30 then
            hangar=spawn("comendbonker",1650,2930,0)
        elseif f==2890 and id then
            -- Stress every cap after the clickable-panel capture.
            local entries=VFS.Include("gamedata/comender.lua").list
            Spring.SetUnitExperience(id,120)
            local bought=0
            for _,entry in ipairs(entries) do
                local key=entry.key
                local installed=Spring.GetUnitRulesParam(id,"jw_rank_"..key)
                for n=installed+1,entry.cap do
                    local xp=Spring.GetUnitExperience(id)
                    upgrade(key)
                    assert(Spring.GetUnitRulesParam(id,"jw_rank_"..key)==n)
                    assert(Spring.GetUnitExperience(id)==xp-1)
                    bought=bought+1
                end
                local xp=Spring.GetUnitExperience(id)
                upgrade(key)
                assert(Spring.GetUnitExperience(id)==xp and Spring.GetUnitRulesParam(id,"jw_rank_"..key)==entry.cap)
            end
            Spring.Echo("COM_CAPS",#entries,bought)
        elseif f>30 and not id and GG.ComEnders and GG.ComEnders[0] then
            id=GG.ComEnders[0]
            Spring.SetUnitPosition(id,1940,2930)
            Spring.SetUnitExperience(id,9)
            Spring.GiveOrderToUnit(id,CMD.STOP,{},{})
        end
        return
    end
    if f==10 then
        hangar=spawn("comendbonker",2200,1400,0)
        -- Isolate resupply from a random explosion destroying the test fixture.
        Spring.SetUnitMaxHealth(hangar,100000)
        Spring.SetUnitHealth(hangar,100000)
        Spring.Echo("COM_HANGAR",hangar)
    elseif f==30 or f==900 then
        Spring.GiveOrderToUnit(hangar,CMD.ONOFF,{f==900 and 0 or 1},{})
    elseif f==1800 then
        id=GG.ComEnders and GG.ComEnders[0]
        Spring.Echo("COM_SPAWN",id)
        Spring.Echo("COM_REACH",Spring.GetUnitRulesParam(id,"jw_reach"),Spring.GetUnitWeaponState(id,4,"range"))
        if not id then error("hangar failed to deploy") end
        Spring.SetUnitExperience(id,0.5)
        upgrade("SPEED")
        Spring.SetUnitPosition(id,2700,1400)
        Spring.SetUnitExperience(id,100)
        upgrade("INVALID")
        Spring.Echo("COM_RELOAD",Spring.GetUnitWeaponState(id,5,"reloadTime"))
        Spring.GiveOrderToUnit(id,CMD.STOP,{},{})
    elseif f>1800 and f<2020 and f%10==0 then
        upgrade(actions[(f-1800)/10])
    elseif f==2050 then
        upgrade("ARMOR"); upgrade("ARMOR"); upgrade("ARMOR"); upgrade("ARMOR")
        Spring.GiveOrderToUnit(id,CMD.MOVE_STATE,{0},{})
        Spring.SetUnitPosition(id,2700,1400)
    elseif f==2100 then
        Spring.Echo("COM_REACH",Spring.GetUnitRulesParam(id,"jw_reach"),Spring.GetUnitWeaponState(id,4,"range"))
        attack("css",200)
        Spring.Echo("COM_RELOAD",Spring.GetUnitWeaponState(id,5,"reloadTime"))
        local hp=Spring.GetUnitHealth(id)
        Spring.AddUnitDamage(id,100,0,target)
        Spring.Echo("COM_PLATE",hp-Spring.GetUnitHealth(id))
    elseif f==2530 then
        upgrade("GRENADE")
        attack("css",170)
    elseif f==2920 then
        upgrade("GRENADE")
        attack("css",75)
    elseif f==3340 then
        attack("conair",520)
        Spring.Echo("COM_AIR",Spring.GetUnitWeaponState(id,13,"range"))
    elseif f>3340 and f<3760 and f%30==0 then
        local kind,_,aim=Spring.GetUnitWeaponTarget(id,13)
        local tx,ty,tz=Spring.GetUnitPosition(target)
        Spring.Echo("COM_CONDITION",f,Spring.GetUnitIsStunned(id),Spring.GetUnitHealth(id))
        Spring.Echo("COM_TRACK",f,tx,ty,tz,Spring.GetUnitIsDead(target),Spring.IsUnitInLos(target,0),
            Spring.GetUnitWeaponTestTarget(id,13,target),Spring.GetUnitWeaponHaveFreeLineOfFire(id,13,target))
        Spring.Echo("COM_MIX",f,Spring.GetUnitRulesParam(id,"jw_stability"),Spring.GetUnitRulesParam(id,"Ammonition"),shots[13] or 0,kind,aim,target,Spring.GetUnitCurrentCommand(id))
    elseif f==3760 then
        local hp,max=Spring.GetUnitHealth(id)
        Spring.Echo("COM_HULL",hp,max,Spring.GetUnitSensorRadius(id,"los"),Spring.GetUnitSensorRadius(id,"radar"))
        Spring.Echo("COM_BEFORE",Spring.GetUnitPosition(id))
        Spring.SetUnitHealth(id,max*0.2)
        Spring.AddUnitDamage(id,10,0,target)
    elseif f==3870 then
        Spring.Echo("COM_ESCAPE",Spring.GetUnitPosition(id))
        Spring.GiveOrderToUnit(id,CMD.STOP,{},{})
        Spring.GiveOrderToUnit(id,CMD.FIRE_STATE,{0},{})
        Spring.Echo("COM_LOW",Spring.GetUnitRulesParam(id,"Ammonition"))
        Spring.SetUnitPosition(id,2200,1470)
    elseif f>3870 and f<3910 then
        -- A burst already in progress may consume a round after resupply.
        peak=math.max(peak,Spring.GetUnitRulesParam(id,"Ammonition"))
    elseif f==3910 then
        Spring.Echo("COM_REFILL",peak,Spring.GetUnitRulesParam(id,"jw_capacity"))
        Spring.DestroyUnit(id,false,false)
    elseif f==4030 then
        local nextID=GG.ComEnders[0]
        if nextID and nextID~=id then
            Spring.Echo("COM_RETURN",nextID,Spring.GetUnitRulesParam(nextID,"jw_rank_LAZARUS"),Spring.GetUnitRulesParam(nextID,"jw_rank_ARMOR"))
            Spring.DestroyUnit(nextID,false,false)
        end
    elseif f>2100 and f<3800 and f%300==0 then
        Spring.Echo("COM_STATUS",f,Spring.GetUnitRulesParam(id,"jw_scrap"),Spring.GetUnitRulesParam(id,"Ammonition"),Spring.GetUnitHealth(target))
    end
end
