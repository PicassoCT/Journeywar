include "createCorpse.lua"
include "lib_OS.lua"
include "lib_UnitScript.lua"
include "lib_Animation.lua"

include "lib_Build.lua"

local rotator = piece "rotator"
local lightning = piece "bbindyaga0"
local crane = piece "bbindcrane"
flare = piece "flare02"

local raft1 = piece "raft1"
local drum = piece "drum"
local cut1 = piece "cut1"
local cut2 = piece "cut2"
local cut5 = piece "cut5"
local cut4 = piece "cut4"
local cut3 = piece "cut3"
local raft2 = piece "raft2"
local Holder1 = piece "Holder1"
local Holder2 = piece "Holder2"
local attaemit = piece "attaemit"
local attachpoint = piece "attachpoint"
local drumemit = piece "drumemit"
local hax1 = piece "hax1"
local hax2 = piece "hax2"
local hax3 = piece "hax3"
local hax4 = piece "hax4"
local fireemit1 = piece "fireemit1"
local fireemit2 = piece "fireemit2"

local ralleypoint = piece "ralleypoint"
local center = piece "center"
local cut1e1 = piece "cut1e1"
local cut2e1 = piece "cut2e1"
local cut3e1 = piece "cut3e1"
local cut4e1 = piece "cut4e1"
local cut5e1 = piece "cut5e1"
local cut5e2 = piece "cut5e2"

local SIG_FIRE = 1
local SIG_CRANE = 2
local SIG_SOUND = 4
local SIG_MACHINE = 8
local SIG_ANIM = 16
local SIG_HAUL = 32
local INDUSTRY_RANGE = 420
sparkEmitters = {}
for i = 1, 4, 1 do
    sparkEmitters[i] = {}
    piecename = "sparkemit" .. i
    sparkEmitters[i] = piece(piecename)
end
-- Leave the two pipe joints at the original fixed angles.
local function arrangePipes()
    local pipes={}
    for index=1,105 do
        local p=piece("Pipe0"..index)
        pipes[index]=p
        if index==85 then
            Turn(p,y_axis,math.pi/2)
        elseif index~=41 then
            Turn(p,x_axis,math.random(-3,3)*math.pi/2)
            Turn(p,y_axis,math.random(-3,3)*math.pi/2)
            Turn(p,z_axis,math.random(-3,3)*math.pi/2)
        end
    end
    local tanks=getPieceTableByNameGroups(false,true).tank or {}
    resetT(tanks)
    hideT(tanks)
    for _,tank in ipairs(tanks) do
        movePieceToPieceNoReset(unitID,tank,pipes[math.random(25,105)],0)
        turnPieceRandDirStep(tank,0,90)
        if maRa() then Show(tank) end
    end
end

function moveDrumEmit()
    while (true) do
        rando = math.random(200, 400)
        Sleep(rando)
        dest = math.random(-44, 0)
        Move(drumemit, x_axis, dest, 0)
    end
end

fireemitters = {}
for i = 1, 3, 1 do
    fireemitters[i] = {}
    piecename = "smallfireemit" .. i
    fireemitters[i] = piece(piecename)
end

local SIG_FACTORY = 64
local building,grinding,animating=false,false,false
local Rig = VFS.Include("scripts/tow_rig.lua")
local cargoLifter = piece("cargoLifter")
local salvage = getRecycleableUnitTypeTable()
local rewards = getRewardTable()
local pending,processing
GG.jwSalvageClaims = GG.jwSalvageClaims or {}
local claims = GG.jwSalvageClaims

local function owns(job)
    return claims[job.id]==job and doesUnitExistAlive(job.id)
        and Spring.GetUnitDefID(job.id)==job.def
end

local function held(job)
    return owns(job) and Spring.GetUnitTransporter(job.id)==unitID
end

local function release(job)
    if not job or claims[job.id]~=job then return end
    if held(job) then Spring.UnitDetach(job.id) end
    claims[job.id]=nil
end

function script.Killed(recentDamage, _)
    release(pending)
    release(processing)
    Explode(rotator, SFX.SHATTER)
    Explode(crane, SFX.FIRE)
    createCorpseCBuilding(unitID, recentDamage)
    return 1
end

Spring.SetUnitNanoPieces(unitID, { flare })



function idle()
    counter = 1
    howHigh = math.random(20, 100)

    while (true) do
        Sleep(65)
        counter = counter + 1
        EmitSfx(fireemit1, 1028) --vortflames
        EmitSfx(fireemit1, 1026) --glowsmoke
        EmitSfx(fireemit1, 1024) --blacksmoke
        EmitSfx(fireemit2, 1028) --vortflames
        EmitSfx(fireemit2, 1026) --
        EmitSfx(fireemit2, 1024) --


        for i = 1, 3, 1 do
            EmitSfx(fireemit1, 1028)

            EmitSfx(fireemitters[i], 1028) --glowsmoke
        end

        if counter == howHigh then
            howHigh = math.random(20, 100)
            counter = 0
            naptime = 70 * howHigh
            dice = math.random(0, 1)
            if dice == 1 then
                StartThread(constFlame, math.ceil(naptime / 25))
            end
            Sleep(naptime)
            if math.random(0, 1) == 1 then
                EmitSfx(fireemit2, 1032)
            end
            for ni = 1, 15, 1 do
                EmitSfx(fireemit2, 1025)
                EmitSfx(fireemit2, 1025)
                Sleep(50)
            end

            dice = math.random(0, 1)
            if math.random(0, 1) == 1 then
                EmitSfx(fireemit2, 1032)
            end
            if dice == 1 then
                StartThread(constFlame, 18)
            end
            Sleep(450)
        end
    end
end

function emitsparks()
    for xi = 1, 4, 1 do
        EmitSfx(sparkEmitters[xi], 1027)
    end
end

function constfire()
    SetSignalMask(SIG_FIRE)
    while (true) do
        Sleep(50)
        EmitSfx(fireemit1, 1028) --vortflames

        EmitSfx(fireemit2, 1028) --vortflames
    end
end

function citizencrane()
    SetSignalMask(SIG_CRANE)
    while (true) do
        Turn(crane, y_axis, math.rad(75), 0.5)
        WaitForTurn(crane, y_axis)
        Turn(crane, y_axis, math.rad(-75), 0.5)
        WaitForTurn(crane, y_axis)
        Turn(crane, y_axis, math.rad(60), 0.5)
        WaitForTurn(crane, y_axis)
        Sleep(200)
    end
end

local function reserve(id)
    if id==unitID or not doesUnitExistAlive(id) or isTransported(id) then return end
    local def = Spring.GetUnitDefID(id)
    if not salvage[def] then return end
    local old = claims[id]
    if old and doesUnitExistAlive(old.factory) and Spring.GetUnitDefID(old.factory)==old.factoryDef then return end
    local job = {id=id,def=def,factory=unitID,factoryDef=Spring.GetUnitDefID(unitID)}
    claims[id]=job
    return job
end

function haulers()
    SetSignalMask(SIG_HAUL)
    while (true) do
        Move(raft2, z_axis, 7, 5)
        Move(raft1, z_axis, 0, 5)
        WaitForMove(raft1, z_axis)
        WaitForMove(raft2, z_axis)
        Move(raft1, z_axis, 7, 5)
        Move(raft2, z_axis, 0, 5)
        WaitForMove(raft2, z_axis)
        WaitForMove(raft1, z_axis)
    end
end

function sound()
    SetSignalMask(SIG_SOUND)
    Spring.PlaySoundFile("sounds/cbbind/bbindbuzzsawbeg.wav", 0.3)
    Sleep(3000)
    while (true) do

        Spring.PlaySoundFile("sounds/cbbind/bbindbuzzsawmid.wav", 0.3)
        Spring.PlaySoundFile("sounds/cbbind/drum.wav", 0.3)

        Sleep(2800)
    end
end

function maschineLoop()
    SetSignalMask(SIG_MACHINE)
    StartThread(sound)
    Spin(drum, x_axis, math.rad(-42), 0.02)
    Spin(cut1, x_axis, math.rad(242), 0.02)
    Spin(cut2, x_axis, math.rad(243), 0.02)
    Spin(cut5, x_axis, math.rad(443), 0.02)
    Spin(cut4, y_axis, math.rad(443), 0.02)
    Spin(cut3, y_axis, math.rad(643), 0.02)
    Turn(Holder2, y_axis, math.rad(93), 2.7)
    Turn(Holder1, y_axis, math.rad(-95), 2.7)
    WaitForTurn(Holder2, y_axis)
    Turn(Holder1, y_axis, math.rad(-90), 1.7)
    Turn(Holder2, y_axis, math.rad(90), 0.7)
    while (true) do
        Speed = math.random(3, 5)
        x_dice = math.random(-5, 5)
        WaitForMove(Holder2, z_axis)
        WaitForMove(Holder1, z_axis)
        Move(Holder2, z_axis, 0, Speed)
        Move(Holder1, z_axis, 0, Speed * 2)
        WaitForMove(Holder2, z_axis)
        WaitForMove(Holder1, z_axis)
        Turn(Holder1, x_axis, math.rad(x_dice), 0.2)
        Hold1Move2 = math.random(-36, 27)
        Speed = math.random(3, 5)

        Turn(Holder2, x_axis, math.rad(x_dice), 0.2)
        x_dice = math.random(-5, 5)
        if Hold1Move2 < -6 then
            Turn(Holder2, x_axis, math.rad(-5), 0.2)
        end
        Move(Holder2, z_axis, Hold1Move2, Speed)
        Hold1Move1 = math.random(-31, 97)
        Move(Holder1, z_axis, Hold1Move1, 2 * Speed)
    end
end

function factorysound()
    SetSignalMask(SIG_FACTORY)
    while (true) do
        Spring.PlaySoundFile("sounds/cbbind/factory17_5sec.wav")
        Sleep(17500)
    end
end

function maschineShutDown()
    Signal(SIG_MACHINE)

    Spring.PlaySoundFile("sounds/cbbind/bbindbuzzsawend.wav")
    StopSpin(drum, x_axis, 0.02)
    StopSpin(cut1, x_axis, 0.02)
    StopSpin(cut2, x_axis, 0.02)
    StopSpin(cut5, x_axis, 0.02)
    StopSpin(cut4, y_axis, 0.02)
    StopSpin(cut3, y_axis, 0.02)
    Turn(Holder1, y_axis, math.rad(0), 0.5)
    Turn(Holder1, x_axis, math.rad(0), 0.5)
    Move(Holder1, y_axis, 0, 0.5)
    Move(Holder1, x_axis, 0, 0.5)
    Move(Holder1, z_axis, 0, 0.5)
    Turn(Holder2, y_axis, math.rad(0), 0.5)
    Turn(Holder2, x_axis, math.rad(0), 0.5)
    Move(Holder2, y_axis, 0, 0.5)
    Move(Holder2, x_axis, 0, 0.5)
    Move(Holder2, z_axis, 0, 0.5)
    Sleep(3000)
end

function emitStuff(piecename, Time, boolIsBio)
    Time = math.ceil(Time / 50)
    if boolIsBio == true then
        for i = 1, math.ceil(Time / 50), 1 do
            EmitSfx(piecename, 1029)
            Sleep(50)
        end

    else

        for i = 1, math.ceil(Time / 50), 1 do
            EmitSfx(piecename, 1030)
            Sleep(50)
        end
    end
end

function bladeCatcher(boolIsBio)
    local distanceToBlades = 150
    local x, _, z = Spring.GetUnitPiecePosDir(unitID, attachpoint)
    local x1, _, z1 = Spring.GetUnitPiecePosDir(unitID, Holder1)
    local x2, _, z2 = Spring.GetUnitPiecePosDir(unitID, Holder2)
    local dist1 = math.sqrt((x-x1)^2+(z-z1)^2)
    local dist2 = math.sqrt((x-x2)^2+(z-z2)^2)

    if dist1 <= distanceToBlades then
        emitStuff(cut4e1, 1000, boolIsBio)
    end
    if dist2 <= distanceToBlades then
        emitStuff(cut3e1, 1000, boolIsBio)
    end
end

-- Only a load still attached to this belt earns the original half payout.
local function consume(job)
    if not held(job) then return end
    local team = Spring.GetUnitTeam(unitID)
    local reward = rewards[job.def]
    Spring.UnitDetach(job.id)
    Spring.DestroyUnit(job.id,false,true)
    if reward then
        Spring.AddTeamResource(team,"metal",math.ceil((reward.mreward or 0)/2))
        Spring.AddTeamResource(team,"energy",math.ceil((reward.ereward or 0)/2))
    end
end

local function grind(boolIsBio, job)
    Spring.PlaySoundFile("sounds/cbbind/grind.wav")

    Move(attachpoint, y_axis, -72, 4.72)


    while held(job) and Spring.UnitScript.IsInMove(attachpoint,y_axis) do

        if boolIsBio == true then
            EmitSfx(attaemit, 1029)
            EmitSfx(hax1, 1029)
            EmitSfx(hax2, 1029)
            EmitSfx(hax3, 1029)
            EmitSfx(hax4, 1029)
            Sleep(10)
            EmitSfx(hax1, 1029)
            EmitSfx(hax2, 1029)
            EmitSfx(hax3, 1029)
            EmitSfx(hax4, 1029)
        else
            EmitSfx(attaemit, 1031)
            EmitSfx(hax1, 1031)
            EmitSfx(hax2, 1031)
            EmitSfx(hax3, 1031)
            EmitSfx(hax4, 1031)
            EmitSfx(attaemit, 1031)
            Sleep(10)
            EmitSfx(hax1, 1031)
            EmitSfx(hax2, 1031)
            EmitSfx(hax3, 1031)
            EmitSfx(hax4, 1031)
            EmitSfx(attaemit, 1031)
            EmitSfx(attaemit, 1030)
        end
        Sleep(250)
    end
    if not held(job) then return end
    for i = 1, 15, 1 do
        if boolIsBio == true then
            EmitSfx(attaemit, 1029)
        else
            EmitSfx(attaemit, 1030)
        end
        Sleep(50)
    end

    consume(job)
end

local function buildanimOverhead()
    SetSignalMask(SIG_ANIM)
    local phase=1
    while true do phase=buildanim(phase) end
end

-- Construction and the grinder share a crane, sound loop and warning lights.
-- Start each once and keep it alive until both jobs have stopped.
local function updateFactory()
    local on=building or grinding
    if animating==on then return end
    animating=on
    if on then
        Show(rotator)
        Spin(rotator,y_axis,math.rad(45),5)
        StartThread(factorysound)
        StartThread(citizencrane)
        StartThread(buildanimOverhead)
    else
        Signal(SIG_FACTORY+SIG_CRANE+SIG_ANIM)
        StopSpin(rotator,y_axis,5)
        Hide(rotator)
        Hide(lightning)
    end
end

function firstStageEmitParticles(boolIsBio)

    if boolIsBio == true then
        EmitSfx(attaemit, 1029)
        EmitSfx(drumemit, 1029)
        EmitSfx(cut2e1, 1029)
        EmitSfx(cut1e1, 1029)
        rand = math.random(10, 15)
        Sleep(rand)
        EmitSfx(attaemit, 1029)
        EmitSfx(drumemit, 1029)
        EmitSfx(cut2e1, 1029)
        EmitSfx(cut1e1, 1029)
        rand = math.random(10, 15)
        Sleep(rand)
    else
        EmitSfx(attaemit, 1030)
        EmitSfx(drumemit, 1030)
        EmitSfx(cut2e1, 1030)
        EmitSfx(cut1e1, 1030)
        rand = math.random(10, 15)
        Sleep(rand)
        EmitSfx(attaemit, 1030)
        EmitSfx(drumemit, 1030)
        EmitSfx(cut2e1, 1030)
        EmitSfx(cut1e1, 1030)
        rand = math.random(10, 15)
        Sleep(rand)
    end
end

function secondStageEmitParticles(boolIsBio)
    if boolIsBio == true then
        EmitSfx(attaemit, 1029)
        EmitSfx(attaemit, 1029)

        EmitSfx(cut5e1, 1029)
        EmitSfx(cut5e1, 1029)
        Sleep(15)
        EmitSfx(attaemit, 1029)
        EmitSfx(attaemit, 1029)
        EmitSfx(cut5e2, 1029)
        EmitSfx(cut5e2, 1029)
    else
        EmitSfx(attaemit, 1030)
        EmitSfx(cut5e1, 1030)
        EmitSfx(cut5e2, 1030)
        Sleep(15)
        EmitSfx(attaemit, 1030)
        EmitSfx(cut5e1, 1030)
        EmitSfx(cut5e2, 1030)
    end
end

local function beltStage(job,z,bio,emit)
    Move(attachpoint,z_axis,z,3.5)
    local nextSound=Spring.GetGameFrame()+45
    while Spring.UnitScript.IsInMove(attachpoint,z_axis) do
        if not held(job) then return false end
        local frame=Spring.GetGameFrame()
        if emit and frame>=nextSound then
            local sample = bio and (math.random(2)==1 and "bbindflesh" or "bbindflesh2") or "bbindmetal"
            Spring.PlaySoundFile("sounds/cbbind/"..sample..".wav")
            nextSound=frame+75
        end
        if emit then emit(bio) end
        Sleep(66)
    end
    return held(job)
end

local function runBelt(job)
    local name=UnitDefs[job.def].name
    local bio=name~="gcvehiccorpse" and name~="gcvehiccorpsemini"
    grinding=true
    updateFactory()
    StartThread(haulers)
    StartThread(maschineLoop)
    Spin(hax1,z_axis,math.rad(690),0.01)
    Spin(hax4,z_axis,math.rad(390),0.05)
    Spin(hax2,z_axis,math.rad(-690),0.01)
    Spin(hax3,z_axis,math.rad(-390),0.05)
    if beltStage(job,27,bio) and beltStage(job,66,bio,firstStageEmitParticles)
        and beltStage(job,118,bio,bladeCatcher) and beltStage(job,172,bio,secondStageEmitParticles)
        and beltStage(job,182,bio) then
        grind(bio,job)
    end
    release(job)
    for _,p in ipairs({hax1,hax2,hax3,hax4}) do StopSpin(p,z_axis,0.1) end
    Signal(SIG_HAUL+SIG_SOUND)
    grinding=false
    updateFactory()
    maschineShutDown()
    processing=nil
end

local function moveCrane(x,y,z)
    Move(cargoLifter,x_axis,x,100.5)
    Move(cargoLifter,y_axis,y,100.5)
    Move(cargoLifter,z_axis,z,100.5)
    WaitForMove(cargoLifter,x_axis)
    WaitForMove(cargoLifter,y_axis)
    WaitForMove(cargoLifter,z_axis)
end

local function collect(job)
    local id=job.id
    local ox,oy,oz=Spring.GetUnitPosition(unitID)
    local x,y,z=Spring.GetUnitPosition(id)
    local dx,dy,dz=Rig.localVector(Rig.frame(unitID,{}),x-ox,y-oy,z-oz)
    local root=Spring.GetUnitPieceInfo(unitID,piece("bbind")).offset
    local hook=Spring.GetUnitPieceInfo(unitID,cargoLifter).offset
    local belt=Spring.GetUnitPieceInfo(unitID,attachpoint).offset
    dx,dy,dz=dx-root[1]-hook[1],dy-root[2]-hook[2],dz-root[3]-hook[3]
    local clear=math.max(120,dy+100)
    moveCrane(dx,clear,dz)
    moveCrane(dx,dy,dz)
    -- UnitAttach can forcibly transfer cargo. Recheck after the approach
    -- so the crane cannot steal from a sniper that just hooked this load.
    if not owns(job) or isTransported(id) then return false end
    local px,_,pz=Spring.GetUnitPosition(id)
    if (px-x)^2+(pz-z)^2>12^2 or (px-ox)^2+(pz-oz)^2>INDUSTRY_RANGE^2 then return false end
    Spring.UnitAttach(unitID,id,cargoLifter)
    if not held(job) then return false end
    moveCrane(dx,clear,dz)
    local bx,bz=belt[1]-hook[1],belt[3]-hook[3]
    moveCrane(bx,clear,bz)
    while processing and held(job) do Sleep(250) end
    if not held(job) then return false end
    Move(attachpoint,z_axis,0)
    Move(attachpoint,y_axis,0)
    moveCrane(bx,belt[2]-hook[2],bz)
    if not held(job) then return false end
    Spring.UnitAttach(unitID,id,attachpoint)
    return held(job)
end

-- One crane can stage the following delivery while the belt is occupied.
-- Only two claims per factory, with no permanent blacklist of seen IDs.
function recycleProcess()
    Hide(ralleypoint)
    while true do
        if not Spring.GetUnitIsBeingBuilt(unitID) and not Spring.GetUnitIsStunned(unitID) then
            local x,_,z=Spring.GetUnitPosition(unitID)
            for _,id in ipairs(Spring.GetUnitsInCylinder(x,z,INDUSTRY_RANGE)) do
                pending=reserve(id)
                if pending then
                    if collect(pending) then
                        processing=pending
                        StartThread(runBelt,processing)
                    else
                        release(pending)
                    end
                    pending=nil
                    moveCrane(50,100,-60)
                    break
                end
            end
        end
        Sleep(3000)
    end
end

function constFlame(upperLimit)
    for ro = 1, upperLimit, 1 do
        EmitSfx(fireemit2, 1025)
        --	EmitSfx(fireemit2,1029)
        Sleep(25)
        EmitSfx(fireemit1, 1025)
        --	EmitSfx(fireemit1,1029)
    end
    if math.random(0, 1) == 1 then
        EmitSfx(fireemit1, 1032)
        EmitSfx(fireemit2, 1032)
    end
end

function buildanim(modulator)

    modulator = modulator + 1

    if modulator == 3 then
        modulator = 1
        dice = math.random(1, 3)
        upperLimit = math.random(12, 35)
        if dice == 1 then
            for ro = 1, upperLimit, 1 do
                EmitSfx(fireemit1, 1025)
                --	EmitSfx(fireemit1,1029)
                Sleep(25)
            end
        elseif dice == 2 then
            for ro = 1, upperLimit, 1 do
                EmitSfx(fireemit2, 1025)
                --		EmitSfx(fireemit2,1029)
                Sleep(25)
            end

        else
            for ro = 1, upperLimit, 1 do
                EmitSfx(fireemit2, 1025)
                --	EmitSfx(fireemit2,1029)
                Sleep(25)
                EmitSfx(fireemit1, 1025)
                --	EmitSfx(fireemit1,1029)
            end
        end
    end
    Spring.UnitScript.Show(lightning)
    Sleep(250)
    Spring.UnitScript.Show(lightning)
    Sleep(150)
    Spring.UnitScript.Hide(lightning)



    Spring.UnitScript.Show(lightning)
    Sleep(50)
    Spring.UnitScript.Show(lightning)
    emitsparks()

    Sleep(150)
    Spring.UnitScript.Hide(lightning)
    Sleep(600)
    Spring.UnitScript.Show(lightning)
    emitsparks()
    Sleep(70)
    Spring.UnitScript.Hide(lightning)
    Sleep(100)

    Spring.UnitScript.Show(lightning)
    Sleep(50)
    emitsparks()
    Spring.UnitScript.Show(lightning)
    Sleep(50)
    Spring.UnitScript.Hide(lightning)
    Sleep(600)
    Spring.UnitScript.Show(lightning)
    Sleep(50)
    emitsparks()
    Spring.UnitScript.Hide(lightning)
    Sleep(100)
    Spring.UnitScript.Show(lightning)
    Sleep(50)
    Spring.UnitScript.Hide(lightning)
    Sleep(100)

    Spring.UnitScript.Show(lightning)
    Sleep(50)
    Spring.UnitScript.Show(lightning)
    Sleep(50)
    Spring.UnitScript.Hide(lightning)
    Sleep(50)
    Spring.UnitScript.Show(lightning)
    Sleep(50)
    Spring.UnitScript.Hide(lightning)
    Sleep(600)
    Spring.UnitScript.Show(lightning)
    Sleep(50)
    Spring.UnitScript.Hide(lightning)
    Sleep(100)
    Spring.UnitScript.Show(lightning)
    Sleep(50)
    emitsparks()
    Sleep(120)
    Spring.UnitScript.Hide(lightning)


    sleeptime = math.random(200, 400)
    Sleep(sleeptime)


    return modulator
end

function script.StartBuilding()
    if not building then StartThread(constfire) end
    building=true
    SetUnitValue(COB.INBUILDSTANCE,1)
    updateFactory()
end

function script.StopBuilding()
    building=false
    Signal(SIG_FIRE)
    SetUnitValue(COB.INBUILDSTANCE,0)
    updateFactory()
end

function script.Create()
    arrangePipes()
    StartThread(moveDrumEmit)
    local _,_,_,x,y,z=Spring.GetUnitPosition(unitID,true)
    local teamID=Spring.GetUnitTeam(unitID)
    if GG.UnitsToSpawn then
        GG.UnitsToSpawn:PushCreateUnit("cbuildanimation",x,y,z,0,teamID)
    end
    Hide(flare)
    Hide(lightning)
    Hide(rotator)
    StartThread(recycleProcess)
    StartThread(idle)
end
