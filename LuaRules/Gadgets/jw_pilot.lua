-- Direct input for Journeywar. Weapon economy and recovery stay in the suit script.
function gadget:GetInfo()
    return {name="ComEnder pilot",desc="Player-owned suit controls",layer=18,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end

local spec=VFS.Include("gamedata/comender.lua")
local hull=UnitDefNames.ccomender
local control,players={},{}
GG.PilotControl=control
local setMove=Spring.MoveCtrl.SetGroundMoveTypeData
local function owned(player,id)
    local _,online,specView,team,ally=Spring.GetPlayerInfo(player)
    if online and not specView and team and GG.ComEnders and GG.ComEnders[team]==id
        and Spring.GetUnitTeam(id)==team and Spring.GetUnitIsDead(id)==false
        and Spring.GetUnitDefID(id)==hull.id then return ally end
end
local function publish(id,key,value)
    Spring.SetUnitRulesParam(id,"jw_"..key,value,{allied=true})
end
local function call(id,key,...)
    local env=Spring.UnitScript.GetScriptEnv(id)
    if env and env[key] then return Spring.UnitScript.CallAsUnit(id,env[key],...) end
end
local function sensors(id,mode)
    local radius=150+250*Spring.GetUnitRulesParam(id,"jw_rank_RADAR")
    Spring.SetUnitSensorRadius(id,"radar",mode==1 and radius or 0)
    Spring.SetUnitCloak(id,mode==2)
    publish(id,"sensor_mode",mode)
end
local function speed(id)
    return hull.speed*(1+0.25*Spring.GetUnitRulesParam(id,"jw_rank_SPEED")-0.05*Spring.GetUnitRulesParam(id,"jw_rank_ARMOR"))
end
local function resetDrive(id,p)
    if not Spring.MoveCtrl.IsEnabled(id) then
        p.velocity,p.moving=nil,false
        setMove(id,"maxSpeed",speed(id))
        setMove(id,"maxReverseSpeed",p.orig.maxReverseSpeed or 0)
        setMove(id,"maxReverseDist",p.orig.maxReverseDist or 0)
        setMove(id,"minReverseAngle",p.orig.minReverseAngle or 0)
    end
end
local function ceaseFire(id)
    Spring.SetUnitTarget(id,nil)
    -- Recoil keeps an independent target for each mount after Stop.
    for n=1,#spec.slots do Spring.UnitWeaponHoldFire(id,n) end
end
local function release(id,dead)
    local p=control[id]
    if not p then return end
    control[id],players[p.player]=nil,nil
    if dead or Spring.GetUnitIsDead(id)~=false then return end
    ceaseFire(id)
    Spring.ClearUnitGoal(id)
    resetDrive(id,p)
    sensors(id,1)
    if p.cloaked then Spring.SetUnitCloak(id,true) end
    Spring.GiveOrderToUnit(id,CMD.FIRE_STATE,{p.fireState},{})
    publish(id,"pilot",-1)
end
local function enter(player,id,ally)
    if control[id] or Spring.GetUnitTransporter(id) or Spring.MoveCtrl.IsEnabled(id) then return end
    if players[player] then release(players[player]) end
    local states=Spring.GetUnitStates(id)
    local p={player=player,ally=ally,frame=Spring.GetGameFrame(),drive=0,turn=0,pace=0,
        slots={},mask=0,trigger=0,fire=false,mode=1,cloaked=Spring.GetUnitIsCloaked(id),
        orig=Spring.GetUnitMoveTypeData(id),fireState=states.firestate or 2}
    players[player],control[id]=id,p
    Spring.GiveOrderToUnit(id,CMD.STOP,{},{})
    Spring.GiveOrderToUnit(id,CMD.FIRE_STATE,{0},{})
    ceaseFire(id)
    publish(id,"pilot",player)
    sensors(id,1)
end
local function visible(p,target)
    return target and target>0 and Spring.ValidUnitID(target) and Spring.GetUnitIsDead(target)==false
        and Spring.IsUnitInLos(target,p.ally) and not Spring.AreTeamsAllied(Spring.GetUnitTeam(target),Spring.GetUnitTeam(players[p.player]))
end
local function clamp(v,limit) return math.max(0,math.min(limit,v)) end
function gadget:RecvLuaMsg(msg,player)
    if #msg>122 or msg:sub(1,4)~="JWP|" then return end
    local unit,op,data=msg:match("^JWP|(%d+)|(%a+)|(.*)$")
    local id=tonumber(unit)
    if not id then return end
    local ally=owned(player,id)
    if not ally then return end
    if op=="enter" then enter(player,id,ally); return end
    local p=control[id]
    if not p or p.player~=player then return end
    if op=="exit" then release(id); return end
    if op=="radar" then
        p.mode=(p.mode+1)%3
        sensors(id,p.mode)
        return
    end
    if op~="input" then return end
    local drive,turn,pace,x,z,target,fire,mask,jump=data:match("^([012]),([012]),([012]),(%d+),(%d+),(%d+),([01]),(%d+),([012])$")
    if not drive then return end
    local f=Spring.GetGameFrame()
    p.frame=f
    p.drive,p.turn,p.pace=drive-1,turn-1,pace-1
    p.x,p.z=clamp(tonumber(x),Game.mapSizeX-1),clamp(tonumber(z),Game.mapSizeZ-1)
    p.target=visible(p,tonumber(target)) and tonumber(target) or nil
    if fire=="1" and not p.fire then p.trigger=p.trigger+1 end
    p.fire=fire=="1"
    p.mask=math.min(16383,tonumber(mask))
    local jet=jump=="2"
    local wasJet=p.jets
    p.jets=jet
    if jump=="1" or (jet and not wasJet) then
        if not Spring.GetUnitIsStunned(id) and not Spring.MoveCtrl.IsEnabled(id) then
            resetDrive(id,p)
            call(id,"pilotJump",p.x,p.z,jet)
        end
    end
end

local function drive(id,p,f)
    if Spring.MoveCtrl.IsEnabled(id) then p.velocity=nil; return end
    local v=speed(id)*(p.pace<0 and 0.5 or p.pace>0 and p.drive>0 and 1.25 or 1)
    if p.velocity~=v or p.reverse~=(p.drive<0) then
        p.velocity,p.reverse=v,p.drive<0
        setMove(id,"maxSpeed",v)
        setMove(id,"maxReverseSpeed",v*0.8)
        setMove(id,"maxReverseDist",p.reverse and 1000 or 0)
        setMove(id,"minReverseAngle",p.reverse and 90 or 0)
    end
    if p.drive==0 then
        if p.moving then Spring.ClearUnitGoal(id); p.moving=false end
        if p.turn~=0 then
            local angle=Spring.GetUnitHeading(id)*math.pi/32768-p.turn*0.047
            Spring.SetUnitDirection(id,math.sin(angle),0,math.cos(angle))
        end
        return
    end
    -- Pathfinding makes small course corrections. Feeding them back into the
    -- next order turns a straight drive into an ever tightening circle.
    if not p.moving then p.yaw=Spring.GetUnitHeading(id)*math.pi/32768 end
    p.yaw=p.yaw-p.turn*0.032
    if not p.moving or f%5==0 then
        local x,_,z=Spring.GetUnitPosition(id)
        local tx=clamp(x+p.drive*math.sin(p.yaw)*300,Game.mapSizeX-1)
        local tz=clamp(z+p.drive*math.cos(p.yaw)*300,Game.mapSizeZ-1)
        Spring.SetUnitMoveGoal(id,tx,Spring.GetGroundHeight(tx,tz),tz,5)
        p.moving=true
    end
end

local function aim(id,p)
    if not p.x then return end
    if p.target and not visible(p,p.target) then p.target=nil end
    local x,y,z=Spring.GetUnitPosition(id)
    local tx,ty,tz=p.x,Spring.GetGroundHeight(p.x,p.z),p.z
    if p.target then tx,ty,tz=Spring.GetUnitPosition(p.target) end
    local dx,dz=tx-x,tz-z
    local dist=math.sqrt(dx*dx+dz*dz)
    call(id,"pilotAim",math.atan2(dx,dz)-Spring.GetUnitHeading(id)*math.pi/32768)
    if not p.fire then
        if p.shooting then ceaseFire(id); p.shooting=false end
        return
    end
    p.shooting=true
    local ranks=GG.SuitRanks[id]
    if not ranks then return end
    local air=p.target and UnitDefs[Spring.GetUnitDefID(p.target)].canFly
    for n,entry in ipairs(spec.slots) do
        local rank=ranks[entry.key]
        local enabled=math.floor(p.mask/2^(n-1))%2==1 and rank>0 and (n>3 or rank==n)
        if n==13 and not air then enabled=false end
        if air and n~=5 and n~=6 and n~=7 and n~=8 and n~=13 then enabled=false end
        local wasActive=p.slots[n]
        p.slots[n]=enabled
        if enabled then
            local range=WeaponDefs[hull.weapons[n].weaponDef].range
            if p.target and dist<=range then
                Spring.SetUnitTarget(id,p.target,false,true,n)
            elseif dist>10 and not air and n~=8 then
                local scale=math.min(1,range*0.95/dist)
                local gx,gz=x+dx*scale,z+dz*scale
                Spring.SetUnitTarget(id,gx,Spring.GetGroundHeight(gx,gz),gz,false,true,n)
            else
                p.slots[n]=false
            end
        end
        if wasActive and not p.slots[n] then Spring.UnitWeaponHoldFire(id,n) end
    end
end
function gadget:GameFrame(f)
    for id,p in pairs(control) do
        if f-p.frame>45 or not owned(p.player,id) or Spring.GetUnitTransporter(id) then
            release(id)
        elseif not Spring.GetUnitIsStunned(id) then
            drive(id,p,f)
            if f%2==0 then aim(id,p) end
        end
    end
end
function gadget:UnitDestroyed(id) release(id,true) end
function gadget:UnitTaken(id) release(id) end
function gadget:PlayerRemoved(player) if players[player] then release(players[player]) end end
function gadget:Shutdown() for id in pairs(control) do release(id) end end
