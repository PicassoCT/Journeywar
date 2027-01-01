-- Run with lua5.2 dev/tests/salvage.lua from the game directory.
local function noop() end
local function environment(t)
    return setmetatable(t,{__index=_G})
end
local function run(path,e)
    assert(loadfile("scripts/"..path..".lua","t",e))()
end
local e=environment{VFS={Include=noop},Spring={
    ValidUnitID=function(id) return id<10 end,
    GetUnitIsDead=function(id) if id~=9 then return id==3 end end,
    GetUnitNearestEnemy=function(id) if id==1 then return 2 end end,
    GetUnitDefID=function(id) return id end,
    GetUnitTeam=function(id) assert(id==2); return 5 end,
    GetTeamUnits=function(team) assert(team==5); return {2,3,7,5} end,
    GetUnitSeparation=function(id,other) return other end,
    GetUnitTransporter=function(id) if id==3 then return 2 end end,
}}
run("lib_UnitScript",e)
assert(e.validator(1)==1 and not e.validator(3) and not e.isAlive(9) and not e.isAlive(12))
assert(e.isTransported(3) and not e.isTransported(5) and e.transporterID==nil)
local defs={[2]={isAirUnit=true},[3]={},[5]={},[7]={}}
assert(e.getNearestGroundEnemy(1,defs)==5 and e.getNearestGroundEnemy(5,defs)==nil)
defs[2].isAirUnit=false
assert(e.getNearestGroundEnemy(1,defs)==2)
local function box(y)
    return {p1={x=1,y=2},p2={x=6,y=2},p3={x=6,y=5},p4={x=1,y=5},pos={py=y}}
end
local boxes={box(4),box(8)}
assert(e.topsideRayTrace(2,4,boxes)==8 and e.topsideRayTrace(6,2,boxes)==8)
assert(e.topsideRayTrace(6,7,boxes)==-math.huge)
assert(e.pointWithinTriangle(0,0,0,3,3,0,1,1) and not e.pointWithinTriangle(0,0,1,1,2,2,1,1))
print("PASS unit lifetime, airborne fallback, overlapping volumes and edge contacts")

e.Spring.GetUnitsInCylinder=function(x,z,r,team) assert(team==0); return {1} end
e.Spring.GetUnitsInSphere=function() return {2,1,3} end
assert(#e.getAllInCircle(0,0,9,1,0)==0 and e.getAllInSphere(0,0,0,9,1)[2]==3)
e.Spring.GetUnitPosition=function(id) if id<10 then return 0,0,id end end
e.Spring.UnitScript={GetScriptEnv=function() return {deployed=false} end}
assert(e.getUnitVariable(1,"deployed")==false and e.distanceNearestEnemy(5)==math.huge)
assert(e.distanceUnitToUnit(2,5)==3 and e.distanceUnitToUnit(5,11)==nil)
local point={x=2,z=3}
assert(e.getNearestPositionOnCircle(point,8,point).x==10 and e.approxDist(0,0,0,4)==0)
local nested=e.recProcess({a={3,4},b=8},2,function(v,args)
    return e.process({v},function(n) return n*args[1] end)[1]
end,function(v) return v+1 end)
assert(nested.a[1]==7 and nested.a[2]==9 and nested.b==17)
print("PASS singleton filters, nested callbacks, missing targets and zero distances")

local Tow=dofile("scripts/sniper_tow.lua")
local function flat() return 0 end
local function hill(x,z) return 0.075*z end
local function pull(f,w)
    local s=Tow.new(f,0,-117,0,w,0,5,0)
    local impulses=0
    for i=1,380 do
        assert(Tow.step(s,f,120/900,0,5,0,0,22))
        if s.slip>=0.12 then
            assert(s.backZ<0 and s.slip<=0.14)
            impulses=impulses+1
            s.slip=0
        end
    end
    return impulses,s.z
end
local light=pull(hill,0.8)
local heavy=pull(hill,1.4)
assert(pull(flat,1.4)==0 and heavy>light and light>0)
local rest=Tow.new(flat,0,-54,0,1.4,0,5,0)
for i=1,70 do
    Tow.step(rest,flat,120/900,0,5,-i/5,0,22-i/5)
    assert(rest.pull==0 and rest.slip==0 and rest.z==-54,"a slack cable pushed")
end
local line=Tow.line()
local function ridge(x,z) return 24*math.exp(-((z-48)/15)^2) end
local length=Tow.cable(line,ridge,0,5,0,0,5,96,96)
assert(length>100 and line[4].y>=ridge(0,line[4].z))
assert(Tow.cable(line,flat,0,5,0,0,5,96,120)==96 and line[4].y<5)
local function waves(x,z) return 5*math.sin(z/40)+3*math.sin(x/17) end
local s=Tow.new(waves,0,-95,0,1.4,0,5,0)
local peak,bank=0,0
for i=1,260 do
    local x,z=2*math.max(i-140,0),2*math.min(i,140)
    local ok=Tow.step(s,waves,120/900,x,waves(x,z)+5,z,x,z+22)
    assert(ok and s.y>=waves(s.x,s.z) and s.speed<4.6)
    if i==145 then assert(s.x<3 and s.vz>0,"load snapped around a turn") end
    peak=math.max(peak,s.line.dist)
    bank=math.max(bank,math.abs(s.gx))
end
assert(bank>0.1 and s.x>120 and peak<110)
print(("PASS slack, ridge, grip and bend, peak cable %.2f, light/heavy slope impulses %d/%d"):format(peak,light,heavy))

-- Run the real crane and belt scripts with immediate piece moves. Sleep
-- boundaries let two independent unit environments race for the same ID.
local claims,owner,alive,credit,attached={},nil,true,0,0
local function factory(id)
    local belt
    local starts,stops=0,0
    local function getDef(unit) return unit==50 and 8 or 4 end
    local spring={
        GetUnitPosition=function(unit) return unit==50 and 160 or 0,0,0 end,
        GetUnitDefID=getDef,GetUnitIsBeingBuilt=noop,GetUnitIsStunned=noop,
        GetUnitDirection=function() return 0,0,1,-1,0,0,0,1,0 end,
        GetUnitPieceInfo=function() return {offset={0,0,0}} end,
        GetUnitsInCylinder=function() return {id,50} end,
        GetUnitTransporter=function() return owner end,
        GetUnitTeam=function() return id end,SetUnitNanoPieces=noop,
        UnitAttach=function(unit,target,piece)
            assert(unit==id and target==50 and (owner==nil or owner==id))
            attached=attached+1
            owner=id
        end,
        UnitDetach=function() assert(owner==id); owner=nil end,
        UnitScript={IsInMove=function() return false end},
        DestroyUnit=function(unit) assert(unit==50 and alive); alive=false end,
        AddTeamResource=function(team,key,n)
            assert(team==id and ((key=="metal" and n==500) or (key=="energy" and n==250)))
            credit=credit+n
        end,
        PlaySoundFile=noop,GetGameFrame=function() return 1 end,
    }
    local env=environment{unitID=id,script={},GG=claims,Spring=spring,UnitDefs={[8]={name="gcvehiccorpsemini"}},
        include=noop,piece=function(name) return name end,VFS={Include=function(path)
            return assert(loadfile(path,"t",{Spring=spring,math=math}))()
        end},getPieceTableByNameGroups=noop,getRecycleableUnitTypeTable=function() return {[8]=true} end,
        getRewardTable=function() return {[8]={mreward=1000,ereward=500}} end,
        doesUnitExistAlive=function(unit) return unit~=50 or alive end,
        isTransported=function() return owner~=nil end,
        x_axis=1,y_axis=2,z_axis=3,Move=noop,Turn=noop,Spin=noop,StopSpin=noop,
        SetUnitValue=noop,COB={INBUILDSTANCE=1},
        Show=function(p) if p=="rotator" then starts=starts+1 end end,
        Hide=function(p) if p=="rotator" then stops=stops+1 end end,
        WaitForMove=function() coroutine.yield() end,Signal=noop,EmitSfx=noop,Sleep=coroutine.yield,
        StartThread=function(fn,job)
            if job then
                assert(not belt)
                belt=coroutine.create(function() fn(job) end)
            end
        end,
        Explode=noop,SFX={SHATTER=1,FIRE=2},createCorpseCBuilding=noop}
    run("bbind",env)
    local crane=coroutine.create(env.recycleProcess)
    local function tick()
        local ok,err=coroutine.resume(crane)
        assert(ok,err)
        if belt then
            ok,err=coroutine.resume(belt)
            assert(ok,err)
            if coroutine.status(belt)=="dead" then belt=nil end
        end
    end
    return tick,env.script.Killed,env.script,function() return starts,stops end
end
local a,killA=factory(1)
local b,_,building,counts=factory(2)
owner=99
a(); b()
assert(next(claims.jwSalvageClaims)==nil,"reserved a load still in tow")
owner=nil
a(); b()
assert(claims.jwSalvageClaims[50].factory==1)
owner=99
for i=1,10 do a(); b() end
assert(owner==99 and not claims.jwSalvageClaims[50] and attached==0,"crane stole cargo")
owner=nil
for i=1,8 do a(); b() end
assert(owner==1)
killA()
assert(not owner and next(claims.jwSalvageClaims)==nil)
for i=1,21 do b() end
alive,owner=false,nil
for i=1,30 do b() end
assert(credit==0 and next(claims.jwSalvageClaims)==nil,"paid for a lost load")
alive=true
local before=attached
local _,stopped=counts()
building.StartBuilding()
building.StartBuilding()
for i=1,22 do b() end
assert(owner==2)
building.StopBuilding()
assert(select(2,counts())==stopped,"building stop shut down a working conveyor")
for i=1,38 do b() end
local starts,stops=counts()
assert(starts==stops and stops==stopped+1,"factory duplicated or leaked visual loops")
assert(credit==750 and attached-before==2 and not alive and not owner and not next(claims.jwSalvageClaims))
print("PASS crane competition, rehook, factory loss, cargo loss, ID reuse and single payment")

-- A single-axis displacement clears fragments. Carrying pauses decay
-- without permanently disabling it or destroying the conveyor's load.
local frame,px,hidden,depth,destroyed=0,0,0,0,false
local decay=environment{unitID=50,y_axis=2,Sleep=coroutine.yield,
    Hide=function() hidden=hidden+1 end,
    Move=function(_,_,v) depth=v end,Spring={
        GetGameFrame=function() return frame end,
        GetUnitPosition=function() return px,0,0 end,
        GetUnitTransporter=function() return owner end,
        UnitScript={IsInMove=function() return false end},
        DestroyUnit=function() destroyed=true end}}
run("salvage_decay",decay)
local timer=coroutine.create(function() decay.salvageDecay(1,{2,3},100,30,3) end)
local function advance(f,x,transporter)
    frame,px,owner=f,x,transporter
    local ok,err=coroutine.resume(timer)
    assert(ok,err)
end
advance(0,0)
advance(30,12)
assert(hidden==2)
advance(50,12,7)
advance(280,12,7)
assert(not destroyed and depth==0)
advance(320,12)
assert(depth==0)
advance(360,12)
assert(depth==-30 and not destroyed)
advance(375,12,7)
assert(depth==0 and not destroyed)
advance(390,12)
advance(405,12)
assert(destroyed and hidden==2)
print("PASS single-axis debris cleanup, decay pause, release and rescue while sinking")

if not pieces then return end -- use strider-model.py --salvage for S3O checks
-- Reconstruct the model matrices independently of tow_rig, including
-- all twelve parent links. Check the hook against the cargo eye at each turn.
local sin,cos,abs=math.sin,math.cos,math.abs
local truckX,truckZ,heading=0,0,0
local function resetPiece(p)
    p.move={0,0,0}
    p.turn={0,0,0}
end
for _,p in pairs(pieces) do resetPiece(p) end
local function yaw(x,y,z,a)
    return x*cos(a)+z*sin(a),y,z*cos(a)-x*sin(a)
end
local function world(name,x,y,z)
    while name do
        local p=pieces[name]
        local rx,ry,rz=table.unpack(p.turn)
        x,y=x*cos(rz)-y*sin(rz),x*sin(rz)+y*cos(rz)
        y,z=y*cos(rx)-z*sin(rx),y*sin(rx)+z*cos(rx)
        x,y,z=yaw(x,y,z,ry)
        x,y,z=x+p.move[1]+p.offset[1],y+p.move[2]+p.offset[2],z+p.move[3]+p.offset[3]
        name=p.parent
    end
    x,y,z=yaw(x,y,z,heading)
    return truckX+x,hill(truckX,truckZ)+y,truckZ+z
end
local busy,limit,pullGauge,order,slips,attachedAt,co=0,75,-1,1,0
local aliveLoad=true
local movingVehicle=false
local function position(id)
    if id==10 then return truckX,hill(truckX,truckZ),truckZ end
    if owner then return world("fp1",0,0,0) end
    return 0,hill(0,-144),-144
end
local spring={
    GetUnitPieceInfo=function(_,p) return pieces[p] end,
    GetGameFrame=function() return frame end,
    GetUnitPiecePosDir=function(_,p) return world(p,0,0,0) end,
    GetUnitCurrentCommand=function() return 75,0,order end,
    GetUnitDefID=function() return 8 end,GetUnitTransporter=function(id) if id==50 then return owner end end,
    GetUnitDirection=function(id)
        local a=id==10 and heading or 0
        return sin(a),0,cos(a),-cos(a),0,sin(a),0,1,0
    end,
    GetGroundHeight=hill,GetUnitPosition=position,
    GetUnitMoveTypeData=function() return {maxSpeed=limit} end,
    GetUnitVelocity=function() return 0,0,movingVehicle and 1.6 or 0 end,
    MoveCtrl={SetGroundMoveTypeData=function(_,key,v)
        assert(key=="maxSpeed" and v>=54 and v<=75)
        limit=v
    end},
    AddUnitImpulse=function(_,x,_,z)
        assert(not movingVehicle and z<0 and x*x+z*z<0.021)
        slips=slips+1
    end,
    PlaySoundFile=noop,
    SetUnitRulesParam=function(_,_,v) pullGauge=v end,
    UnitScript={
        AttachUnit=function(p,id) assert(not owner and p=="fp1" and id==50); owner=10; attachedAt=frame end,
        DropUnit=function(id) assert(owner==10 and id==50); owner=nil end,
    },
}
local env=environment{unitID=10,script={},Game={gravity=120,gameSpeed=30},Spring=spring,
    VFS={Include=function(path) return assert(loadfile(path,"t",{Spring=spring,math=math}))() end},
    piece=function(name) assert(pieces[name],name); return name end,
    include=noop,UnitDefs={[8]={name="gjbigbiowaste"}},
    getRecycleableUnitTypeTable=function() return {[8]=true} end,
    getInfantryTypeTable=function() return {} end,
    doesUnitExistAlive=function() return aliveLoad end,
    isTransported=function() return owner~=nil end,
    x_axis=1,y_axis=2,z_axis=3,COB={BUSY=1},
    SetUnitValue=function(_,v) busy=v end,
    Move=function(p,axis,v) pieces[p].move[axis]=v end,
    Turn=function(p,axis,v) pieces[p].turn[axis]=v end,
    Hide=function(p) pieces[p].shown=false end,Show=function(p) pieces[p].shown=true end,
    Signal=function(mask) if mask==4 then co=nil end end,SetSignalMask=noop,
    WaitForMove=noop,WaitForTurn=noop,EmitSfx=noop,Sleep=coroutine.yield,
    StartThread=function(fn,t,state)
        if state then co=coroutine.create(function() fn(t,state) end) end
    end}
run("csniper",env)
local cmd=env.script
cmd.Create()
local function tick(thread)
    frame=frame+1
    local ok,err=coroutine.resume(thread)
    assert(ok,err)
end
local function execute(fn)
    local thread=coroutine.create(function() fn(50) end)
    while coroutine.status(thread)~="dead" do tick(thread) end
end
local cancelled=coroutine.create(function() cmd.TransportPickup(50) end)
tick(cancelled)
tick(cancelled)
order=2
while coroutine.status(cancelled)~="dead" do tick(cancelled) end
assert(busy==0 and not owner and not pieces.rope01.shown)
execute(cmd.TransportPickup)
assert(busy==0 and attachedAt and owner==10 and co)
local worst,lowest=0,75
for i=1,435 do
    if i>270 then
        movingVehicle=true
        heading=math.min(1.7,(i-270)*0.024)
        truckX,truckZ=truckX+1.6*sin(heading),truckZ+1.6*cos(heading)
    end
    tick(co)
    assert(owner==10 and pullGauge>=0 and pieces.rope01.shown)
    local x,y,z=world("fp1",0,0,0)
    local hx,hy,hz=world("rope01",0,0,-24)
    worst=math.max(worst,math.sqrt((x-hx)^2+(y+5-hy)^2+(z-hz)^2))
    lowest=math.min(lowest,limit)
    assert(abs(y-hill(x,z))<0.001)
    local nx,ny,nz=world("fp1",0,1,0)
    assert(abs(nx-x)<0.001 and abs((nz-z)+0.075*(ny-y))<0.001,"incorrect bank")
end
assert(worst<0.001 and lowest<74 and slips>0, ("hook %f speed %f slips %d"):format(worst,lowest,slips))
execute(cmd.TransportDrop)
assert(not owner and busy==0 and limit==75 and pullGauge==-1 and not pieces.rope01.shown)
truckX,truckZ,heading=0,0,0
execute(cmd.TransportPickup)
tick(co)
owner,aliveLoad=nil,false
while coroutine.status(co)~="dead" do tick(co) end
assert(busy==0 and limit==75 and pullGauge==-1 and pieces.ssharpoon.shown)
print(("PASS launch, cancel, tow, drop and lost cargo. Max hook error %.6f, downhill slips %d"):format(worst,slips))
