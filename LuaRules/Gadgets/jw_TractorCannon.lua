function gadget:GetInfo()
    return {
        name = "Tractor cannon",
        desc = "Pull light units into the beam and launch them at the next attack target",
        author = "Cubex (aka the 3rd crazy guy of Spring community)",
        date = "2013-04-19 18:33:52",
        license = "PAUATP v4 (Print And Use As Toilet Paper ver 4), but at least leave my author name ;)",
        layer = 0,
        enabled = true,
    }
end

if not gadgetHandler:IsSyncedCode() then return false end

local beam=WeaponDefNames.tractorbeam.id
local gaia=Spring.GetGaiaTeamID()
local mc=Spring.MoveCtrl
local pulled,carried,launched,reload={},{},{},{}
local function alive(id)
    return id and Spring.GetUnitIsDead(id)==false
end
local function status(gun,value)
    if alive(gun) then Spring.SetUnitRulesParam(gun,"jw_tractor",value,{allied=true}) end
end
local function release(gun,job)
    local id=job.id
    carried[gun],pulled[id]=nil,nil
    status(gun,0)
    if not alive(id) then return end
    mc.SetVelocity(id,0,0,0)
    mc.Disable(id)
    Spring.SetUnitNoSelect(id,false)
    if job.held then
        Spring.SetUnitNeutral(id,false)
        if not select(3,Spring.GetTeamInfo(job.team)) then Spring.TransferUnit(id,job.team,false) end
    end
end

function GG.NotifyBlockShot(gun)
    return carried[gun]~=nil or Spring.GetGameFrame()<(reload[gun] or 0)
end

function gadget:UnitPreDamaged_GetWantedWeaponDef() return {beam} end
function gadget:UnitPreDamaged(id,def,team,damage,paralyzer,weapon)
    if weapon==beam then return 0,0 end
end

-- Lock the directed beam when the weapon fires. A short-range visual projectile
-- can pass over small units. Splash hits must never grab bystanders.
function GG.TractorShot(gun)
    local cmd,_,tag,id,y=Spring.GetUnitCurrentCommand(gun)
    local rider=GG.PilotControl and GG.PilotControl[gun]
    if rider then cmd,tag,id,y=CMD.ATTACK,rider.trigger,rider.target,nil end
    if cmd~=CMD.ATTACK or y or not alive(id) or pulled[id] or launched[id] or GG.NotifyBlockShot(gun) then return end
    local team=Spring.GetUnitTeam(id)
    local def=UnitDefs[Spring.GetUnitDefID(id)]
    if Spring.AreTeamsAllied(team,Spring.GetUnitTeam(gun)) or Spring.GetUnitTransporter(id)
        or def.name=="ccomender" or def.name=="jvaryavatara" or not def.canMove or def.speed<=0
        or def.mass>1000 or def.xsize*def.zsize>36 then return end
    local distance=Spring.GetUnitSeparation(gun,id,true)
    if not distance or distance>WeaponDefs[beam].range+Spring.GetUnitRadius(id) then return end
    carried[gun]={id=id,team=team,tag=tag,start=Spring.GetGameFrame()}
    pulled[id]=gun
    mc.Enable(id)
    Spring.SetUnitNoSelect(id,true)
    status(gun,1)
end

local function launch(gun,job,frame,dx,dz)
    local norm=math.max(1,math.sqrt(dx*dx+dz*dz))
    local id=job.id
    local x,y,z=Spring.GetUnitPosition(id)
    local range=math.min(480,norm)
    local tx=math.max(1,math.min(Game.mapSizeX-1,x+dx*range/norm))
    local tz=math.max(1,math.min(Game.mapSizeZ-1,z+dz*range/norm))
    carried[gun],pulled[id]=nil,nil
    -- Ground pathing otherwise cancels launch velocity on the next tick.
    launched[id]={gun=gun,frame=frame,x=x,y=y,z=z,dx=tx-x,dz=tz-z,
        dy=Spring.GetGroundHeight(tx,tz)-y,duration=math.max(8,math.ceil(range/8))}
    reload[gun]=frame+150
    status(gun,0)
end

local function pull(gun,job,frame)
    local id=job.id
    if not alive(gun) or not alive(id) then release(gun,job); return end
    local cmd,_,tag,x,_,z=Spring.GetUnitCurrentCommand(gun)
    local rider=GG.PilotControl and GG.PilotControl[gun]
    if rider then
        tag=rider.trigger
        cmd=rider.fire and CMD.ATTACK or nil
        x,z=rider.x,rider.z
    end
    local ax,ay,az=Spring.GetUnitPosition(gun)
    ay=ay+math.max(35,Spring.GetUnitHeight(id)/2+5)
    if job.held then
        mc.SetPosition(id,ax,ay,az)
        if cmd==CMD.ATTACK and tag~=job.tag then
            if not z and x then x,_,z=Spring.GetUnitPosition(x) end
            if x and z then launch(gun,job,frame,x-ax,z-az) end
        end
        return
    end
    -- A one-shot cannon gets enough frames to pull all the way from range 90.
    if frame-job.start>90 or tag~=job.tag then release(gun,job); return end
    local px,py,pz=Spring.GetUnitPosition(id)
    local dx,dy,dz=ax-px,ay-py,az-pz
    local dist=math.sqrt(dx*dx+dy*dy+dz*dz)
    if dist<=3 then
        job.held=true
        mc.SetVelocity(id,0,0,0)
        Spring.TransferUnit(id,gaia,false)
        Spring.SetUnitNeutral(id,true)
        Spring.GiveOrderToUnit(id,CMD.STOP,{},{})
        if not rider then Spring.GiveOrderToUnit(gun,CMD.REMOVE,{job.tag},{}) end
        status(gun,2)
    else
        mc.SetPosition(id,px+3*dx/dist,py+3*dy/dist,pz+3*dz/dist)
    end
end

local function flight(id,job,frame)
    if not alive(id) then launched[id]=nil; return end
    local age=frame-job.frame
    local t=math.min(1,age/job.duration)
    local x,z=job.x+job.dx*t,job.z+job.dz*t
    local rise=0.5*math.abs(Game.gravity)*(job.duration/30)^2
    local y=job.y+job.dy*t+rise*t*(1-t)
    mc.SetPosition(id,x,y,z)
    if age<4 then return end
    local speed=math.sqrt(job.dx^2+job.dz^2+(job.dy+rise*(1-2*t))^2)/job.duration
    local impact=false
    local owner=alive(job.gun) and job.gun or nil
    for _,other in ipairs(Spring.GetUnitsInSphere(x,y,z,32)) do
        if other~=id and other~=job.gun and alive(other) then
            local damage=UnitDefs[Spring.GetUnitDefID(id)].mass*0.5+speed*0.75
            Spring.AddUnitDamage(other,damage,0,owner)
            impact=true
        end
    end
    if impact or t>=1 or y<=Spring.GetGroundHeight(x,z)+1 then
        launched[id]=nil
        mc.Disable(id)
        Spring.DestroyUnit(id,false,false,owner)
    end
end
function gadget:GameFrame(frame)
    for gun,job in pairs(carried) do pull(gun,job,frame) end
    for id,job in pairs(launched) do flight(id,job,frame) end
end
function gadget:UnitDestroyed(id)
    reload[id],launched[id]=nil,nil
    if carried[id] then release(id,carried[id]) end
    local gun=pulled[id]
    if gun then carried[gun],pulled[id]=nil,nil; status(gun,0) end
end
