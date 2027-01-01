function gadget:GetInfo()
    return {name="Strider contact check",layer=101,enabled=true}
end
if not gadgetHandler:IsSyncedCode() or Spring.GetModOptions().jwfixture~="strider" then return false end

local id, sensors, before
local previous, swings = {}, {0,0,0}
local frames, unsupported, slide, depth, travel, rotation = 0,0,0,0,0,0
local lastX,lastZ,lastHeading
local ground = Spring.GetGroundHeight
local function sample(frame)
    local x,y,z=Spring.GetUnitPosition(id)
    local heading=Spring.GetUnitHeading(id)
    if lastX then
        travel=travel+math.sqrt((x-lastX)^2+(z-lastZ)^2)
        rotation=rotation+math.abs((heading-lastHeading+32768)%65536-32768)
    end
    lastX,lastZ,lastHeading=x,z,heading
    local supports=0
    for i=1,3 do
        local px,py,pz=Spring.GetUnitPiecePosDir(id,sensors[i])
        local h=py-ground(px,pz)
        assert(h==h and h<1000 and h> -1000,"non-finite Strider contact")
        depth=math.max(depth,-h)
        if math.abs(h)<0.08 then
            supports=supports+1
            local old=previous[i]
            if old then slide=math.max(slide,math.sqrt((px-old.x)^2+(pz-old.z)^2)) end
            previous[i]={x=px,z=pz}
        else
            previous[i]=nil
            if h>2 then swings[i]=swings[i]+1 end
        end
        if frame==70 or frame==180 or frame==365 or frame==558 or frame==605 then
            Spring.Echo("TRIPOD_TIP",frame,i,px,py,pz,h,x,y,z,heading)
        end
    end
    if supports<2 then unsupported=unsupported+1 end
    frames=frames+1
end

function gadget:GameFrame(f)
    if f==30 then
        id=Spring.CreateUnit("cstrider",2400,ground(2400,1200),1200,0,0)
        local pieces=Spring.GetUnitPieceMap(id)
        sensors={pieces.Sens1,pieces.Sens2,pieces.Sens3}
        Spring.GiveOrderToUnit(id,CMD.FIRE_STATE,{0},{})
    elseif f==75 then
        Spring.GiveOrderToUnit(id,CMD.MOVE,{2400,ground(2400,1670),1670},{})
    elseif f==235 then
        Spring.GiveOrderToUnit(id,CMD.MOVE,{2920,ground(2920,1420),1420},{})
    elseif f==425 then
        Spring.GiveOrderToUnit(id,CMD.STOP,{},{})
    elseif f==560 then
        local px,py,pz=Spring.GetUnitPiecePosDir(id,sensors[1])
        before=py
        Spring.AdjustHeightMap(px-18,pz-18,px+18,pz+18,7)
    elseif f==605 then
        local px,py,pz=Spring.GetUnitPiecePosDir(id,sensors[1])
        Spring.Echo("TRIPOD_RISE",py-before,py-ground(px,pz))
    elseif f==620 then
        local x,y,z=Spring.GetUnitPosition(id)
        Spring.GiveOrderToUnit(id,CMD.MOVE,{x-310,y,z+80},{})
    elseif f==735 then
        Spring.GiveOrderToUnit(id,CMD.STOP,{},{})
    elseif f==810 then
        Spring.Echo("TRIPOD_RESULT",frames,unsupported,slide,depth,travel,rotation,swings[1],swings[2],swings[3])
        Spring.DestroyUnit(id,false,false)
    elseif f==950 then
        Spring.Echo("TRIPOD_GONE",not Spring.ValidUnitID(id))
    end
    -- Allow an idle update after the test raises the ground under a leg.
    if f>=65 and f<810 and (f<560 or f>=564) then sample(f) end
end
