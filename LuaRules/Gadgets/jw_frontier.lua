function gadget:GetInfo()
    return {name="Frontier", desc="Skirmish AI", layer=80, enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end
local bots = {}
local pilot=tonumber(Spring.GetModOptions().jwpilot)==1
local record=tonumber(Spring.GetModOptions().jwframes)
function gadget:Initialize()
    for _, team in ipairs(Spring.GetTeamList()) do
        if Spring.GetTeamLuaAI(team)=="Frontier" then
            local bio = select(5,Spring.GetTeamInfo(team))=="journeyman"
            bots[team]={bio=bio, pilot=pilot and not bio, factory=bio and "jmovingfac1" or "cfclvl1"}
        end
    end
end

local function findSite(base,def)
    local x,_,z = Spring.GetUnitPosition(base)
    local dir = x<Game.mapSizeX/2 and 1 or -1
    for radius=176,560,64 do
        for i=0,7 do
            local angle=i*math.pi/4
            local px,pz=x+dir*radius*math.cos(angle),z+radius*math.sin(angle)
            local py=Spring.GetGroundHeight(px,pz)
            local face=dir>0 and 1 or 3
            if Spring.TestBuildOrder(def,px,py,pz,face)==2 then return {px,py,pz,face} end
        end
    end
end

local function enemyStart(team)
    for _,other in ipairs(Spring.GetTeamList()) do
        if other~=Spring.GetGaiaTeamID() and not Spring.AreTeamsAllied(team,other) and not select(3,Spring.GetTeamInfo(other)) then
            local x,y,z=Spring.GetTeamStartPosition(other)
            return {x,y,z}
        end
    end
end

-- Optional pilot opening. No extra resources, units or XP. The AI sends the
-- same orders as a player and buys ranks through the same unit transaction.
local priorities={"SNIPER","LAZARUS","ARMOR","STABILITY","SUBMG","ARMOR","GROCKET","SENSORS","SPEED","GRENADE","EJECTPOD"}
local function drivePilot(team,b,f,target,hangar,suit)
    if hangar and not Spring.GetUnitIsBeingBuilt(hangar) then
        local stage=Spring.GetUnitRulesParam(hangar,"jw_hangar")
        if stage==0 or stage==2 then Spring.GiveOrderToUnit(hangar,CMD.ONOFF,{stage==0 and 1 or 0},{}) end
        if record and b.stage~=stage then Spring.Echo("JW_HANGAR",f,team,stage) end
        b.stage=stage
    end
    if not suit or Spring.GetUnitIsDead(suit) then return end
    local xp=Spring.GetUnitExperience(suit)
    local hp,max=Spring.GetUnitHealth(suit)
    local ammo=Spring.GetUnitRulesParam(suit,"Ammonition") or 0
    if record and (f%300==0 or suit~=b.suit) then
        Spring.Echo("JW_PILOT",f,team,suit,xp,hp,max,ammo,Spring.GetUnitPosition(suit))
    end
    b.suit=suit
    local nextRank=(b.purchases or 0)+1
    local key=priorities[nextRank]
    if xp>=1 and key then
        local env=Spring.UnitScript.GetScriptEnv(suit)
        Spring.UnitScript.CallAsUnit(suit,env.theActualUpgrade,key)
        if Spring.GetUnitExperience(suit)<xp then
            b.purchases=nextRank
            if record then Spring.Echo("JW_UPGRADE",f,team,key,xp) end
        end
    end
    -- Fight on this builder can turn into an endless repair job at home.
    -- Advance to the front with weapons free, then cover the infantry.
    local cmd=Spring.GetUnitCurrentCommand(suit)
    if ammo<5 and hangar then
        if not b.resupply or not cmd then
            local x,y,z=Spring.GetUnitPosition(hangar)
            Spring.GiveOrderToUnit(suit,CMD.MOVE,{x,y,z},{})
            b.resupply=true
        end
    elseif not cmd or b.resupply then
        b.resupply=false
        local x,_,z=Spring.GetTeamStartPosition(team)
        local distance=math.sqrt((target[1]-x)^2+(target[3]-z)^2)
        local fraction=math.max(0.5,1-1050/math.max(1,distance))
        local tx,tz=x+(target[1]-x)*fraction,z+(target[3]-z)*fraction
        local sx,_,sz=Spring.GetUnitPosition(suit)
        if (tx-sx)^2+(tz-sz)^2>180^2 then
            Spring.GiveOrderToUnit(suit,CMD.MOVE,{tx,Spring.GetGroundHeight(tx,tz),tz},{})
        elseif (b.purchases or 0)>0 then
            Spring.GiveOrderToUnit(suit,CMD.FIGHT,target,{})
        end
    end
end

local troops = {cit=true,jtiglil=true,jskinfantry=true,css=true}
local function think(team,b,f)
    local target=enemyStart(team)
    if not target then return end
    local hq,site,plant,power,hangar,suit
    local generator=b.bio and "jtree1" or "cscumslum"
    local helpers,units,ready={},{},{}
    local log=record and (f%900==0 or f==30)
    for _,id in ipairs(Spring.GetTeamUnits(team)) do
        local name=UnitDefs[Spring.GetUnitDefID(id)].name
        local build=select(5,Spring.GetUnitHealth(id))
        if log then units[#units+1]=name..(build<1 and ":"..math.floor(build*100) or "") end
        if name=="citadell" or name=="beanstalk" or name=="dbeanstalk" then hq=id end
        if name==b.factory then site=id end
        if name==generator then power=id end
        if name=="comendbonker" then hangar=id end
        if name=="ccomender" then suit=id end
        if name=="contrain" or name=="jconcaterpillar" then helpers[#helpers+1]=id end
        if build==1 then
            if name=="cfclvl1" or name=="jtrafactory" then plant=id end
            if troops[name] and not Spring.GetUnitCurrentCommand(id) then
                ready[#ready+1]=id
            end
        end
    end
    -- A lone trooper cannot survive a Phoenix strike. Muster a squad
    -- outside the yard, then send the group down the same approach.
    if #ready>=4 or (f%1800==0 and #ready>0) or not hq then
        for _,id in ipairs(ready) do Spring.GiveOrderToUnit(id,CMD.FIGHT,target,{}) end
    elseif #ready>0 then
        local x,_,z=Spring.GetUnitPosition(hq)
        local dx,dz=target[1]-x,target[3]-z
        local scale=360/math.max(1,math.sqrt(dx*dx+dz*dz))
        local px,pz=x+dx*scale,z+dz*scale
        for _,id in ipairs(ready) do
            local ix,_,iz=Spring.GetUnitPosition(id)
            if (ix-px)^2+(iz-pz)^2>130^2 then
                Spring.GiveOrderToUnit(id,CMD.MOVE,{px,Spring.GetGroundHeight(px,pz),pz},{})
            end
        end
    end
    if b.pilot then drivePilot(team,b,f,target,hangar,suit) end
    local plan
    if b.pilot and not hangar and not suit then plan="comendbonker"
    elseif not site then plan=b.factory
    elseif not power then plan=generator end
    if hq and plan and not Spring.GetUnitCurrentCommand(hq) then
        local def=UnitDefNames[plan].id
        local params=findSite(hq,def)
        if params then Spring.GiveOrderToUnit(hq,-def,params,{}) end
    end
    local job = power and Spring.GetUnitIsBeingBuilt(power) and power or site
    if b.pilot and hangar and Spring.GetUnitIsBeingBuilt(hangar) then job=hangar end
    local clear=b.bio and plant and power and not Spring.GetUnitIsBeingBuilt(power)
    if clear then job=hq end
    if job and b.site~=job then
        for _,id in ipairs(helpers) do Spring.GiveOrderToUnit(id,CMD.GUARD,{job},{}) end
        b.site=job
    end
    if plant and Spring.GetFactoryCommandCount(plant)==0 then
        local name=b.bio and (b.ranged and "jskineggnogg" or "jtigeggnogg") or (b.ranged and "cit" or "css")
        Spring.GiveOrderToUnit(plant,-UnitDefNames[name].id,{},{})
        b.ranged=not b.ranged
    end
    if log then
        Spring.Echo("JW_FRAME",f,team,math.floor(Spring.GetTeamResources(team,"metal")),math.floor(Spring.GetTeamResources(team,"energy")),table.concat(units,","))
    end
end

function gadget:GameFrame(f)
    if f%30~=0 then return end
    for team,b in pairs(bots) do think(team,b,f) end
end
