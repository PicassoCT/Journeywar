include "createCorpse.lua"
local Tow = VFS.Include("scripts/sniper_tow.lua")
local Rig = VFS.Include("scripts/tow_rig.lua")
local ground = Spring.GetGroundHeight
local min,max,abs = math.min,math.max,math.abs
local truck,barrel,flare = piece("csniper"),piece("sstower"),piece("sscflare")
local mast,ring = piece("sstowf"),piece("sstowf2")
local wheels = {piece("sswheel"),piece("sswheel2"),piece("sswheel3"),piece("sswheel4")}
local hitch,stowed,cargo = piece("harpoonupmyass"),piece("ssharpoon"),piece("fp1")
local rope,offset,basis = {},{},{}
local types,infantry = getRecycleableUnitTypeTable(),getInfantryTypeTable()
local SIG_AIM,SIG_MAST,SIG_TOW,SIG_SCOPE = 1,2,4,8
local moving,folded,dying = false,false,false
local beamAfter,visible = 45,0
local active
local gravity = abs(Game.gravity)/(Game.gameSpeed*Game.gameSpeed)

local function sound(name,x,y,z)
    Spring.PlaySoundFile("sounds/csniper/"..name..".wav",0.7,x,y,z)
end

local function position(p,x,y,z)
    local o=offset[p]
    Move(p,x_axis,x-o[1])
    Move(p,y_axis,y-o[2])
    Move(p,z_axis,z-o[3])
end

local function showLinks(n)
    if n==visible then return end
    for i=n+1,visible do
        local p=rope[i]
        Hide(p)
        position(p,0,0,0)
        Turn(p,y_axis,0)
        Turn(p,x_axis,0)
    end
    for i=visible+1,n do Show(rope[i]) end
    visible=n
    if n==0 then Show(stowed) else Hide(stowed) end
end

local function draw(line,x,y,z)
    showLinks(line.n)
    Rig.frame(unitID,basis)
    local prev=0
    for i=1,line.n do
        local p,point=rope[line.n+1-i],line[i]
        local yaw,pitch,d,ux,uy,uz=Rig.link(basis,point.x-x,point.y-y,point.z-z)
        -- The spearhead is 28 units long. Embed its tip four units deep.
        local shift=i==line.n and d-24 or 0
        position(p,ux*shift,uy*shift,uz*shift-prev)
        Turn(p,y_axis,yaw)
        Turn(p,x_axis,pitch)
        x,y,z,prev=point.x,point.y,point.z,d
    end
end

local function place(s,cx,cy,cz)
    Rig.frame(unitID,basis)
    local x,y,z=Rig.localVector(basis,s.x-cx,s.y-cy,s.z-cz)
    local root=offset[truck]
    position(cargo,x-root[1],y-root[2],z-root[3])
    local yaw,pitch,roll=Rig.angles(basis,s)
    Turn(cargo,y_axis,yaw)
    Turn(cargo,x_axis,pitch)
    Turn(cargo,z_axis,roll)
end

local function hitchPos()
    return Spring.GetUnitPiecePosDir(unitID,hitch)
end

local function tension(percent)
    Spring.SetUnitRulesParam(unitID,"jw_tow",percent,{allied=true})
end

local function setSpeed(v)
    Spring.MoveCtrl.SetGroundMoveTypeData(unitID,"maxSpeed",v)
end

local function release(t)
    if t.attached and Spring.GetUnitTransporter(t.id)==unitID then
        Spring.UnitScript.DropUnit(t.id)
    end
    t.attached=false
    if t.speed then setSpeed(t.speed) end
    tension(-1)
end

local function rewind(t)
    SetUnitValue(COB.BUSY,1)
    release(t)
    if t.x then
        sound("harpoonretract",hitchPos())
        for i=10,1,-1 do
            local x,y,z=hitchPos()
            local k=i/11
            Tow.cable(t.line,ground,x,y,z,x+(t.x-x)*k,y+(t.y-y)*k,z+(t.z-z)*k,0)
            draw(t.line,x,y,z)
            Sleep(33)
        end
    end
    showLinks(0)
    active=nil
    SetUnitValue(COB.BUSY,0)
end

local function feedback(t,s,frame)
    if frame%5==0 then
        local speed=t.speed*(1-0.27*s.strain*min(1,s.weight))
        if abs(speed-t.limit)>0.25 then
            setSpeed(speed)
            t.limit=speed
        end
        tension(math.floor(s.strain*100+0.5))
    end
    -- Recoil discards impulses <= 0.1. Accumulate downhill pull until
    -- the tyres slip, and only break static grip when nearly stationary.
    if s.slip>=0.12 and frame>=t.nextSlip then
        local vx,_,vz=Spring.GetUnitVelocity(unitID)
        if vx*vx+vz*vz<0.04 and not Spring.GetUnitTransporter(unitID) then
            Spring.AddUnitImpulse(unitID,s.backX*s.slip,0,s.backZ*s.slip)
            t.nextSlip=frame+12
        end
        s.slip=0
    end
    if s.speed>0.25 then
        if frame%6==0 then EmitSfx(cargo,t.metal and 1026 or 1025) end
        if frame>=t.nextSound then
            sound("drag3sec",s.x,s.y,s.z)
            t.nextSound=frame+94
        end
    end
end

local function tow(t,s)
    SetSignalMask(SIG_TOW)
    while doesUnitExistAlive(t.id) and Spring.GetUnitTransporter(t.id)==unitID do
        local cx,cy,cz=Spring.GetUnitPosition(unitID)
        local ax,ay,az=hitchPos()
        -- Both meshes use this frame's contact. The step computes the
        -- cable at that contact and advances the slide for the next frame.
        place(s,cx,cy,cz)
        t.x,t.y,t.z=s.x,s.y+5,s.z
        if not Tow.step(s,ground,gravity,ax,ay,az,cx,cz) then break end
        draw(s.line,ax,ay,az)
        feedback(t,s,Spring.GetGameFrame())
        Sleep(33)
    end
    rewind(t)
end

function script.TransportPickup(id)
    if active or dying or not doesUnitExistAlive(id) or isTransported(id) then return end
    local def=Spring.GetUnitDefID(id)
    if not (types[def] or infantry[def]) then return end
    SetSignalMask(SIG_TOW)
    SetUnitValue(COB.BUSY,1)
    local name=UnitDefs[def].name
    local heavy=name=="gjbigbiowaste" or name=="gcvehiccorpse"
    local weight=heavy and 1.4 or infantry[def] and 0.5 or 0.8
    local t={id=id,line=Tow.line(),nextSlip=0,nextSound=0,
        metal=name=="gcvehiccorpse" or name=="gcvehiccorpsemini"}
    active=t
    local ax,ay,az=hitchPos()
    local x,y,z=Spring.GetUnitPosition(id)
    local frames=max(3,math.ceil(math.sqrt((x-ax)^2+(z-az)^2)/10))
    sound("harpoonexp"..math.random(1,2),ax,ay,az)
    local _,_,order=Spring.GetUnitCurrentCommand(unitID)
    for i=1,frames do
        Sleep(33)
        local _,_,now=Spring.GetUnitCurrentCommand(unitID)
        if dying or order~=now or not doesUnitExistAlive(id) or isTransported(id) then return rewind(t) end
        ax,ay,az=hitchPos()
        x,y,z=Spring.GetUnitPosition(id)
        local k=i/frames
        t.x,t.y,t.z=ax+(x-ax)*k,ay+(y+5-ay)*k+24*k*(1-k),az+(z-az)*k
        Tow.cable(t.line,ground,ax,ay,az,t.x,t.y,t.z,0)
        draw(t.line,ax,ay,az)
    end
    if t.line.dist>=179 then return rewind(t) end
    local fx,_,fz=Spring.GetUnitDirection(id)
    local long=name=="gjbigbiowaste" or name=="gjmedbiogwaste"
    local s=Tow.new(ground,x,z,math.atan2(fx,fz),weight,ax,ay,az,long)
    place(s,Spring.GetUnitPosition(unitID))
    Spring.UnitScript.AttachUnit(cargo,id)
    if Spring.GetUnitTransporter(id)~=unitID then return rewind(t) end
    t.attached=true
    t.speed=Spring.GetUnitMoveTypeData(unitID).maxSpeed
    t.limit=t.speed
    sound(t.metal and "harpimpmetallr" or "harpimpflesh",x,y,z)
    tension(0)
    SetUnitValue(COB.BUSY,0)
    StartThread(tow,t,s)
end

function script.TransportDrop(id)
    if not active or not active.attached or id~=active.id then return end
    Signal(SIG_TOW)
    SetSignalMask(SIG_TOW)
    rewind(active)
end

-- A short stop to turn should not restart a 13-second deployment.
local function deploy(travel)
    SetSignalMask(SIG_MAST)
    Sleep(4096)
    if travel then
        folded=true
        Signal(SIG_AIM)
        Turn(barrel,x_axis,0,1.85)
        Turn(ring,y_axis,math.pi,4)
        WaitForTurn(ring,y_axis)
        Move(mast,y_axis,-65,6)
        WaitForMove(mast,y_axis)
        Hide(mast)
    elseif folded then
        Show(mast)
        Move(mast,y_axis,1,5)
        WaitForMove(mast,y_axis)
        Turn(ring,y_axis,0,4)
        WaitForTurn(ring,y_axis)
        folded=false
    end
end

local function movement(travel)
    if moving==travel or dying then return end
    moving=travel
    Signal(SIG_MAST)
    StartThread(deploy,travel)
end

function script.StartMoving() movement(true) end
function script.StopMoving() movement(false) end

local function scope()
    SetSignalMask(SIG_SCOPE)
    while not dying do
        if not moving and not folded and Spring.GetGameFrame()>=beamAfter then
            EmitSfx(flare,1028)
        end
        Sleep(66)
    end
end

function script.Create()
    Hide(flare)
    offset[truck]=Spring.GetUnitPieceInfo(unitID,truck).offset
    offset[cargo]=Spring.GetUnitPieceInfo(unitID,cargo).offset
    Move(hitch,z_axis,-13)
    for i=1,12 do
        local p=piece("rope0"..i)
        rope[i]=p
        offset[p]=Spring.GetUnitPieceInfo(unitID,p).offset
        Hide(p)
        position(p,0,0,0)
    end
    tension(-1)
    StartThread(scope)
end

function script.AimFromWeapon1() return barrel end
function script.QueryWeapon1() return barrel end
function script.AimWeapon1(heading,pitch)
    Signal(SIG_AIM)
    SetSignalMask(SIG_AIM)
    if folded or dying then return false end
    Turn(ring,y_axis,heading,0.95)
    Turn(barrel,x_axis,-pitch,0.65)
    WaitForTurn(ring,y_axis)
    WaitForTurn(barrel,x_axis)
    return not folded and not dying
end

function script.FireWeapon1()
    sound("csniper",Spring.GetUnitPosition(unitID))
    beamAfter=Spring.GetGameFrame()+150
    Turn(barrel,x_axis,math.rad(-5),35)
    return true
end

function script.Killed(recentDamage)
    dying=true
    Signal(SIG_TOW+SIG_SCOPE+SIG_MAST+SIG_AIM)
    if active then release(active) end
    showLinks(0)
    local tip=math.random(0,1)==1
    local p,axis=tip and ring or truck,tip and x_axis or z_axis
    for _,step in ipairs({{35,2},{78,6},{93,9}}) do
        Turn(p,axis,math.rad(step[1]),step[2])
        WaitForTurn(p,axis)
    end
    if not tip then
        Turn(p,axis,math.rad(85),6)
        WaitForTurn(p,axis)
        Turn(p,axis,math.rad(93),9)
        WaitForTurn(p,axis)
    end
    Sleep(250)
    for _,wheel in ipairs(wheels) do Explode(wheel,SFX.FIRE) end
    Explode(barrel,SFX.SMOKE)
    Explode(truck,SFX.FIRE+SFX.SMOKE)
    createCorpseCUnitSmall(recentDamage)
    return 0
end
