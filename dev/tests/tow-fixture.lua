function gadget:GetInfo()
    return {name="Salvage and contact checks",layer=101,enabled=true}
end
if not gadgetHandler:IsSyncedCode() or Spring.GetModOptions().jwfixture~="tow" then return false end

local ground=Spring.GetGroundHeight
local function spawn(name,x,z,team)
    return assert(Spring.CreateUnit(name,x,ground(x,z),z,0,team))
end
local function order(id,cmd,params)
    Spring.GiveOrderToUnit(id,cmd,params,{})
end

local truck,body,plant,strider,foot,car
local loaded,delivered,released,consumed,releaseFrame
local onCable,peak,nearPlant,low,high,initialZ,drift=0,0,0
local worst,travel,minSpeed=0,0,75

local function roof(height)
    local x,y,z=Spring.GetUnitPiecePosDir(strider,foot)
    if not car then
        car=spawn("gcar",x,z,0)
        Spring.MoveCtrl.Enable(car)
        Spring.MoveCtrl.SetPosition(car,x,ground(x,z),z)
    end
    local _,_,_,_,mid=Spring.GetUnitPosition(car,true)
    Spring.SetUnitCollisionVolumeData(car,20,height,28,0,ground(x,z)+height/2-mid,0,2,1,1)
end

function gadget:UnitDestroyed(id)
    if id==body and delivered then consumed=true end
end

function gadget:GameFrame(f)
    if f==10 then
        local h=math.max(45,ground(2400,1024))
        Spring.SetHeightMapFunc(function()
            for x=2224,2576,8 do
                for z=768,2048,8 do
                    local delta=z-1024
                    local grade=0.075*math.min(100,delta)+3*math.sin(math.max(0,delta-100)/50)
                    Spring.SetHeightMap(x,z,h+grade)
                end
            end
        end)
    elseif f==30 then
        truck=spawn("csniper",2400,1024,0)
        body=spawn("gjbigbiowaste",2400,888,Spring.GetGaiaTeamID())
        plant=spawn("cbbind",2400,1840,0)
        strider=spawn("cstrider",3000,1200,0)
        foot=Spring.GetUnitPieceMap(strider).Sens1
        order(truck,CMD.FIRE_STATE,{0})
        order(strider,CMD.FIRE_STATE,{0})
    elseif f==50 then
        order(truck,CMD.LOAD_UNITS,{body})
    elseif f==85 then
        roof(20)
    elseif f==105 or f==135 then
        local x,y,z=Spring.GetUnitPiecePosDir(strider,foot)
        if f==105 then low=y-ground(x,z); roof(55)
        else high=y-ground(x,z); Spring.DestroyUnit(car,false,true) end
    elseif f==390 then
        drift=initialZ and initialZ-select(3,Spring.GetUnitPosition(truck))
        order(truck,CMD.MOVE,{2400,ground(2400,1650),1650})
    elseif f==890 then
        order(truck,CMD.UNLOAD_UNITS,{2400,ground(2400,1570),1570,60})
    elseif f==4150 then
        assert(loaded and onCable>200 and peak>0 and minSpeed<74,"no sustained tow force")
        assert(drift and drift>0.01 and drift<30,"no bounded downhill slip")
        assert(travel>420 and worst<6,"failed ground following")
        assert(nearPlant>90 and released and delivered and consumed,"delivery incomplete")
        assert(not GG.jwSalvageClaims[body],"stale reservation")
        assert(math.abs(Spring.GetUnitMoveTypeData(truck).maxSpeed-75)<0.05,"drive limit not restored")
        assert(math.abs(low-20)<1 and math.abs(high)<1,"low/high obstacle mismatch")
        Spring.Echo("TOW_PASS",onCable,peak,drift,worst,travel,minSpeed,low,high,releaseFrame)
    end
    if not truck or consumed then return end
    local carrier=Spring.GetUnitTransporter(body)
    if carrier==truck then
        local _,_,tz=Spring.GetUnitPosition(truck)
        local x,y,z=Spring.GetUnitPosition(body)
        initialZ=initialZ or tz
        onCable=onCable+1
        loaded=true
        minSpeed=math.min(minSpeed,Spring.GetUnitMoveTypeData(truck).maxSpeed)
        peak=math.max(peak,Spring.GetUnitRulesParam(truck,"jw_tow") or 0)
        if onCable>2 then worst=math.max(worst,math.abs(y-ground(x,z))) end
        travel=math.max(travel,z-888)
        if Spring.GetUnitSeparation(body,plant,true)<420 then
            nearPlant=nearPlant+1
            assert(not GG.jwSalvageClaims[body],"claimed a towed load")
        end
    elseif carrier==plant then
        assert(released,"crane stole a load")
        delivered=true
    elseif loaded and not released then
        released=true
        releaseFrame=f
        assert(f>=890,"cable broke on route")
    end
end
