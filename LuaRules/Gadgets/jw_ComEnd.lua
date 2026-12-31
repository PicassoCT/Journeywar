-- Original ComEnder rules by Picasso, GPL v2 or later.
function gadget:GetInfo()
    return {name="jw_ComEnder",desc="Resolve suit deaths and reserve lives",layer=16,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end
local suit,abyss=UnitDefNames.ccomender.id,UnitDefNames.jabyss.id
local bonus=1/VFS.Include("gamedata/comender.lua").killsPerRank
local opt=Spring.GetModOptions().gameofthrones
local inherit=opt=="1" or opt==1 or opt==true
GG.ComEnders=GG.ComEnders or {}
GG.SuitRanks=GG.SuitRanks or {}
local pending={}
GG.SuitReturns=pending

local function defeat(team,killer)
    if inherit and killer and killer~=Spring.GetGaiaTeamID() and not Spring.AreTeamsAllied(team,killer) then
        for _,id in ipairs(Spring.GetTeamUnits(team)) do
            if Spring.GetUnitIsDead(id)==false then Spring.TransferUnit(id,killer,false) end
        end
    end
    Spring.KillTeam(team)
end
function gadget:UnitGiven(id,def,team,old)
    if def~=suit then return end
    if old and GG.ComEnders[old]==id then GG.ComEnders[old]=nil end
    GG.ComEnders[team]=id
end
function gadget:UnitDestroyed(id,def,team,attacker,attDef,killer)
    -- Native XP for a light infantry kill can be around 0.01. Award
    -- suit progression only for a finished hostile mobile combatant.
    if attDef==suit and killer and attacker and Spring.GetUnitIsDead(attacker)==false
        and team~=Spring.GetGaiaTeamID() and not Spring.AreTeamsAllied(team,killer) then
        local victim=UnitDefs[def]
        if victim.canMove and victim.speed>0 and #victim.weapons>0 and not victim.isBuilder
            and not Spring.GetUnitIsBeingBuilt(id) then
            Spring.SetUnitExperience(attacker,Spring.GetUnitExperience(attacker)+bonus)
        end
    end
    if def==abyss then defeat(team,killer); return end
    if def~=suit then return end
    local saved=GG.SuitRanks[id]
    GG.SuitRanks[id]=nil
    if GG.ComEnders[team]==id then GG.ComEnders[team]=nil end
    if saved and saved.LAZARUS>0 then
        saved.LAZARUS=saved.LAZARUS-1
        pending[team]={ranks=saved,due=Spring.GetGameFrame()+90,killer=killer}
    else
        defeat(team,killer)
    end
end
-- Try unoccupied ground around the start. The first factory is often
-- directly east of the Citadell, exactly where the old return point was.
local function returnSuit(team,attempt)
    local x,_,z=Spring.GetTeamStartPosition(team)
    local center=math.atan2(Game.mapSizeZ/2-z,Game.mapSizeX/2-x)
    local best
    for i=0,15 do
        local angle=center+(i+attempt)*math.pi/4
        local r=(i<8 and 224 or 336)+16*attempt
        local px,pz=x+math.cos(angle)*r,z+math.sin(angle)*r
        if px>48 and px<Game.mapSizeX-48 and pz>48 and pz<Game.mapSizeZ-48 then
            local py=Spring.GetGroundHeight(px,pz)
            if py>=0 and #Spring.GetUnitsInCylinder(px,pz,80)==0 and
                Spring.TestMoveOrder(suit,px,py,pz,0,0,0,true,true,true) then
                -- Prefer level ground with a clear approach toward the map.
                local score=math.cos(angle-center)*10
                for _,d in ipairs({0,math.pi/2,math.pi,3*math.pi/2}) do
                    local height=Spring.GetGroundHeight(px+40*math.cos(d),pz+40*math.sin(d))
                    score=score-math.abs(height-py)
                end
                if not best or score>best.score then best={score=score,x=px,y=py,z=pz} end
            end
        end
    end
    if best then
        local id=Spring.CreateUnit("ccomender",best.x,best.y,best.z,0,team)
        return id,best.x,best.y,best.z
    end
end
function gadget:GameFrame(f)
    if not next(pending) then return end
    for team,job in pairs(pending) do
        if select(3,Spring.GetTeamInfo(team)) or GG.ComEnders[team] then
            pending[team]=nil
        elseif f>=job.due and (f-job.due)%30==0 then
            local id,px,py,pz=returnSuit(team,(f-job.due)/30)
            if id then
                pending[team]=nil
                local env=Spring.UnitScript.GetScriptEnv(id)
                Spring.UnitScript.CallAsUnit(id,env.restoreSuit,job.ranks)
                Spring.SpawnCEG("cchainlightning",px,py+20,pz,0,1,0)
            elseif f>=job.due+210 then
                pending[team]=nil
                defeat(team,job.killer)
            end
        end
    end
end
