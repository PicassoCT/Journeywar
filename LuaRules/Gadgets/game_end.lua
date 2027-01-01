-- Journeywar victory rules, derived from Andrea Piras' Game End (GPL v2+).
function gadget:GetInfo()
    return {name="Game End",desc="Resolve surviving alliances",layer=0,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end
local opt = Spring.GetModOptions()
local mode = opt.teamdeathmode or "teamzerounits"
local gaia = Spring.GetGaiaTeamID()
local teams = {}
local shared = tonumber(opt.shareddynamicalliancevictory)==1
local finished = false
local effects = {ccittadeldecal=true,cbuildanimation=true,jbuildanim=true,
    jscrapheap=true,jscrapheap_tree=true,gcscrapheap=true,gcscrapheappeace=true,gdecjscrapheap=true,
    triggerzone=true,actionzone=true,reservoirzone=true,contrainpillar=true,blooddecalfactory=true,jbeanstalkplate=true,jtrafactory=true,
    jtrafactory2=true,jtransportedeggstack=true}

function gadget:Initialize()
    if mode=="none" then gadgetHandler:RemoveGadget(); return end
    for _,team in ipairs(Spring.GetTeamList()) do
        if team~=gaia then teams[#teams+1]=team end
    end
end

local function hasUnits(team)
    if GG.SuitReturns and GG.SuitReturns[team] then return true end
    local ids=Spring.GetTeamUnits(team)
    for _,id in ipairs(ids) do
        local def=UnitDefs[Spring.GetUnitDefID(id)]
        if def and not effects[def.name] and not def.name:find("decal",1,true) then return true end
    end
    return false
end

local function allied(a,b)
    return Spring.AreTeamsAllied(a,b) and Spring.AreTeamsAllied(b,a)
end

-- Re-read ownership after captures, transfers, morphs and script reloads.
-- Two consecutive empty checks give deferred spawn queues a frame to run.
local empty={}
function gadget:GameFrame(frame)
    if finished or frame<30 or frame%30~=0 or #teams<2 then return end
    local living,active={},{}
    for _,team in ipairs(teams) do
        local _,leader,dead,ai,_,ally=Spring.GetTeamInfo(team)
        if not dead then
            if leader<0 and not ai then
                Spring.KillTeam(team)
            else
                local occupied=hasUnits(team)
                living[#living+1]={team=team,ally=ally,occupied=occupied}
                if occupied then active[ally]=true end
            end
        end
    end
    local survivors,winners,seen={},{},{}
    for _,entry in ipairs(living) do
        local team,ally=entry.team,entry.ally
        if entry.occupied or (mode=="allyzerounits" and active[ally]) then
            empty[team]=nil
        elseif empty[team] then
            Spring.KillTeam(team)
        else
            empty[team]=true
        end
        if not select(3,Spring.GetTeamInfo(team)) then
            survivors[#survivors+1]=team
            if not seen[ally] then
                winners[#winners+1]=ally
                seen[ally]=true
            end
        end
    end
    if #winners>1 then
        if not shared then return end
        for i,a in ipairs(survivors) do
            for j=1,i-1 do
                if not allied(a,survivors[j]) then return end
            end
        end
    end
    finished=true
    Spring.GameOver(winners)
end

function gadget:GameOver(winners)
    finished=true
    for _,ally in ipairs(winners or {}) do
        for _,team in ipairs(Spring.GetTeamList(ally)) do
            local _,_,dead,_,side=Spring.GetTeamInfo(team)
            if not dead and team~=gaia then
                if side=="centrail" then GG.centrailWon=true end
                for _,id in ipairs(Spring.GetTeamUnits(team)) do
                    local name=UnitDefs[Spring.GetUnitDefID(id)].name
                    if name=="jmovingfac1" or name=="jmovingeggstack" then
                        local env=Spring.UnitScript.GetScriptEnv(id)
                        if env and env.launchBuilding then Spring.UnitScript.CallAsUnit(id,env.launchBuilding,1000) end
                    end
                end
            end
        end
    end
end
