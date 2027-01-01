local IK = VFS.Include("scripts/strider_ik.lua")
local body, pivot = piece("strider"), piece("deathpivot")
local gun, muzzle, warp = piece("automg"), piece("flare01"), piece("flare02")
local SIG_POSE, SIG_WARP = 1, 2
local gait = {}
local moving, dying = false, false
local lastActivity, braceUntil, activeUntil = 0, 0, 0
local bodyYaw, bodyHeight = 0, -72
local sin, cos, min, max = math.sin, math.cos, math.min, math.max
local function offset(id)
    return Spring.GetUnitPieceInfo(unitID,id).offset
end

-- The Sens markers in strider.s3o sit 1-5 units above the spikes. Align
-- the empty children to the lowest vertices, also used by the contact test.
local function makeLeg(upper, middle, lower, sensor, tip, dx, dz)
    local thigh, shin, spike, marker = piece(upper), piece(middle), piece(lower), piece(sensor)
    local leg = IK.leg(offset(thigh),offset(shin),offset(spike),tip,dx,dz)
    leg.thigh, leg.shin, leg.spike = thigh, shin, spike
    local old = offset(marker)
    Move(marker,x_axis,tip[1]-old[1])
    Move(marker,y_axis,tip[2]-old[2])
    Move(marker,z_axis,tip[3]-old[3])
    return leg
end

local function approach(value, goal, step)
    return value+max(-step,min(step,goal-value))
end

-- A downward trace uses Recoil's transformed collision shapes, including
-- offset and rotated boxes. A footprint rectangle would bridge empty space.
local STEP_UP = 30
local function supportHeight(x,z)
    local soil = Spring.GetGroundHeight(x,z)
    local top = soil+96
    local hits = Spring.TraceRayBetweenPositions(x,top,z,x,soil,z,"both")
    for i=1,#hits do
        local hit = hits[i]
        local y,id = top-hit[1],hit[2]
        if y>soil and y<=soil+STEP_UP then
            if hit[3]=="feature" then
                if Spring.GetFeatureBlocking(id) then return y end
            elseif id~=unitID and Spring.GetUnitBlocking(id) and not Spring.GetUnitTransporter(id)
                and not Spring.GetUnitIsCloaked(id) and Spring.GetUnitIsDead(id)==false then
                local def = UnitDefs[Spring.GetUnitDefID(id)]
                if def and not def.canFly then return y end
            end
        end
    end
    return soil
end

-- All movement, idle breathing, looking around and cannon recoil share one
-- pose writer. A stopped chassis can still turn, settle or stand on moving soil.
local function updatePose(origin,born,frame,x,y,z,fx,fz)
    local scale = math.sqrt(fx*fx+fz*fz)
    if scale>0.001 then fx,fz = fx/scale,fz/scale else fx,fz = 0,1 end
    local cx = x+fz*origin[1]+fx*origin[3]
    local cz = z-fx*origin[1]+fz*origin[3]
    local carried = Spring.GetUnitTransporter(unitID)
    local walking, dt
    if carried then
        gait.frame, gait.swing = nil, nil
        walking, dt = false, 1
    else
        walking, dt = IK.step(gait,frame,cx,cz,fx,fz,supportHeight)
    end
    if walking or moving or carried then lastActivity=frame end
    local idle = frame-lastActivity
    local height, look = -18, 0
    if frame<braceUntil then
        height = -27
    elseif idle>75 then
        local t = idle-75
        height = height+1.6*sin(t*0.042)
        look = 0.24*sin(t*0.015)
        -- A slow crouch leaves the toes planted. A new move interrupts it.
        local bow = max(0, sin(t*0.009-2))
        height = height-26*bow*bow
    elseif gait.swing then
        local leg = gait.swing
        height = height-1.6*sin(math.pi*(frame-leg.start)/leg.duration)
    end
    bodyYaw = approach(bodyYaw,look,0.025*dt)
    Turn(body,y_axis,bodyYaw)
    if not carried then
        -- Express planted world points in the yawed torso's frame.
        local ax = fx*cos(bodyYaw)+fz*sin(bodyYaw)
        local az = fz*cos(bodyYaw)-fx*sin(bodyYaw)
        local base = y+origin[2]
        local limit = 0
        for i=1,3 do
            local leg = gait[i]
            local dx, dz = leg.x-cx, leg.z-cz
            local lx = az*dx-ax*dz-leg.hip[1]
            local lz = ax*dx+az*dz-leg.hip[3]
            limit = min(limit,IK.project(leg,lx,lz)-base)
        end
        -- Yield to downhill reach before straightening a knee. A cliff
        -- cannot pull the whole chassis underground.
        local rise = min(1,(frame-born)/26)
        height = -72+(height+72)*rise*rise*(3-2*rise)
        bodyHeight = max(-72,min(limit,approach(bodyHeight,height,3.5*dt)))
        Move(body,y_axis,bodyHeight)
        for i=1,3 do
            local leg = gait[i]
            local yaw, pitch, bend, ankle = IK.solve(leg,base+bodyHeight)
            Turn(leg.thigh,y_axis,yaw)
            Turn(leg.thigh,x_axis,pitch)
            Turn(leg.shin,x_axis,bend)
            Turn(leg.spike,x_axis,ankle)
        end
    end
end

local function pose()
    SetSignalMask(SIG_POSE)
    local origin = offset(body)
    local born = Spring.GetGameFrame()
    local px,py,pz,dirX,dirZ
    while not dying do
        local frame = Spring.GetGameFrame()
        local x,y,z = Spring.GetUnitPosition(unitID)
        local fx,_,fz = Spring.GetUnitDirection(unitID)
        -- Poll motion every frame, including a pure turn. An idle pose and its
        -- three ground samples only need refreshing once every three frames.
        if moving or gait.swing or frame-lastActivity<36 or not gait.frame or frame-gait.frame>=3
            or px~=x or py~=y or pz~=z or dirX~=fx or dirZ~=fz then
            updatePose(origin,born,frame,x,y,z,fx,fz)
            px,py,pz,dirX,dirZ = x,y,z,fx,fz
        end
        if activeUntil>0 and frame>=activeUntil then
            Spring.SetUnitCOBValue(unitID,COB.ACTIVATION,0)
            activeUntil=0
        end
        Sleep(33)
    end
end

function script.Create()
    Hide(pivot)
    Hide(muzzle)
    Hide(warp)
    for i=1,3 do
        for _,name in ipairs({"center","relPos","pOrg","LegOrg"}) do Hide(piece(name..i)) end
    end
    gait[1] = makeLeg("striderle7","striderle5","striderle6","Sens1",{0.42,-41.62,-0.45},0,-31)
    gait[2] = makeLeg("striderleg","striderle1","striderle0","Sens2",{0.60,-42.47,0.02},25,18)
    gait[3] = makeLeg("striderle4","striderle2","striderle3","Sens3",{-0.83,-42.42,-0.37},-25,18)
    lastActivity = Spring.GetGameFrame()
    StartThread(pose)
end

function script.StartMoving()
    moving=true
end

function script.StopMoving()
    moving=false
    lastActivity=Spring.GetGameFrame()
end

function script.AimFromWeapon1() return muzzle end
function script.QueryWeapon1() return muzzle end
function script.AimWeapon1(heading,pitch)
    lastActivity=Spring.GetGameFrame()
    Turn(gun,y_axis,heading-bodyYaw)
    Turn(gun,x_axis,-pitch)
    return true
end
function script.FireWeapon1() return true end

function script.AimFromWeapon2() return body end
function script.QueryWeapon2() return warp end
function script.AimWeapon2(heading,pitch)
    Signal(SIG_WARP)
    SetSignalMask(SIG_WARP)
    lastActivity=Spring.GetGameFrame()
    activeUntil=lastActivity+30
    Spring.SetUnitCOBValue(unitID,COB.ACTIVATION,1)
    Turn(warp,y_axis,heading-bodyYaw,25)
    WaitForTurn(warp,y_axis)
    return true
end

function script.FireWeapon2()
    lastActivity=Spring.GetGameFrame()
    braceUntil=lastActivity+30
    activeUntil=lastActivity+14
    return true
end

function script.Killed()
    dying=true
    Signal(SIG_POSE)
    Signal(SIG_WARP)
    -- Preserve the original stagger and collapse.
    local rear, left, right = gait[1], gait[2], gait[3]
    Turn(pivot,x_axis,math.rad(8),2)
    Turn(pivot,y_axis,math.rad(15),2)
    Turn(pivot,x_axis,math.rad(-9),3)
    WaitForTurn(pivot,x_axis)
    Turn(pivot,x_axis,math.rad(-25),2)
    WaitForTurn(pivot,x_axis)
    Turn(pivot,x_axis,math.rad(-83),1)
    Turn(rear.thigh,x_axis,math.rad(-12),2)
    Sleep(50)
    Turn(rear.shin,x_axis,math.rad(13),2)
    WaitForTurn(pivot,x_axis)
    WaitForTurn(rear.shin,x_axis)
    WaitForTurn(rear.thigh,x_axis)
    WaitForTurn(pivot,y_axis)
    Turn(left.thigh,z_axis,math.rad(-10),5)
    Turn(left.shin,y_axis,math.rad(8),2)
    Turn(left.shin,z_axis,math.rad(28),2)
    Turn(right.thigh,x_axis,math.rad(8),2)
    Turn(right.thigh,z_axis,math.rad(-11),2)
    Turn(right.shin,z_axis,math.rad(28),3)
    Turn(right.shin,y_axis,math.rad(-26),4)
    WaitForTurn(left.thigh,z_axis)
    WaitForTurn(left.shin,y_axis)
    WaitForTurn(right.thigh,y_axis)
    WaitForTurn(right.thigh,x_axis)
    WaitForTurn(left.shin,z_axis)
    WaitForTurn(right.shin,y_axis)
    WaitForTurn(right.shin,z_axis)
    Sleep(2047)
    for _,leg in ipairs({left,right,rear}) do
        Explode(leg.thigh,SFX.FALL+SFX.NO_HEATCLOUD)
        Explode(leg.shin,SFX.FALL+SFX.NO_HEATCLOUD)
        Explode(leg.spike,SFX.FALL+SFX.NO_HEATCLOUD)
    end
    Explode(body,SFX.FALL+SFX.FIRE)
end
