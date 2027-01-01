-- Run from JourneywarDev with lua5.2. Spring calls are stubbed only here.
table.getn=table.getn or function(t) return #t end
local root="games/Journeywar.sdd/"
local function env()
    local t={gadget={},GG={},Spring={},UnitDefNames={},Game={},VFS={Include=function() end},
        gadgetHandler={IsSyncedCode=function() return true end}}
    return setmetatable(t,{__index=_G})
end
local function run(path,e)
    assert(loadfile(path,"t",e))()
end
local function gadget(name,e)
    run(root.."LuaRules/Gadgets/"..name..".lua",e)
    return e.gadget
end
local function check(name,fn)
    fn()
    print("PASS  "..name)
end

check("events cancel, reschedule and nest without replaying the current frame",function()
    local e=env()
    local frame=0
    e.Spring.GetGameFrame=function() return frame end
    local g=gadget("jw_eventstream",e)
    local stream=e.GG.EventStream
    local trace={}
    local id=stream:CreateEvent(error,nil,9000)
    assert(stream:DeactivateEvent(id) and not stream:DeactivateEvent(id))
    local later
    stream:CreateEvent(function(id,f,p,start)
        assert(start==1)
        table.insert(trace,p)
        if p==1 then
            stream:DeactivateEvent(later)
            stream:CreateEvent(function() table.insert(trace,2) end,nil,f)
            return f,3
        end
        stream:DeactivateEvent(id)
        return f+1,4
    end,1,0)
    later=stream:CreateEvent(error,nil,1)
    local cancel=stream:CreateEvent(error,nil,5)
    e.GG.EventStreamDeactivate[cancel]=true
    for _,tick in ipairs({1,2,3,5,9000}) do frame=tick;g:GameFrame(tick) end
    assert(table.concat(trace,",")=="1,2,3")
    for k in pairs(stream) do assert(type(k)~="number") end
end)

local function terrain(file,w,h)
    local e=env()
    e.Game.mapSizeX,e.Game.mapSizeZ=w,h
    local s=e.Spring
    local writes,reads,center=0,0,nil
    e.UnitDefNames=setmetatable({},{__index=function(t,n) t[n]={id=#n};return t[n] end})
    s.GetGroundExtremes=function() return 0,200 end
    s.GetGroundHeight=function() reads=reads+1;return 100 end
    s.GetUnitPosition=function() return w/2,100,h/2 end
    s.GetUnitIsActive=function() return true end
    s.GetUnitIsStunned=function() return false end
    s.ValidUnitID=function() return true end
    s.GetUnitIsDead=function() return false end
    s.SetHeightMapFunc=function(f) f() end
    s.SetHeightMap=function(x,z,y)
        assert(x>=0 and x<=w and z>=0 and z<=h and y==y)
        if x==w/2 and z==h/2 then center=y end
        writes=writes+1
    end
    s.Echo=function() end
    run(file,e)
    return e,function() return reads,writes,center end
end
local land=root.."LuaRules/Gadgets/jw_LandLord.lua"
check("rectangular flood, submerged drill, drain, removal and forced update",function()
    local e,count=terrain(land,1024,512)
    local g=e.gadget
    g:UnitFinished(8,e.UnitDefNames.jdrilltree.id,0)
    e.GG.addWaterLevel=120
    for f=0,64 do g:GameFrame(f) end
    local _,writes,y=count()
    assert(y==-20 and writes==129*65)
    e.GG.subWaterLevel=120
    e.GG.boolForceLandLordUpdate=true
    for f=75,140 do g:GameFrame(f) end
    assert(select(3,count())==101)
    g:UnitDestroyed(8,e.UnitDefNames.jdrilltree.id)
    g:GameFrame(4200)
    assert(select(2,count())==2*writes)
end)

check("builder healing conserves HP and ignores unfinished units",function()
    local e=env()
    local hp={100,995,100,100}
    e.unitID=1;e.boolHealingActive=true
    local s=e.Spring
    e.UnitDefs={[1]={},[2]={},[3]={},[4]={isBuilder=true}}
    s.GetUnitHealth=function(id) return hp[id],1000,0,0,id==3 and 0.1 or 1 end
    s.GetUnitsInCylinder=function() return {1,2,3,4} end
    s.GetUnitPosition=function() return 1,1,1 end
    s.GetUnitDefID=function(id) return id end
    s.GetUnitTeam=function() return 0 end
    s.SetUnitHealth=function(id,h) hp[id]=h end
    s.SpawnCEG=function() end
    e.Sleep=coroutine.yield
    run(root.."scripts/lib_lifebuilder.lua",e)
    local co=coroutine.create(e.builderHealing)
    assert(coroutine.resume(co,"test"))
    assert(hp[1]==95 and hp[2]==1000 and hp[3]==100 and hp[4]==100)
    assert(coroutine.resume(co,"test"))
    assert(hp[1]==95)
end)

check("team and alliance elimination ignore Gaia, avoid a one-tick morph defeat and handle draws",function()
    for _,mode in ipairs({"teamzerounits","allyzerounits"}) do
        for _,draw in ipairs({true,false}) do
            local e=env()
            local units={[0]={1},[1]={2},[2]={3},[3]={4}}
            local dead,winners={}
            local s=e.Spring
            s.GetTeamList=function() return {0,1,2,3} end
            s.GetTeamInfo=function(t) return t,0,dead[t],false,"centrail",math.max(0,t-1) end
            s.GetModOptions=function() return {teamdeathmode=mode} end
            s.GetGaiaTeamID=function() return 3 end
            s.GetTeamUnits=function(t) return units[t] end
            s.GetUnitDefID=function(id) return id end
            e.UnitDefs={{name="cit"},{name="cit"},{name="cit"},{name="gwood"},{name="cbuildanimation"},{name="jscrapheap"},{name="gcscrapheap"}}
            s.KillTeam=function(t) assert(t~=3);dead[t]=true end
            s.GameOver=function(w) assert(not winners);winners=w end
            local g=gadget("game_end",e)
            g:Initialize()
            units[2]={};g:GameFrame(30);units[2]={3};g:GameFrame(60)
            assert(not dead[2] and not winners)
            units[0]={5,6,7};g:GameFrame(90);g:GameFrame(120)
            assert((dead[0] or false)==(mode=="teamzerounits"))
            units[2]={}
            if draw then units[1]={} end
            g:GameFrame(150);g:GameFrame(180);g:GameFrame(210)
            assert(draw and #winners==0 or not draw and winners[1]==0)
        end
    end
end)
check("a failed hatch retries before transferring orders and consuming the egg",function()
    local e=env()
    local s=e.Spring
    local attempts,orders,consumed=0,false,false
    e.unitID=17
    e.Sleep=coroutine.yield
    e.EmitSfx=function() end
    s.GetUnitPosition=function() return 55,3,12 end
    s.GetUnitTeam=function() return 1 end
    s.CreateUnit=function(name,x,y,z,facing,team)
        assert(name=="jtiglil" and x==55 and z==12 and team==1)
        attempts=attempts+1
        if attempts==2 then return 44 end
    end
    e.transferOrders=function(from,to) assert(from==17 and to==44);orders=true end
    s.DestroyUnit=function(id) assert(orders and id==17);consumed=true end
    run(root.."scripts/lib_hatch.lua",e)
    local co=coroutine.create(e.hatch)
    assert(coroutine.resume(co,"jtiglil",9))
    assert(attempts==1 and not consumed and not orders)
    assert(coroutine.resume(co))
    assert(attempts==2 and consumed and coroutine.status(co)=="dead")
end)

for _,path in ipairs({"tests/terrain-original.lua",land}) do
    collectgarbage("collect")
    local e,count=terrain(path,6144,6144)
    local start=os.clock()
    for f=0,9000 do e.gadget:GameFrame(f) end
    local reads,writes=count()
    print(string.format("Idle terrain  %s  reads=%d writes=%d Lua CPU=%.5fs",path,reads,writes,os.clock()-start))
    if path==land then assert(writes==0 and reads==0) end
end
check("Tiger Lily charges only while concealed, loses interrupted charges and cools down after a burst",function()
    local e=env()
    run(root.."scripts/lib_tiger_ambush.lua",e)
    local a=e.newTigerAmbush()
    assert(a:update(0,true)==0 and a:update(450,true)==50)
    assert(a:update(899,false)==0)
    a:strike(900)
    assert(not a:ready(926) and a:ready(927))
    a:update(930,true)
    a:interrupt(1831)
    assert(a:update(1832,false)==0 and a:update(1980,true)==0)
    assert(a:update(1981,true)==0 and a:update(2881,true)==100)
    assert(a:update(2882,false)==-1)
    a:strike(2882)
    assert(not a:ready(2890) and a:ready(2891))
    assert(a:update(3152,false)==0)
    a:strike(3152)
    assert(not a:ready(3178) and a:ready(3179))
end)

check("ComEnder bonus excludes allies, Gaia, builders, unfinished units and structures",function()
    local e=env()
    local spec=dofile(root.."gamedata/comender.lua")
    e.VFS.Include=function() return spec end
    e.UnitDefNames={ccomender={id=1},jabyss={id=2}}
    e.UnitDefs={
        [3]={canMove=true,speed=40,weapons={1}},
        [4]={canMove=false,speed=0,weapons={1}},
        [5]={canMove=true,speed=20,weapons={1},isBuilder=true},
        [6]={canMove=true,speed=20,weapons={}}
    }
    local xp=0
    e.Spring={
        GetModOptions=function() return {} end,
        GetGaiaTeamID=function() return 2 end,
        GetUnitIsDead=function(id) return id==43 end,
        GetUnitIsBeingBuilt=function(id) return id==13 end,
        AreTeamsAllied=function(a,b) return a==b end,
        GetUnitExperience=function() return xp end,
        SetUnitExperience=function(id,value) assert(id==42); xp=value end
    }
    local g=gadget("jw_ComEnd",e)
    for _,def in ipairs({4,5,6}) do g:UnitDestroyed(12,def,1,42,1,0) end
    for _,team in ipairs({0,2}) do g:UnitDestroyed(12,3,team,42,1,0) end
    g:UnitDestroyed(13,3,1,42,1,0)
    g:UnitDestroyed(12,3,1,43,1,0)
    g:UnitDestroyed(12,3,1,42,3,0)
    assert(xp==0)
    for i=1,spec.killsPerRank do g:UnitDestroyed(20+i,3,1,42,1,0) end
    assert(math.abs(xp-1)<0.00001)
    assert(#spec.list==21 and #spec.slots==14)
end)

check("piloting rejects foreign, spectator and stale control and releases the weapons",function()
    local e=env()
    local frame,fire,cleared=30,1,0
    local function noop() end
    local function no() return false end
    e.CMD={STOP=0,FIRE_STATE=45}
    e.Game={mapSizeX=512,mapSizeZ=1024}
    e.VFS.Include=function(name) return dofile(root..name) end
    e.UnitDefNames.ccomender={id=4,speed=75}
    e.GG.ComEnders={[0]=42}
    e.Spring={
        GetGameFrame=function() return frame end,
        GetPlayerInfo=function(id) return "pilot",id~=4,id==2,id==1 and 1 or 0,0 end,
        GetUnitIsDead=no,GetUnitTransporter=no,GetUnitIsCloaked=no,
        GetUnitTeam=function() return 0 end,GetUnitDefID=function() return 4 end,
        GetUnitMoveTypeData=function() return {} end,
        GetUnitStates=function() return {firestate=fire} end,
        SetUnitTarget=noop,ClearUnitGoal=noop,SetUnitRulesParam=noop,SetUnitCloak=noop,
        SetUnitSensorRadius=noop,GetUnitRulesParam=function() return 0 end,
        MoveCtrl={SetGroundMoveTypeData=noop,IsEnabled=no},
        GiveOrderToUnit=function(id,cmd,args) if cmd==45 then fire=args[1] end end,
        UnitWeaponHoldFire=function() cleared=cleared+1 end,
        ValidUnitID=function(id) return id==93 end,IsUnitInLos=no
    }
    local g=gadget("jw_pilot",e)
    local function input(id,key) g:RecvLuaMsg("JWP|42|"..key,id) end
    for _,id in ipairs({1,2,4}) do input(id,"enter|") end
    assert(not e.GG.PilotControl[42] and fire==1)
    input(0,"enter|")
    input(3,"enter|")
    input(3,"exit|")
    local pilot=e.GG.PilotControl[42]
    assert(pilot.player==0 and fire==0 and cleared==14)
    input(0,"input|2,1,1,700,25,93,1,80,0")
    assert(pilot.drive==1 and pilot.x==511 and not pilot.target and pilot.mask==80)
    frame=70
    input(0,"input|invalid")
    input(3,"input|1,1,1,700,25,93,1,80,0")
    assert(pilot.frame==30)
    g:GameFrame(76)
    assert(not e.GG.PilotControl[42] and fire==1 and cleared==28)
    input(0,"enter|")
    g:UnitTaken(42)
    assert(not e.GG.PilotControl[42] and fire==1)
end)
