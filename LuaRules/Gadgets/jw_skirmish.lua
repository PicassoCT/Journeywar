function gadget:GetInfo()
    return {name="Border skirmish",desc="Optional combat victory and test records",layer=90,enabled=true}
end
if not gadgetHandler:IsSyncedCode() then return false end
local opt=Spring.GetModOptions()
local goal=tonumber(opt.jwattrition) or 0
local logging=tonumber(opt.jwframes)
local points,fielded,losses,complete={},{},{},{}
local ended=false

local function soldier(def)
    local u=UnitDefs[def]
    return u and u.canMove and u.speed>0 and #u.weapons>0 and not u.isBuilder
end

function gadget:Initialize()
    if goal<=0 and not logging then gadgetHandler:RemoveGadget(); return end
    for _,id in ipairs(Spring.GetAllUnits()) do
        local def=Spring.GetUnitDefID(id)
        if soldier(def) and not Spring.GetUnitIsBeingBuilt(id) then complete[id]=true end
    end
end
function gadget:UnitFinished(id,def,team)
    if not soldier(def) or complete[id] then return end
    complete[id]=true
    fielded[team]=(fielded[team] or 0)+1
end
function gadget:UnitDestroyed(id,def,team,attacker,attDef,killer)
    if ended then return end
    if not complete[id] then return end
    complete[id]=nil
    if not killer or Spring.AreTeamsAllied(team,killer) or killer==Spring.GetGaiaTeamID() or team==Spring.GetGaiaTeamID() then return end
    if logging then Spring.Echo("JW_KILL", Spring.GetGameFrame(),killer,attDef and UnitDefs[attDef].name or "unknown",UnitDefs[def].name) end
    local ally=select(6,Spring.GetTeamInfo(killer))
    losses[team]=(losses[team] or 0)+1
    points[ally]=(points[ally] or 0)+1
    if goal>0 then Spring.SetGameRulesParam("jw_score_"..ally,points[ally]) end
end
function gadget:GameFrame(f)
    if ended then return end
    if logging and (f%900==0 or f==30) then
        for _,t in ipairs(Spring.GetTeamList()) do
            if t~=Spring.GetGaiaTeamID() then
                local _,_,_,_,side,ally=Spring.GetTeamInfo(t)
                Spring.Echo("JW_STATS",f,t,side,fielded[t] or 0,losses[t] or 0,points[ally] or 0)
            end
        end
    end
    if goal>0 then
        local winners={}
        for ally,value in pairs(points) do if value>=goal then winners[#winners+1]=ally end end
        if #winners>0 then
            ended=true
            Spring.GameOver(#winners==1 and winners or {})
        end
    end
end
function gadget:GameOver(winners)
    ended=true
    Spring.Echo("JW_RESULT",Spring.GetGameFrame(),winners and winners[1] or "draw")
end
