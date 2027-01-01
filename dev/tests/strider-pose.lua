-- Run via strider-model.py. Rebuild the mesh positions independently of the
-- solver using the scripted rotations, including asymmetry and parent yaw.
local frame, x, z, angle, raised = 0, 1000, 1000, 0, 0
local sin, cos, abs = math.sin, math.cos, math.abs
local patchX, patchZ, roof, kind, carried, blocked, cloaked
local function ground(px,pz)
    local pad = patchX and (px-patchX)^2+(pz-patchZ)^2 < 15^2
    return 40 + 0.13*(px-1000) - 0.08*(pz-1000) + (pad and raised or 0)
end
local pose, wake, activation
local function finite(v) assert(v==v and abs(v)<10000,"invalid pose value"); return v end
local function noop() end
local env = setmetatable({
    unitID=1, script={}, x_axis=1, y_axis=2, z_axis=3, COB={ACTIVATION=1},
    piece=function(name) assert(pieces[name], name); return name end,
    Move=function(name,axis,value) pieces[name].move[axis]=finite(value) end,
    Turn=function(name,axis,value) pieces[name].turn[axis]=finite(value) end,
    Hide=noop, Signal=noop, SetSignalMask=noop, WaitForTurn=noop,
    StartThread=function(fn) pose=coroutine.create(fn); wake=frame end,
    Sleep=coroutine.yield, VFS={Include=dofile},
    UnitDefs={[7]={}}, Spring={
        GetGameFrame=function() return frame end,
        GetUnitPieceInfo=function(_,p) return pieces[p] end,
        GetUnitTransporter=function(id) if id==2 then return carried end end,
        GetUnitDefID=function() return 7 end,
        GetUnitBlocking=function() return not blocked end,
        GetFeatureBlocking=function() return not blocked end,
        GetUnitIsDead=function() return false end,
        GetUnitIsCloaked=function() return cloaked end,
        TraceRayBetweenPositions=function(px,top,pz,ex,bottom,ez,what)
            assert(px==ex and pz==ez and bottom==ground(px,pz) and what=="both")
            if roof and (px-patchX)^2+(pz-patchZ)^2<10^2 then
                return {{top-bottom-29,1,"unit"},{top-bottom-roof,2,kind}}
            end
            return {}
        end,
        GetUnitPosition=function() return x,ground(x,z),z end,
        GetUnitDirection=function() return sin(angle),0,cos(angle) end,
        GetGroundHeight=ground,
        SetUnitCOBValue=function(_,_,v) activation=v end,
    },
},{__index=_G})
for _,p in pairs(pieces) do p.move={0,0,0}; p.turn={0,0,0} end
assert(loadfile("scripts/striderscript.lua","t",env))()
local script=env.script
script.Create()

local function yaw(a,b,c,t)
    return a*cos(t)+c*sin(t),b,c*cos(t)-a*sin(t)
end
local function world(name,a,b,c)
    while name do
        local p=pieces[name]
        local rx,ry,rz=table.unpack(p.turn)
        a,b=a*cos(rz)-b*sin(rz),a*sin(rz)+b*cos(rz)
        b,c=b*cos(rx)-c*sin(rx),b*sin(rx)+c*cos(rx)
        a,b,c=yaw(a,b,c,ry)
        a,b,c=a+p.offset[1]+p.move[1],b+p.offset[2]+p.move[2],c+p.offset[3]+p.move[3]
        name=p.parent
    end
    a,b,c=yaw(a,b,c,angle)
    return x+a,ground(x,z)+b,z+c
end

local previous, swings = {}, {0,0,0}
local worstError, worstSlide = 0,0
local changedAt = -10
local function tick()
    if frame>=wake then
        local ok,ms=coroutine.resume(pose)
        assert(ok,ms)
        wake=frame+math.floor(ms/33)
    end
    local supports=0
    for i=1,3 do
        local sensor="Sens"..i
        local spike=pieces[sensor].parent
        local a,b,c=world(spike,table.unpack(pieces[spike].tip))
        local mx,my,mz=world(sensor,0,0,0)
        assert(abs(a-mx)+abs(b-my)+abs(c-mz)<0.02,"marker is off the mesh tip")
        local h=b-ground(a,c)
        if frame-changedAt<3 and i==1 then
            previous[i]=nil -- allow one idle refresh after changing the map
        elseif h<0.03 then
            supports=supports+1
            worstError=math.max(worstError,abs(h))
            local p=previous[i]
            if p and p[3]<0.03 then
                local slide=math.sqrt((p[1]-a)^2+(p[2]-c)^2)
                worstSlide=math.max(worstSlide,slide)
            end
        elseif h>2 then swings[i]=swings[i]+1 end
        previous[i]={a,c,h}
    end
    assert(supports>=2, "lost support at "..frame.." feet "..supports)
    frame=frame+1
end
local function advance(n,dx,dz,turn)
    for i=1,n do
        x,z,angle=x+dx,z+dz,angle+turn
        tick()
    end
end
advance(40,0,0,0)
script.StartMoving()
advance(110,0,1.4,0)
advance(240,0,0,math.pi/115) -- includes both sides of the heading wrap
advance(80,-0.5,-0.4,-0.014)
script.StopMoving()
script.AimWeapon2(0.7,0)
script.FireWeapon2()
advance(50,0,0,0)
assert(activation==0)
advance(320,0,0,0)
previous={} -- discontinuous move must reacquire all three contacts
x=x+100
tick()
advance(12,0,0,0)
script.StartMoving()
advance(100,0.8,0.5,0)
script.StopMoving()
advance(100,0,0,0)
-- Change only the soil under the rear spike. The chassis must stay still.
local original
patchX,original,patchZ=world("Sens1",0,0,0)
for _,change in ipairs({7,-14,0}) do
    raised,changedAt=change,frame
    advance(20,0,0,0)
    local _,tipY=world("Sens1",0,0,0)
    assert(abs(tipY-original-change)<0.02,"failed to adapt to a change in ground height")
end
-- Exercise the actual pose writer and mesh, with synthetic Recoil ray hits.
local function contact(expected)
    changedAt=frame
    advance(6,0,0,0)
    local _,tipY=world("Sens1",0,0,0)
    assert(abs(tipY-original-expected)<0.02,"collision contact mismatch "..(tipY-original))
end
roof,kind=20,"unit"
contact(20)
roof=48
contact(0)
roof,carried=15,99
contact(0)
carried,cloaked=nil,true
contact(0)
cloaked,env.UnitDefs[7].canFly=false,true
contact(0)
env.UnitDefs[7].canFly,kind=false,"feature"
contact(15)
blocked=true
contact(0)
roof=nil
contact(0)
local ik=dofile("scripts/strider_ik.lua")
local chain=ik.leg({0,0,0},{0,-54,0},{0,-41,0},{0,-42,0},0,0)
chain.y=0
for _,target in ipairs({{0,0,42},{0,0,1000},{0,0,-300},{500,800,0}}) do
    ik.project(chain,target[1],target[2])
    for _,angle in ipairs({ik.solve(chain,target[3])}) do finite(angle) end
end
for i=1,3 do assert(swings[i]>20,"immobile leg "..i) end
assert(worstError<0.03 and worstSlide<0.03,("error %.4f, slide %.4f"):format(worstError,worstSlide))
print(("PASS %d poses, max planted mesh height error %.4f, max slide %.4f"):format(frame,worstError,worstSlide))
